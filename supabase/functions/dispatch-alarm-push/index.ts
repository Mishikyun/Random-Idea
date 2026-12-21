import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';

const SIGNED_URL_TTL_SECONDS = 900; // 15 minutes max
const GROUP_BURST_LIMIT_PER_MIN = 20;

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type, x-webhook-secret',
};

function timingSafeEqual(a: string, b: string): boolean {
  const enc = new TextEncoder();
  const ab = enc.encode(a);
  const bb = enc.encode(b);
  if (ab.length !== bb.length) return false;
  let diff = 0;
  for (let i = 0; i < ab.length; i++) {
    diff |= ab[i] ^ bb[i];
  }
  return diff === 0;
}

interface PushRelayBody {
  mode?: 'alarm_relay' | 'quick_reply';
  action?: 'upsert' | 'cancel';
  daily_id: string;
  recipient_id?: string;
  quick_reply_id?: string;
}

Deno.serve(async (req: Request): Promise<Response> => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }
  if (req.method !== 'POST') {
    return new Response(JSON.stringify({ error: 'Method not allowed' }), {
      status: 405,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  }

  const supabaseUrl = Deno.env.get('SUPABASE_URL');
  const anonKey = Deno.env.get('SUPABASE_ANON_KEY');
  const serviceRoleKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY');
  const webhookSecret = Deno.env.get('PUSH_WEBHOOK_SECRET') ?? '';
  const fcmProjectId = Deno.env.get('FCM_PROJECT_ID') ?? '';
  const fcmAccessToken = Deno.env.get('FCM_ACCESS_TOKEN') ?? '';

  if (!supabaseUrl || !anonKey || !serviceRoleKey) {
    return new Response(JSON.stringify({ error: 'Server configuration error' }), {
      status: 500,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  }

  const adminClient = createClient(supabaseUrl, serviceRoleKey);

  // Verify caller via constant-time webhook secret OR authenticated Bearer JWT
  const providedWebhook = req.headers.get('x-webhook-secret') ?? '';
  const isWebhook = webhookSecret.length > 0 && timingSafeEqual(providedWebhook, webhookSecret);
  let callerUserId: string | null = null;

  if (!isWebhook) {
    const authHeader = req.headers.get('Authorization');
    if (!authHeader?.startsWith('Bearer ')) {
      return new Response(JSON.stringify({ error: 'Unauthorized' }), {
        status: 401,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    const userClient = createClient(supabaseUrl, anonKey, {
      global: { headers: { Authorization: authHeader } },
    });
    const {
      data: { user },
      error: authErr,
    } = await userClient.auth.getUser();
    if (authErr || !user) {
      return new Response(JSON.stringify({ error: 'Unauthorized' }), {
        status: 401,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }
    callerUserId = user.id;
  }

  try {
    const body = (await req.json()) as PushRelayBody;
    if (!body.daily_id) {
      return new Response(JSON.stringify({ error: 'daily_id is required' }), {
        status: 400,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    const { data: daily, error: dailyErr } = await adminClient
      .from('dailies')
      .select('id, group_id, created_by, title, scheduled_at, alarm_type, voice_clip_path, deleted_at, is_essential')
      .eq('id', body.daily_id)
      .single();

    if (dailyErr || !daily) {
      return new Response(JSON.stringify({ error: 'Daily not found' }), {
        status: 404,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    if (!daily.group_id) {
      // Personal Dailies schedule locally without FCM push relay
      return new Response(JSON.stringify({ skipped: 'personal_daily' }), {
        status: 200,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    if (callerUserId) {
      const { data: memberRow } = await adminClient
        .from('group_members')
        .select('user_id')
        .eq('group_id', daily.group_id)
        .eq('user_id', callerUserId)
        .maybeSingle();

      if (!memberRow) {
        return new Response(JSON.stringify({ error: 'Forbidden' }), {
          status: 403,
          headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        });
      }
    }

    // Enforce 20 pushes / minute / group burst limit
    const oneMinuteAgo = new Date(Date.now() - 60_000).toISOString();
    const { count: recentCount } = await adminClient
      .from('alarm_push_rate_log')
      .select('*', { count: 'exact', head: true })
      .eq('group_id', daily.group_id)
      .gt('dispatched_at', oneMinuteAgo);

    if ((recentCount ?? 0) >= GROUP_BURST_LIMIT_PER_MIN) {
      return new Response(JSON.stringify({ error: 'Group push rate limit exceeded' }), {
        status: 429,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    await adminClient.from('alarm_push_rate_log').insert({
      group_id: daily.group_id,
      sender_id: callerUserId ?? daily.created_by,
    });

    // Mode 1: Quick Reply -> active push notification ONLY to the Daily creator
    if (body.mode === 'quick_reply' && body.quick_reply_id) {
      const { data: reply } = await adminClient
        .from('daily_quick_replies')
        .select('sender_id, message')
        .eq('id', body.quick_reply_id)
        .single();

      if (!reply || !daily.created_by || reply.sender_id === daily.created_by) {
        return new Response(JSON.stringify({ dispatched: 0 }), {
          status: 200,
          headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        });
      }

      const { data: creator } = await adminClient
        .from('users')
        .select('fcm_token, active_device_id')
        .eq('id', daily.created_by)
        .single();

      let dispatched = 0;
      let failed = 0;
      if (creator?.fcm_token && fcmProjectId && fcmAccessToken) {
        const fcmRes = await fetch(`https://fcm.googleapis.com/v1/projects/${fcmProjectId}/messages:send`, {
          method: 'POST',
          headers: {
            Authorization: `Bearer ${fcmAccessToken}`,
            'Content-Type': 'application/json',
          },
          body: JSON.stringify({
            message: {
              token: creator.fcm_token,
              notification: {
                title: daily.title,
                body: reply.message,
              },
              data: {
                mode: 'quick_reply',
                daily_id: daily.id,
              },
            },
          }),
        });
        if (fcmRes.ok) {
          dispatched = 1;
        } else {
          failed = 1;
        }
      }

      return new Response(JSON.stringify({ dispatched, failed }), {
        status: failed > 0 ? 502 : 200,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    // Mode 2: Alarm Relay (upsert or cancel) to remote recipients' Active Alarm Devices
    const action = body.action ?? (daily.deleted_at || daily.alarm_type === 'silent' ? 'cancel' : 'upsert');

    let signedClipUrl = '';
    if (action === 'upsert' && daily.voice_clip_path) {
      const { data: signed } = await adminClient.storage
        .from('voice-clips')
        .createSignedUrl(daily.voice_clip_path, SIGNED_URL_TTL_SECONDS);
      signedClipUrl = signed?.signedUrl ?? '';
    }

    const recipientsQuery = adminClient
      .from('daily_recipients')
      .select('user_id')
      .eq('daily_id', daily.id);
    if (body.recipient_id) {
      recipientsQuery.eq('user_id', body.recipient_id);
    }

    const { data: recipients } = await recipientsQuery;
    const remoteUserIds = (recipients ?? [])
      .map((r: { user_id: string }) => r.user_id)
      .filter((uid: string) => uid !== daily.created_by);

    if (remoteUserIds.length === 0) {
      return new Response(JSON.stringify({ dispatched: 0 }), {
        status: 200,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    const { data: targets } = await adminClient
      .from('users')
      .select('id, fcm_token, active_device_id')
      .in('id', remoteUserIds);

    let dispatched = 0;
    let failed = 0;
    let skippedUnconfigured = 0;
    for (const target of targets ?? []) {
      if (!target.fcm_token || !target.active_device_id) continue;
      if (!fcmProjectId || !fcmAccessToken) {
        skippedUnconfigured++;
        continue;
      }
      const fcmRes = await fetch(`https://fcm.googleapis.com/v1/projects/${fcmProjectId}/messages:send`, {
        method: 'POST',
        headers: {
          Authorization: `Bearer ${fcmAccessToken}`,
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({
          message: {
            token: target.fcm_token,
            android: { priority: 'high' },
            apns: {
              headers: { 'apns-push-type': 'background', 'apns-priority': '5' },
              payload: { aps: { 'content-available': 1 } },
            },
            data: {
              mode: 'alarm_relay',
              action,
              daily_id: daily.id,
              group_id: daily.group_id,
              created_by: daily.created_by ?? '',
              alarm_type: daily.alarm_type,
              scheduled_at: daily.scheduled_at,
              is_essential: String(Boolean(daily.is_essential)),
              voice_clip_path: daily.voice_clip_path ?? '',
              signed_clip_url: signedClipUrl,
            },
          },
        }),
      });
      if (fcmRes.ok) {
        dispatched++;
      } else {
        failed++;
      }
    }

    return new Response(JSON.stringify({ dispatched, failed, skipped_unconfigured: skippedUnconfigured, action }), {
      status: dispatched === 0 && failed > 0 ? 502 : 200,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  } catch {
    return new Response(JSON.stringify({ error: 'Relay dispatch failed' }), {
      status: 500,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  }
});
