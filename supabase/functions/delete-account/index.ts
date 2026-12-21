import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
};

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

  if (!supabaseUrl || !anonKey || !serviceRoleKey) {
    return new Response(JSON.stringify({ error: 'Server configuration error' }), {
      status: 500,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  }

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
    error: authError,
  } = await userClient.auth.getUser();

  if (authError || !user) {
    return new Response(JSON.stringify({ error: 'Unauthorized' }), {
      status: 401,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  }

  const adminClient = createClient(supabaseUrl, serviceRoleKey);
  const nowIso = new Date().toISOString();

  try {
    // 1. Collect all voice_clip_path assets uploaded by this user (Personal + Shared Dailies)
    const { data: userDailies, error: fetchDailiesErr } = await adminClient
      .from('dailies')
      .select('id, group_id, voice_clip_path, scheduled_at')
      .eq('created_by', user.id);

    if (fetchDailiesErr) throw fetchDailiesErr;

    const clipPaths = (userDailies ?? [])
      .map((row: { voice_clip_path: string | null }) => row.voice_clip_path)
      .filter((p: string | null): p is string => Boolean(p));

    if (clipPaths.length > 0) {
      const { error: removeClipsErr } = await adminClient.storage
        .from('voice-clips')
        .remove(clipPaths);
      if (removeClipsErr) throw removeClipsErr;
    }

    // 2. Hard-delete Personal Dailies (group_id IS NULL)
    const { error: deletePersonalErr } = await adminClient
      .from('dailies')
      .delete()
      .eq('created_by', user.id)
      .is('group_id', null);
    if (deletePersonalErr) throw deletePersonalErr;

    // 3. Soft-delete future Shared Dailies created by this user & clear voice paths
    const { error: cancelFutureErr } = await adminClient
      .from('dailies')
      .update({
        deleted_at: nowIso,
        voice_clip_path: null,
        created_by_deleted: true,
      })
      .eq('created_by', user.id)
      .not('group_id', 'is', null)
      .gt('scheduled_at', nowIso)
      .is('deleted_at', null);
    if (cancelFutureErr) throw cancelFutureErr;

    // 4. Mark past Shared Dailies as anonymized ("Former Member")
    const { error: anonymizePastErr } = await adminClient
      .from('dailies')
      .update({
        voice_clip_path: null,
        created_by_deleted: true,
      })
      .eq('created_by', user.id)
      .not('group_id', 'is', null);
    if (anonymizePastErr) throw anonymizePastErr;

    // 5. Purge personal alarm permissions
    const { error: permsErr } = await adminClient
      .from('member_alarm_permissions')
      .delete()
      .or(`sender_id.eq.${user.id},recipient_id.eq.${user.id}`);
    if (permsErr) throw permsErr;

    // 6. Remove from all groups (triggers handle_group_member_departure for owner succession / empty delete)
    const { error: groupMembersErr } = await adminClient
      .from('group_members')
      .delete()
      .eq('user_id', user.id);
    if (groupMembersErr) throw groupMembersErr;

    // 7. Delete auth user (cascades public.users & sets remaining FK references to NULL)
    const { error: deleteAuthErr } = await adminClient.auth.admin.deleteUser(user.id);
    if (deleteAuthErr) throw deleteAuthErr;

    return new Response(JSON.stringify({ deleted: true }), {
      status: 200,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  } catch {
    return new Response(JSON.stringify({ error: 'Account deletion failed' }), {
      status: 500,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  }
});
