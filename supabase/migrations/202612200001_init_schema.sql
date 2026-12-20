-- Shared Dailies App (v1) — Initial Schema Migration
-- Canonical tables per docs/DATABASE_SCHEMA.md & GLOSSARY.md

CREATE OR REPLACE FUNCTION public.set_updated_at()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$;

-- 1. Users (id maps 1:1 to auth.users.id)
CREATE TABLE public.users (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  display_name TEXT NOT NULL CHECK (char_length(trim(display_name)) BETWEEN 1 AND 50),
  avatar_url TEXT,
  battery_mode TEXT NOT NULL DEFAULT 'normal'
    CHECK (battery_mode IN ('full_send', 'normal', 'survival')),
  timezone TEXT NOT NULL DEFAULT 'UTC',
  quiet_hours_start TIME,
  quiet_hours_end TIME,
  active_device_id TEXT,
  active_device_name TEXT CHECK (active_device_name IS NULL OR char_length(active_device_name) <= 80),
  fcm_token TEXT,
  platform TEXT CHECK (platform IN ('android', 'ios')),
  os_major_version SMALLINT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  CHECK (
    (quiet_hours_start IS NULL AND quiet_hours_end IS NULL)
    OR (quiet_hours_start IS NOT NULL AND quiet_hours_end IS NOT NULL)
  )
);

