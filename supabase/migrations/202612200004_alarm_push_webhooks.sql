-- Shared Dailies App (v1) — Alarm Push Relay Rate Limit & Webhook Support

CREATE TABLE public.alarm_push_rate_log (
  id BIGSERIAL PRIMARY KEY,
  group_id UUID NOT NULL REFERENCES public.groups(id) ON DELETE CASCADE,
  sender_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
  dispatched_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_alarm_push_rate_group_time
  ON public.alarm_push_rate_log (group_id, dispatched_at DESC);

-- Server-only table (accessed exclusively via dispatch-alarm-push Edge Function)
ALTER TABLE public.alarm_push_rate_log ENABLE ROW LEVEL SECURITY;

-- Note: Configure Supabase Database Webhooks on:
-- 1. public.daily_recipients (INSERT) -> dispatch-alarm-push
-- 2. public.dailies (UPDATE on scheduled_at, alarm_type, voice_clip_path, deleted_at) -> dispatch-alarm-push
-- 3. public.daily_quick_replies (INSERT) -> dispatch-alarm-push (mode = 'quick_reply')
