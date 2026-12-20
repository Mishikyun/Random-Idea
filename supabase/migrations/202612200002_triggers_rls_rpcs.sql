-- Shared Dailies App (v1) — Integrity Triggers, Row-Level Security & RPCs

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

-- Enable RLS on all 9 tables
ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.groups ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.group_members ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.member_alarm_permissions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.dailies ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.daily_checklist_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.daily_recipients ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.daily_quick_replies ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.invite_join_attempts ENABLE ROW LEVEL SECURITY;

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

-- Safe Group Join RPC (rate-limited 5 failed attempts / 15 minutes + enforces 10-member cap via trigger)
CREATE OR REPLACE FUNCTION public.join_group_by_invite_code(code TEXT)
RETURNS public.groups
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  uid UUID := auth.uid();
  normalized_code TEXT := upper(trim(code));
  recent_failures INTEGER;
  target_group public.groups;
BEGIN
  IF uid IS NULL THEN
    RAISE EXCEPTION 'Authentication required';
  END IF;

  IF normalized_code !~ '^[0-9A-HJKMNP-TV-Z]{4}-[0-9A-HJKMNP-TV-Z]{4}$' THEN
    RAISE EXCEPTION 'Invalid invite code format';
  END IF;

  SELECT count(*) INTO recent_failures
  FROM public.invite_join_attempts
  WHERE user_id = uid
    AND succeeded = false
    AND attempted_at > now() - interval '15 minutes';

  IF recent_failures >= 5 THEN
    RAISE EXCEPTION 'Too many failed invite attempts. Try again in 15 minutes.';
  END IF;

  SELECT * INTO target_group
  FROM public.groups
  WHERE invite_code = normalized_code;

  IF target_group.id IS NULL THEN
    INSERT INTO public.invite_join_attempts (user_id, succeeded) VALUES (uid, false);
    RAISE EXCEPTION 'Invite code not found';
  END IF;

  INSERT INTO public.group_members (group_id, user_id, role)
  VALUES (target_group.id, uid, 'member')
  ON CONFLICT (group_id, user_id) DO NOTHING;

  INSERT INTO public.invite_join_attempts (user_id, succeeded) VALUES (uid, true);
  RETURN target_group;
END;
$$;

-- Safe Leave Group RPC (cleans up permissions and triggers owner succession / empty group delete)
CREATE OR REPLACE FUNCTION public.leave_group(gid UUID)
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  uid UUID := auth.uid();
BEGIN
  IF uid IS NULL THEN
    RAISE EXCEPTION 'Authentication required';
  END IF;

  DELETE FROM public.member_alarm_permissions
  WHERE group_id = gid
    AND (sender_id = uid OR recipient_id = uid);

  DELETE FROM public.group_members
  WHERE group_id = gid
    AND user_id = uid;
END;
$$;