-- 2. Groups (Couple / Family / Close Group; max 10 members enforced via trigger)
CREATE TABLE public.groups (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL CHECK (char_length(trim(name)) BETWEEN 1 AND 60),
  invite_code TEXT UNIQUE NOT NULL CHECK (invite_code ~ '^[0-9A-HJKMNP-TV-Z]{4}-[0-9A-HJKMNP-TV-Z]{4}$'),
  created_by UUID REFERENCES public.users(id) ON DELETE SET NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- 3. Group Memberships
CREATE TABLE public.group_members (
  group_id UUID NOT NULL REFERENCES public.groups(id) ON DELETE CASCADE,
  user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
  role TEXT NOT NULL DEFAULT 'member' CHECK (role IN ('owner', 'member')),
  joined_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  PRIMARY KEY (group_id, user_id)
);

-- 4. Per-Pair Alarm Permissions (per sender -> recipient pair inside a Group)
CREATE TABLE public.member_alarm_permissions (
  group_id UUID NOT NULL REFERENCES public.groups(id) ON DELETE CASCADE,
  sender_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
  recipient_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
  allow_direct_alarms BOOLEAN NOT NULL DEFAULT true,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  PRIMARY KEY (group_id, sender_id, recipient_id),
  CHECK (sender_id <> recipient_id)
);

-- 5. Dailies (group_id NULL = private Personal Daily; NOT NULL = Shared Daily)
CREATE TABLE public.dailies (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  idempotency_key UUID UNIQUE NOT NULL,
  group_id UUID REFERENCES public.groups(id) ON DELETE CASCADE,
  created_by UUID REFERENCES public.users(id) ON DELETE SET NULL,
  created_by_deleted BOOLEAN NOT NULL DEFAULT false,
  title TEXT NOT NULL CHECK (char_length(trim(title)) BETWEEN 1 AND 120),
  scheduled_at TIMESTAMPTZ NOT NULL,
  alarm_type TEXT NOT NULL DEFAULT 'ping'
    CHECK (alarm_type IN ('silent', 'ping', 'voice_alarm')),
  voice_clip_path TEXT,
  voice_clip_duration_ms INTEGER CHECK (
    voice_clip_duration_ms IS NULL
    OR (voice_clip_duration_ms BETWEEN 5000 AND 15000)
  ),
  note_text TEXT CHECK (note_text IS NULL OR char_length(note_text) <= 2000),
  fallback_note_text TEXT CHECK (fallback_note_text IS NULL OR char_length(fallback_note_text) <= 500),
  is_essential BOOLEAN NOT NULL DEFAULT false,
  deleted_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  CHECK (
    (alarm_type <> 'voice_alarm')
    OR (voice_clip_duration_ms IS NOT NULL)
  )
);

-- 6. Daily Mini Checklist Items
CREATE TABLE public.daily_checklist_items (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  idempotency_key UUID UNIQUE NOT NULL,
  daily_id UUID NOT NULL REFERENCES public.dailies(id) ON DELETE CASCADE,
  label TEXT NOT NULL CHECK (char_length(trim(label)) BETWEEN 1 AND 160),
  is_completed BOOLEAN NOT NULL DEFAULT false,
  sort_order INTEGER NOT NULL DEFAULT 0,
  updated_by UUID REFERENCES public.users(id) ON DELETE SET NULL,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- 7. Per-Recipient Alarm Sync Status
CREATE TABLE public.daily_recipients (
  daily_id UUID NOT NULL REFERENCES public.dailies(id) ON DELETE CASCADE,
  user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
  sync_status TEXT NOT NULL DEFAULT 'pending'
    CHECK (sync_status IN ('pending', 'awaiting_approval', 'synced', 'missed', 'dismissed', 'declined')),
  downgraded_by_quiet_hours BOOLEAN NOT NULL DEFAULT false,
  snooze_count SMALLINT NOT NULL DEFAULT 0 CHECK (snooze_count BETWEEN 0 AND 3),
  snoozed_until TIMESTAMPTZ,
  synced_at TIMESTAMPTZ,
  responded_at TIMESTAMPTZ,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  PRIMARY KEY (daily_id, user_id)
);

-- 8. Daily Quick Replies (visible to all Group members; triggers push to creator only)
CREATE TABLE public.daily_quick_replies (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  idempotency_key UUID UNIQUE NOT NULL,
  daily_id UUID NOT NULL REFERENCES public.dailies(id) ON DELETE CASCADE,
  sender_id UUID REFERENCES public.users(id) ON DELETE SET NULL,
  message TEXT NOT NULL CHECK (char_length(trim(message)) BETWEEN 1 AND 140),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- 9. Invite Attempt Audit (Anti-brute-force rate limit backing table; server-only)
CREATE TABLE public.invite_join_attempts (
  id BIGSERIAL PRIMARY KEY,
  user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
  attempted_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  succeeded BOOLEAN NOT NULL DEFAULT false
);

-- updated_at triggers
CREATE TRIGGER trg_users_updated_at BEFORE UPDATE ON public.users
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();
CREATE TRIGGER trg_groups_updated_at BEFORE UPDATE ON public.groups
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();
CREATE TRIGGER trg_member_alarm_permissions_updated_at BEFORE UPDATE ON public.member_alarm_permissions
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();
CREATE TRIGGER trg_dailies_updated_at BEFORE UPDATE ON public.dailies
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();
CREATE TRIGGER trg_daily_checklist_items_updated_at BEFORE UPDATE ON public.daily_checklist_items
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();
CREATE TRIGGER trg_daily_recipients_updated_at BEFORE UPDATE ON public.daily_recipients
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

-- Performance Indexes
CREATE INDEX idx_group_members_user ON public.group_members (user_id, group_id);
CREATE INDEX idx_group_members_joined ON public.group_members (group_id, joined_at ASC);
CREATE INDEX idx_dailies_group_scheduled ON public.dailies (group_id, scheduled_at) WHERE deleted_at IS NULL AND group_id IS NOT NULL;
CREATE INDEX idx_dailies_personal_scheduled ON public.dailies (created_by, scheduled_at) WHERE deleted_at IS NULL AND group_id IS NULL;
CREATE INDEX idx_dailies_updated ON public.dailies (updated_at);
CREATE INDEX idx_dailies_clip_expiry ON public.dailies (scheduled_at) WHERE voice_clip_path IS NOT NULL;
CREATE INDEX idx_checklist_daily_order ON public.daily_checklist_items (daily_id, sort_order);
CREATE INDEX idx_recipients_user_status ON public.daily_recipients (user_id, sync_status);
CREATE INDEX idx_permissions_recipient ON public.member_alarm_permissions (recipient_id, group_id, sender_id);
CREATE INDEX idx_quick_replies_daily ON public.daily_quick_replies (daily_id, created_at DESC);
CREATE INDEX idx_invite_attempts_user_time ON public.invite_join_attempts (user_id, attempted_at DESC);
