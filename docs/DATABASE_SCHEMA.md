# Shared Dailies App (v1) — Database & Local Drift Schema

Canonical data model for **Shared Dailies App (v1)** across **Supabase (PostgreSQL)** and local **Drift (SQLite)**, reconciled with [GLOSSARY.md](file:///d:/Program/Gravity/personal-projects/Random-Idea/GLOSSARY.md) and [docs/adr/](file:///d:/Program/Gravity/personal-projects/Random-Idea/docs/adr/0001-local-scheduling-alarm-relay.md).

> **Blueprint Mapping Note:** Per [GLOSSARY.md](file:///d:/Program/Gravity/personal-projects/Random-Idea/GLOSSARY.md), the draft blueprint's `events` and `event_recipients` tables are canonically named **`dailies`** and **`daily_recipients`**, extended with `daily_checklist_items`, `daily_quick_replies`, `member_alarm_permissions`, private Personal Dailies (`group_id IS NULL`), single Active Alarm Device tracking, 10-member group caps/succession, and account-deletion anonymization.

---

## 1. Entity-Relationship Diagram

```mermaid
erDiagram
  users ||--o{ group_members : "joins"
  groups ||--o{ group_members : "contains_max_10"
  groups ||--o{ member_alarm_permissions : "scopes"
  users ||--o{ member_alarm_permissions : "sends_or_receives"
  groups ||--o{ dailies : "owns_shared"
  users ||--o{ dailies : "creates"
  dailies ||--o{ daily_checklist_items : "has"
  dailies ||--o{ daily_recipients : "targets"
  users ||--o{ daily_recipients : "receives"
  dailies ||--o{ daily_quick_replies : "receives_reply"
  users ||--o{ daily_quick_replies : "replies"

  users {
    uuid id PK
    text display_name
    text battery_mode
    text timezone
    time quiet_hours_start
    time quiet_hours_end
    text active_device_id
    text active_device_name
  }
  groups {
    uuid id PK
    text name
    text invite_code UK
    uuid created_by FK
  }
  group_members {
    uuid group_id PK,FK
    uuid user_id PK,FK
    text role
  }
  member_alarm_permissions {
    uuid group_id PK,FK
    uuid sender_id PK,FK
    uuid recipient_id PK,FK
    boolean allow_direct_alarms
  }
  dailies {
    uuid id PK
    uuid idempotency_key UK
    uuid group_id FK_nullable
    uuid created_by FK_nullable
    boolean created_by_deleted
    text title
    timestamptz scheduled_at
    text alarm_type
    text voice_clip_path
    boolean is_essential
  }
  daily_checklist_items {
    uuid id PK
    uuid idempotency_key UK
    uuid daily_id FK
    text label
    boolean is_completed
    int sort_order
  }
  daily_recipients {
    uuid daily_id PK,FK
    uuid user_id PK,FK
    text sync_status
    boolean downgraded_by_quiet_hours
    smallint snooze_count
    timestamptz snoozed_until
  }
  daily_quick_replies {
    uuid id PK
    uuid idempotency_key UK
    uuid daily_id FK
    uuid sender_id FK_nullable
    text message
  }
```

---

## 2. Canonical Enumerations & Check Values

| Domain Concept | Allowed Values | Default |
| :--- | :--- | :--- |
| `battery_mode` | `'full_send' \| 'normal' \| 'survival'` | `'normal'` |
| `group_role` | `'owner' \| 'member'` | `'member'` |
| `alarm_type` | `'silent' \| 'ping' \| 'voice_alarm'` | `'ping'` |
| `sync_status` | `'pending' \| 'awaiting_approval' \| 'synced' \| 'missed' \| 'dismissed' \| 'declined'` | `'pending'` |
| `alarm_engine` *(local)* | `'android_exact' \| 'ios_alarmkit' \| 'ios_timesensitive_fallback'` | platform-determined |

---

## 3. PostgreSQL DDL (Supabase Migration)

### Helper Trigger Function

```sql
CREATE OR REPLACE FUNCTION public.set_updated_at()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$;
```

### Core Tables (8 Domain Tables + 1 Rate-Limit Table)

```sql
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
```

> Note on `dailies.voice_clip_path`: `voice_clip_path` may become `NULL` 7 days after `scheduled_at` when `cleanup-expired-voice-clips` purges expired audio ([ADR 0006](file:///d:/Program/Gravity/personal-projects/Random-Idea/docs/adr/0006-seven-day-voice-clip-retention.md)), while `voice_clip_duration_ms` remains populated so the UI renders *"Voice clip expired"*.

---

## 4. Performance Indexes

```sql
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
```

---

## 5. Integrity Triggers, Row-Level Security (RLS) & RPCs

### Membership & Integrity Triggers

```sql
-- Membership helper
CREATE OR REPLACE FUNCTION public.is_group_member(gid UUID)
RETURNS BOOLEAN
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.group_members gm
    WHERE gm.group_id = gid AND gm.user_id = auth.uid()
  );
$$;

-- Enforce 10-member Group cap atomically
CREATE OR REPLACE FUNCTION public.enforce_group_member_cap()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  member_count INTEGER;
BEGIN
  PERFORM 1 FROM public.groups WHERE id = NEW.group_id FOR UPDATE;
  SELECT count(*) INTO member_count FROM public.group_members WHERE group_id = NEW.group_id;
  IF member_count >= 10 THEN
    RAISE EXCEPTION 'Group has reached the v1 limit of 10 members';
  END IF;
  RETURN NEW;
END;
$$;

CREATE TRIGGER trg_enforce_group_member_cap
  BEFORE INSERT ON public.group_members
  FOR EACH ROW EXECUTE FUNCTION public.enforce_group_member_cap();

-- Owner succession or empty Group cleanup when a Member leaves or is removed
CREATE OR REPLACE FUNCTION public.handle_group_member_departure()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  next_owner UUID;
BEGIN
  IF NOT EXISTS (SELECT 1 FROM public.group_members WHERE group_id = OLD.group_id) THEN
    DELETE FROM public.groups WHERE id = OLD.group_id;
    RETURN OLD;
  END IF;

  IF OLD.role = 'owner' AND NOT EXISTS (
    SELECT 1 FROM public.group_members WHERE group_id = OLD.group_id AND role = 'owner'
  ) THEN
    SELECT user_id INTO next_owner
    FROM public.group_members
    WHERE group_id = OLD.group_id
    ORDER BY joined_at ASC
    LIMIT 1;

    UPDATE public.group_members SET role = 'owner'
    WHERE group_id = OLD.group_id AND user_id = next_owner;
  END IF;

  RETURN OLD;
END;
$$;

CREATE TRIGGER trg_handle_group_member_departure
  AFTER DELETE ON public.group_members
  FOR EACH ROW EXECUTE FUNCTION public.handle_group_member_departure();

-- Lock creator-only fields on dailies so co-members can only edit note_text & fallback_note_text
CREATE OR REPLACE FUNCTION public.enforce_daily_creator_only_fields()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
  IF auth.uid() IS NOT NULL AND OLD.created_by IS DISTINCT FROM auth.uid() THEN
    IF NEW.group_id IS DISTINCT FROM OLD.group_id
      OR NEW.created_by IS DISTINCT FROM OLD.created_by
      OR NEW.created_by_deleted IS DISTINCT FROM OLD.created_by_deleted
      OR NEW.title IS DISTINCT FROM OLD.title
      OR NEW.scheduled_at IS DISTINCT FROM OLD.scheduled_at
      OR NEW.alarm_type IS DISTINCT FROM OLD.alarm_type
      OR NEW.voice_clip_path IS DISTINCT FROM OLD.voice_clip_path
      OR NEW.voice_clip_duration_ms IS DISTINCT FROM OLD.voice_clip_duration_ms
      OR NEW.is_essential IS DISTINCT FROM OLD.is_essential
      OR NEW.deleted_at IS DISTINCT FROM OLD.deleted_at THEN
      RAISE EXCEPTION 'Only the creator may alter schedule, alert, or deletion fields';
    END IF;
  END IF;
  RETURN NEW;
END;
$$;

CREATE TRIGGER trg_enforce_daily_creator_only_fields
  BEFORE UPDATE ON public.dailies
  FOR EACH ROW EXECUTE FUNCTION public.enforce_daily_creator_only_fields();

-- Reset recipient sync_status when creator reschedules or changes voice clip/alarm type
CREATE OR REPLACE FUNCTION public.reset_recipients_on_daily_reschedule()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  IF NEW.scheduled_at IS DISTINCT FROM OLD.scheduled_at
    OR NEW.alarm_type IS DISTINCT FROM OLD.alarm_type
    OR NEW.voice_clip_path IS DISTINCT FROM OLD.voice_clip_path THEN
    UPDATE public.daily_recipients
    SET sync_status = 'pending',
        downgraded_by_quiet_hours = false,
        snooze_count = 0,
        snoozed_until = NULL,
        synced_at = NULL,
        responded_at = NULL
    WHERE daily_id = NEW.id
      AND user_id IS DISTINCT FROM NEW.created_by;
  END IF;
  RETURN NEW;
END;
$$;

CREATE TRIGGER trg_reset_recipients_on_daily_reschedule
  AFTER UPDATE ON public.dailies
  FOR EACH ROW EXECUTE FUNCTION public.reset_recipients_on_daily_reschedule();
```

### Enable RLS & Policies

```sql
ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.groups ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.group_members ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.member_alarm_permissions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.dailies ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.daily_checklist_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.daily_recipients ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.daily_quick_replies ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.invite_join_attempts ENABLE ROW LEVEL SECURITY; -- Zero client policies: RPC-only

-- USERS: read self or co-members; insert/update self
CREATE POLICY users_select_shared ON public.users FOR SELECT USING (
  id = auth.uid()
  OR EXISTS (
    SELECT 1
    FROM public.group_members m1
    JOIN public.group_members m2 ON m1.group_id = m2.group_id
    WHERE m1.user_id = auth.uid() AND m2.user_id = users.id
  )
);
CREATE POLICY users_insert_self ON public.users FOR INSERT WITH CHECK (id = auth.uid());
CREATE POLICY users_update_self ON public.users FOR UPDATE USING (id = auth.uid()) WITH CHECK (id = auth.uid());

-- GROUPS: read/update by members/owners; create by self
CREATE POLICY groups_select_member ON public.groups FOR SELECT USING (public.is_group_member(id));
CREATE POLICY groups_insert_owner ON public.groups FOR INSERT WITH CHECK (created_by = auth.uid());
CREATE POLICY groups_update_owner ON public.groups FOR UPDATE
  USING (EXISTS (SELECT 1 FROM public.group_members gm WHERE gm.group_id = id AND gm.user_id = auth.uid() AND gm.role = 'owner'))
  WITH CHECK (EXISTS (SELECT 1 FROM public.group_members gm WHERE gm.group_id = id AND gm.user_id = auth.uid() AND gm.role = 'owner'));

-- GROUP_MEMBERS: read members of own groups; creator adds initial owner; leave/kick via delete
CREATE POLICY gm_select_member ON public.group_members FOR SELECT USING (public.is_group_member(group_id));
CREATE POLICY gm_insert_creator ON public.group_members FOR INSERT WITH CHECK (
  user_id = auth.uid()
  AND role = 'owner'
  AND EXISTS (SELECT 1 FROM public.groups g WHERE g.id = group_id AND g.created_by = auth.uid())
);
CREATE POLICY gm_delete_self_or_owner ON public.group_members FOR DELETE USING (
  user_id = auth.uid()
  OR EXISTS (SELECT 1 FROM public.group_members gm WHERE gm.group_id = group_id AND gm.user_id = auth.uid() AND gm.role = 'owner')
);

-- MEMBER_ALARM_PERMISSIONS: recipient owns their incoming permission toggle; sender can read
CREATE POLICY map_select_participant ON public.member_alarm_permissions FOR SELECT USING (
  public.is_group_member(group_id) AND (recipient_id = auth.uid() OR sender_id = auth.uid())
);
CREATE POLICY map_upsert_recipient ON public.member_alarm_permissions FOR INSERT WITH CHECK (
  recipient_id = auth.uid() AND public.is_group_member(group_id)
);
CREATE POLICY map_update_recipient ON public.member_alarm_permissions FOR UPDATE
  USING (recipient_id = auth.uid() AND public.is_group_member(group_id))
  WITH CHECK (recipient_id = auth.uid() AND public.is_group_member(group_id));

-- DAILIES: Personal Dailies strictly private to creator; Shared Dailies visible to Group members
-- Co-member UPDATE is permitted at RLS level and column-fenced by enforce_daily_creator_only_fields()
CREATE POLICY dailies_select_scoped ON public.dailies FOR SELECT USING (
  (group_id IS NULL AND created_by = auth.uid())
  OR (group_id IS NOT NULL AND public.is_group_member(group_id))
);
CREATE POLICY dailies_insert_scoped ON public.dailies FOR INSERT WITH CHECK (
  created_by = auth.uid()
  AND (group_id IS NULL OR public.is_group_member(group_id))
);
CREATE POLICY dailies_update_scoped ON public.dailies FOR UPDATE
  USING (
    (group_id IS NULL AND created_by = auth.uid())
    OR (group_id IS NOT NULL AND public.is_group_member(group_id))
  )
  WITH CHECK (
    (group_id IS NULL AND created_by = auth.uid())
    OR (group_id IS NOT NULL AND public.is_group_member(group_id))
  );

-- DAILY_CHECKLIST_ITEMS: creator (Personal) or any Group member (Shared) can collaborate
CREATE POLICY checklist_all_scoped ON public.daily_checklist_items FOR ALL
  USING (EXISTS (
    SELECT 1 FROM public.dailies d
    WHERE d.id = daily_id
      AND ((d.group_id IS NULL AND d.created_by = auth.uid()) OR (d.group_id IS NOT NULL AND public.is_group_member(d.group_id)))
  ))
  WITH CHECK (
    updated_by = auth.uid()
    AND EXISTS (
      SELECT 1 FROM public.dailies d
      WHERE d.id = daily_id
        AND ((d.group_id IS NULL AND d.created_by = auth.uid()) OR (d.group_id IS NOT NULL AND public.is_group_member(d.group_id)))
    )
  );

-- DAILY_RECIPIENTS: visible to Daily participants; creator inserts self or Group co-members; recipient updates self
CREATE POLICY recipients_select_scoped ON public.daily_recipients FOR SELECT USING (
  EXISTS (
    SELECT 1 FROM public.dailies d
    WHERE d.id = daily_id
      AND ((d.group_id IS NULL AND d.created_by = auth.uid()) OR (d.group_id IS NOT NULL AND public.is_group_member(d.group_id)))
  )
);
CREATE POLICY recipients_insert_creator ON public.daily_recipients FOR INSERT WITH CHECK (
  EXISTS (
    SELECT 1 FROM public.dailies d
    WHERE d.id = daily_id
      AND d.created_by = auth.uid()
      AND (
        daily_recipients.user_id = auth.uid()
        OR (d.group_id IS NOT NULL AND EXISTS (
          SELECT 1 FROM public.group_members gm
          WHERE gm.group_id = d.group_id AND gm.user_id = daily_recipients.user_id
        ))
      )
  )
);
CREATE POLICY recipients_update_self ON public.daily_recipients FOR UPDATE
  USING (user_id = auth.uid())
  WITH CHECK (user_id = auth.uid());

-- DAILY_QUICK_REPLIES: visible to all Group members of parent Shared Daily
CREATE POLICY replies_select_scoped ON public.daily_quick_replies FOR SELECT USING (
  EXISTS (
    SELECT 1 FROM public.dailies d
    WHERE d.id = daily_id AND d.group_id IS NOT NULL AND public.is_group_member(d.group_id)
  )
);
CREATE POLICY replies_insert_self ON public.daily_quick_replies FOR INSERT WITH CHECK (
  sender_id = auth.uid()
  AND EXISTS (
    SELECT 1 FROM public.dailies d
    WHERE d.id = daily_id AND d.group_id IS NOT NULL AND public.is_group_member(d.group_id)
  )
);
```

### Safe RPCs (`join_group_by_invite_code`, `leave_group`)
- **`join_group_by_invite_code(code TEXT)`** (`SECURITY DEFINER`, `SET search_path = public`): verifies `auth.uid()`, normalizes Crockford Base32 `XXXX-XXXX`, enforces `<= 5` failed attempts / 15m in `invite_join_attempts`, inserts `(group_id, auth.uid(), 'member')` (subject to the 10-member cap trigger), and returns the group row.
- **`leave_group(gid UUID)`** (`SECURITY DEFINER`, `SET search_path = public`): verifies `auth.uid()`, deletes `(gid, auth.uid())` from `group_members` (firing owner succession / empty group delete), and deletes `member_alarm_permissions` rows for `auth.uid()` in `gid`.

---

## 6. Private Storage Bucket (`voice-clips`)

- **Bucket:** `voice-clips` (`public = false`, `file_size_limit = 1572864`, `allowed_mime_types = ['audio/mp4', 'audio/x-m4a', 'audio/ogg', 'audio/opus']`).
- **Object Path Conventions:**
  - **Shared Daily:** `{group_id}/{daily_id}/{uuid}.m4a`
  - **Personal Daily:** `personal/{user_id}/{daily_id}/{uuid}.m4a`
- **Storage RLS (`storage.objects`):**
  - `SELECT`: `bucket_id = 'voice-clips'` AND either `(storage.foldername(name))[1] = 'personal' AND (storage.foldername(name))[2] = auth.uid()::text` OR `(storage.foldername(name))[1] <> 'personal' AND public.is_group_member((storage.foldername(name))[1]::uuid)`
  - `INSERT`: same path ownership/membership check AND `owner = auth.uid()`
  - `DELETE`: `bucket_id = 'voice-clips' AND owner = auth.uid()`
- **Retention:** `cleanup-expired-voice-clips` purges objects `7 days` after `dailies.scheduled_at` ([ADR 0006](file:///d:/Program/Gravity/personal-projects/Random-Idea/docs/adr/0006-seven-day-voice-clip-retention.md)).

---

## 7. Local Drift (SQLite) Schema & Sync Rules

### Synced Mirror Tables
Drift mirrors all 8 Postgres domain tables (`local_users`, `local_groups`, `local_group_members`, `local_member_alarm_permissions`, `local_dailies`, `local_daily_checklist_items`, `local_daily_recipients`, `local_daily_quick_replies`) using identical column names and constraints.

### Local-Only Operational Tables (3 Tables)

| Table | Columns | Purpose |
| :--- | :--- | :--- |
| **`sync_queue`** | `id` TEXT PK, `idempotency_key` TEXT UNIQUE NOT NULL, `entity_type` TEXT NOT NULL, `entity_id` TEXT NOT NULL, `operation` TEXT NOT NULL (`INSERT\|UPDATE\|DELETE`), `payload` TEXT NOT NULL (JSON), `created_at` INTEGER NOT NULL (epoch ms), `status` TEXT NOT NULL DEFAULT `'pending'` (`pending\|syncing\|failed\|synced`), `retry_count` INTEGER NOT NULL DEFAULT 0, `next_retry_at` INTEGER, `last_error` TEXT | Atomic outbox written in the same SQLite transaction as local domain mutations. |
| **`local_voice_clips`** | `daily_id` TEXT PK, `group_id` TEXT, `remote_path` TEXT NOT NULL, `local_file_path` TEXT NOT NULL, `ios_caf_path` TEXT, `sha256` TEXT NOT NULL, `size_bytes` INTEGER NOT NULL, `downloaded_at` INTEGER NOT NULL, `expires_at` INTEGER NOT NULL | Tracks cached audio files for offline alarm playback, 7-day in-card replay, and Group-leave / 7-day cleanup. |
| **`local_scheduled_alarms`** | `daily_id` TEXT PK, `group_id` TEXT, `native_alarm_id` INTEGER NOT NULL, `scheduled_at` INTEGER NOT NULL, `alarm_engine` TEXT NOT NULL, `snooze_count` INTEGER NOT NULL DEFAULT 0, `status` TEXT NOT NULL (`armed\|snoozed\|missed\|dismissed\|cancelled`), `updated_at` INTEGER NOT NULL | Survives app restarts, tracks 3-snooze limit & overlap queue, and powers Android `BOOT_COMPLETED` re-registration and Group-leave cancellation. |

### Conflict Resolution Rules
- **Dailies & Checklists:** Last-write-wins keyed by server `updated_at`; non-creator field locks enforced on Postgres.
- **Quick Replies (`daily_quick_replies`):** Strictly append-only, deduplicated by `idempotency_key`.
- **Recipient Sync Status (`daily_recipients`):** Recipient device owns transitions (`pending` / `awaiting_approval` -> `synced` / `declined` -> `missed` / `dismissed`); creator schedule/voice edits reset recipient status to `pending` via DB trigger.
