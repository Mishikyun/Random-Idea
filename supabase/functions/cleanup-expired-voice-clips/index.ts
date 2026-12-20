import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';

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

Deno.serve(async (req: Request): Promise<Response> => {
  if (req.method !== 'POST') {
    return new Response(JSON.stringify({ error: 'Method not allowed' }), {
      status: 405,
      headers: { 'Content-Type': 'application/json' },
    });
  }

  const supabaseUrl = Deno.env.get('SUPABASE_URL');
  const serviceRoleKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY');
  const cronSecret = Deno.env.get('CRON_SECRET');

  if (!supabaseUrl || !serviceRoleKey || !cronSecret) {
    return new Response(JSON.stringify({ error: 'Server configuration error' }), {
      status: 500,
      headers: { 'Content-Type': 'application/json' },
    });
  }

  const providedSecret = req.headers.get('x-cron-secret') ?? '';
  if (!timingSafeEqual(providedSecret, cronSecret)) {
    return new Response(JSON.stringify({ error: 'Unauthorized' }), {
      status: 401,
      headers: { 'Content-Type': 'application/json' },
    });
  }

  const adminClient = createClient(supabaseUrl, serviceRoleKey);
  const cutoffIso = new Date(Date.now() - 7 * 24 * 60 * 60 * 1000).toISOString();

  try {
    // ADR 0006: purge voice_clip_path 7 days after scheduled_at while preserving Daily text/notes/replies
    const { data: expiredDailies, error: fetchError } = await adminClient
      .from('dailies')
      .select('id, voice_clip_path')
      .not('voice_clip_path', 'is', null)
      .lt('scheduled_at', cutoffIso)
      .limit(500);

    if (fetchError) throw fetchError;

    const rows = (expiredDailies ?? []) as Array<{ id: string; voice_clip_path: string }>;
    if (rows.length === 0) {
      return new Response(JSON.stringify({ purged: 0 }), {
        status: 200,
        headers: { 'Content-Type': 'application/json' },
      });
    }

    const paths = rows.map((r) => r.voice_clip_path);
    const ids = rows.map((r) => r.id);

    const { error: storageError } = await adminClient.storage
      .from('voice-clips')
      .remove(paths);
    if (storageError) throw storageError;

    const { error: updateError } = await adminClient
      .from('dailies')
      .update({ voice_clip_path: null })
      .in('id', ids);
    if (updateError) throw updateError;

    return new Response(JSON.stringify({ purged: rows.length }), {
      status: 200,
      headers: { 'Content-Type': 'application/json' },
    });
  } catch {
    return new Response(JSON.stringify({ error: 'Voice clip cleanup failed' }), {
      status: 500,
      headers: { 'Content-Type': 'application/json' },
    });
  }
});
