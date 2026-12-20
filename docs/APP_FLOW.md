# Shared Dailies App (v1) — Application Flow & State Machines

Canonical user journeys, navigation structure, relay sequences, and edge-case recovery flows for **Shared Dailies App (v1)**, aligned with [GLOSSARY.md](file:///d:/Program/Gravity/personal-projects/Random-Idea/GLOSSARY.md), [DATABASE_SCHEMA.md](file:///d:/Program/Gravity/personal-projects/Random-Idea/docs/DATABASE_SCHEMA.md), [TECHNICAL_REQUIREMENTS.md](file:///d:/Program/Gravity/personal-projects/Random-Idea/docs/TECHNICAL_REQUIREMENTS.md), and [docs/adr/](file:///d:/Program/Gravity/personal-projects/Random-Idea/docs/adr/0001-local-scheduling-alarm-relay.md).

---

## 1. Navigation Map (`go_router`)

| Route | Screen | Access Guard |
| :--- | :--- | :--- |
| `/auth` | Sign-In / Magic Link & OTP | Unauthenticated only |
| `/onboarding/profile` | Display Name & Timezone Confirmation | Authenticated, missing `users` row |
| `/onboarding/group` | Create Group or Join via `XXXX-XXXX` Code (optional skip to Personal) | Authenticated, initial onboarding |
| `/onboarding/permissions` | Progressive Alarm, Notification & Battery Primer | Authenticated, first run |
| `/timeline` | **Unified Timeline (Home)** | Authenticated |
| `/dailies/new` (modal) | **Create / Edit Daily Modal** | Authenticated |
| `/dailies/:id/edit` (modal) | **Create / Edit Daily Modal** (creator full edit or co-member notes/checklist edit) | Authenticated + Daily participant |
| `/alarm/:dailyId` | **Full-Screen Alarm Overlay** | Triggered by native alarm / Missed Alarm Listen |
| `/settings/guardrails` | **Group, Guardrails, Active Device & Account Settings** | Authenticated |
| `/approvals` | **Pending Approval Inbox** | Authenticated |

---

## 2. Flow 1: Onboarding, Auth & Progressive Permissions

1. **Authentication (`/auth`):**
   - **Member** signs in via **Email OTP / Magic Link**, **Google Sign-In**, or **Apple Sign-In** (Supabase Auth).
   - Session tokens persist in Android Keystore / iOS Keychain.
2. **Profile, Timezone & Active Alarm Device (`/onboarding/profile`):**
   - Upserts `users` with `display_name`, device IANA `timezone`, `active_device_id`, `active_device_name`, `fcm_token`, `platform`, and `os_major_version`.
3. **Group Setup (`/onboarding/group`):**
   - **Create Group:** Inserts `groups` (`XXXX-XXXX` invite code) and `group_members` (`role = 'owner'`).
   - **Join Group:** Calls `join_group_by_invite_code(code)` RPC (rate-limited 5 failed attempts / 15m; enforces max 10 **Members**).
4. **Progressive OS Permission Primer (`/onboarding/permissions`):**
   - **Both OS:** Notifications (`POST_NOTIFICATIONS` / `.alert, .sound, .timeSensitive`), Microphone (`RECORD_AUDIO` requested on first voice-clip hold).
   - **Android:** Exact Alarms (`SCHEDULE_EXACT_ALARM`), Full-Screen Intent (`USE_FULL_SCREEN_INTENT`), and OEM Battery Optimization exemption.
   - **iOS 26+:** `AlarmKit` authorization (`AlarmManager.shared.requestAuthorization()`).
   - **iOS `< 26`:** Time-Sensitive Notifications authorization + notice to avoid force-quitting so background caching remains reliable.

---

## 3. Flow 2: Unified Timeline (Home), Day Strip & Battery Status

1. **Header Bar & Group Filter:**
   - **Unified "All" Default:** Defaults to **`All`** (showing private **Personal Dailies** + **Shared Dailies** from every **Group** the Member belongs to, each Shared Daily tagged with a subtle Group pill).
   - **Filter Chips:** Tap `All` | `<Group Name>` in the top bar to filter down to one Group or back to `All`.
   - **Live Battery Status Pills:** Displays Members' avatars + current **Battery Status** (`Full Send`, `Normal`, `Survival Mode`).
   - **Tap Own Pill (Single Unified Switch — [ADR 0004](file:///d:/Program/Gravity/personal-projects/Random-Idea/docs/adr/0004-survival-mode-visual-only-quiet-hours-silences.md)):** Switches your global `battery_mode` (`full_send` / `normal` / `survival`). Setting **Survival Mode** immediately dims non-essential **Dailies** (`opacity: 0.42`) and swaps in `fallback_note_text` without silencing any alarms.
2. **Horizontal Day Strip:**
   - Displays **Yesterday / Today / Next 7 days** plus a calendar jump icon so Members can schedule tomorrow's 6:30 AM **Voice Alarm** tonight and confirm *"Synced to their phone ✓"* before bed ([ADR 0002](file:///d:/Program/Gravity/personal-projects/Random-Idea/docs/adr/0002-one-off-dailies-without-recurrence-in-v1.md)).
3. **Chronological Daily Cards:**
   - Times render in the viewing Member's local timezone (absolute `TIMESTAMPTZ` instant).
   - Shows time, title, visibility pill (`Personal` lock icon or `Group` name), creator attribution (*"Former Member"* if deleted), note preview + checklist count (`2/4`), alarm badge (`Silent` / `Ping` / `Voice Alarm`), and an inline **Play Voice Clip** button for retained clips (or *"Voice clip expired"* after 7 days per [ADR 0006](file:///d:/Program/Gravity/personal-projects/Random-Idea/docs/adr/0006-seven-day-voice-clip-retention.md)).
   - **Multi-Recipient Delivery Badge:** Single-recipient cards show *"Waiting for connection..."*, *"Pending approval"*, *"Synced to their phone ✓"*, *"Quiet Hours (Silent)"*, *"Missed"*, *"Dismissed ✓"*, or *"Declined"*. Multi-recipient cards show an expandable aggregate badge (e.g., *"2/3 synced ✓"* -> tap to view per-Member state).
   - **Quick Actions:** Card menu offers **"Duplicate for tomorrow"** (`scheduled_at + 1 day`, one-off copy).
4. **Pending Approval Banner:** Surfaces whenever incoming shared alerts sit in `awaiting_approval`, linking to `/approvals`.

---

## 4. Flow 3: Create / Edit Daily & Hold-to-Record Voice Alarm

1. **Trigger:** Tap FAB (`+`) for modal, or **long-press** FAB to jump straight into hold-to-record **Voice Alarm**.
2. **Scope & Recipients:**
   - **Personal Daily** (`group_id = NULL`): Strictly private to creator; can optionally arm a local alarm on creator's own **Active Alarm Device** (self-recipient fast path).
   - **Shared Daily** (`group_id` selected): Visible to all Group Members. Multi-select recipient avatars, including an **"Also wake me up"** toggle to include yourself alongside co-members.
3. **Schedule, Alert & Voice Clip (Creator-Only):**
   - Title (1–120 chars), Date & Time picker, Alarm Type (`Silent` | `Ping` | `Voice Alarm`).
   - Hold-to-record AAC-LC `.m4a` (`5s` min, `15s` max; slide left to cancel; preview/re-record).
   - Little Notes (`note_text`), mini checklist items (`daily_checklist_items`), `is_essential` toggle, and optional `fallback_note_text`.
4. **Editing Rules (Co-Member Collaboration vs. Creator Lock):**
   - **Creator Editing:** Can edit any field. Changing `scheduled_at`, `alarm_type`, `voice_clip_path`, or soft-deleting (`deleted_at`) dispatches an update/cancel relay via `dispatch-alarm-push` so recipients reschedule or disarm native alarms (and non-direct senders' time/voice edits re-enter **Pending Approval**).
   - **Co-Member Editing:** Can edit `note_text`, `fallback_note_text`, and `daily_checklist_items`; schedule, alert level, voice clip, and delete controls are locked.

---

## 5. Flow 4: Local-Scheduling Relay (Create, Update, Delete & Quick Reply)

```mermaid
sequenceDiagram
  autonumber
  participant S as "Sender App (Drift + Supabase)"
  participant ST as "Storage (voice-clips)"
  participant DB as "Postgres + RLS"
  participant EF as "Edge Function (dispatch-alarm-push)"
  participant FCM as "FCM / APNs"
  participant R as "Recipient Background Handler"
  participant OS as "Native Alarm Engine"

  alt Self-recipient (Personal Daily or creator included)
    S->>OS: Register native alarm directly on Active Alarm Device
    S->>DB: Mark daily_recipients sync_status = synced
  else Shared with other Members
    S->>ST: Upload .m4a (<= 1.5 MB)
    S->>DB: Insert or update dailies + daily_recipients
    DB->>EF: Trigger dispatch-alarm-push (upsert or cancel)
    EF->>DB: Verify membership + mint 15m signed URL
    EF->>FCM: Silent high-priority data push to Active Alarm Device
    FCM->>R: Wake background handler
    alt action == cancel (deleted or switched to silent)
      R->>OS: Cancel armed native alarm
    else action == upsert
      R->>OS: Cancel stale alarm if time or clip changed
      R->>DB: Check member_alarm_permissions and quiet_hours
      alt allow_direct_alarms == false
        R->>DB: Set sync_status = awaiting_approval
        R->>OS: Show standard approval notification
      else inside Quiet Hours (strict, even if Essential)
        R->>DB: Set sync_status = synced, downgraded_by_quiet_hours = true
        R->>OS: Schedule silent notification + lock-screen note
      else permitted and outside Quiet Hours
        R->>ST: Download .m4a via signed URL & verify magic bytes
        R->>OS: Arm native alarm (Android Exact / iOS AlarmKit / TimeSensitive .caf)
        R->>DB: Set sync_status = synced, synced_at = now()
      end
    end
    DB-->>S: Realtime update -> "Synced to their phone ✓"
  end
```

---

## 6. Flow 5: Full-Screen Alarm Overlay, Overlap Queue & Quick Replies

```mermaid
stateDiagram-v2
  [*] --> Ringing: "Native alarm fires (or queued alarm dequeues)"
  Ringing --> Snoozed: "Tap Snooze 10m (snooze_count < 3)"
  Ringing --> Dismissed: "Tap Dismiss"
  Ringing --> QuickReplySent: "Send Quick Reply"
  Ringing --> Missed: "60s ring timeout elapsed"
  QuickReplySent --> Dismissed: "Manual or auto-dismiss"
  Snoozed --> Ringing: "600s timer expires"
  Missed --> [*]: "Persistent Missed Alarm notification with Listen action"
  Dismissed --> [*]
```

1. **Sequential Overlap Queue:** Same-minute or overlapping triggers queue FIFO in `AlarmPlaybackQueue` so a second **Voice Alarm** surfaces cleanly right after the active one finishes.
2. **Display & Playback:** Nightstand-safe dark overlay showing sender avatar, title, large `note_text` (or `fallback_note_text` in **Survival Mode**), and checklist preview. Plays 1s chime + looped cached voice clip for up to **60 seconds**.
3. **60s Ring Timeout (`Missed Alarm`):** At `60s` without action, audio stops, `daily_recipients.sync_status` updates to `'missed'`, and a persistent *"Missed alarm from [Name]"* notification opens `/alarm/:dailyId` (or plays the retained clip) on tap.
4. **Snooze (`10m` / `600s`, Max 3):** Increments `snooze_count` up to `3` and re-arms local alarm for `now + 600s`. At `3/3`, Snooze disables.
5. **Quick Reply:** Sends preset or custom (`<= 140` chars) `daily_quick_replies` row. Visible to **all Members of the Group** on the Daily card/detail view, while `dispatch-alarm-push` sends an active push notification **only to the Daily's creator**.

---

## 7. Flow 6: Group, Guardrails, Active Device & Account Settings (`/settings/guardrails`)

- **Active Alarm Device ([ADR 0003](file:///d:/Program/Gravity/personal-projects/Random-Idea/docs/adr/0003-single-active-alarm-device-in-v1.md)):** Displays current `active_device_name` and whether *this* phone is active; one-tap **"Make this my alarm device"** swaps `active_device_id` + `fcm_token` and tears down stale alarms on the old phone.
- **Quiet Hours ([ADR 0005](file:///d:/Program/Gravity/personal-projects/Random-Idea/docs/adr/0005-quiet-hours-no-sender-bypass.md)):** Toggle + Start/End window in local timezone. Applies strictly to alerts from *other* Members (even Essential), never to self-scheduled alarms. Saving Quiet Hours **immediately re-evaluates locally armed future alarms**.
- **Per-Sender Alarm Permissions:** Toggle **"Allow direct alarms"** vs. **"Ask me to accept first"** per co-member inside each Group. Accepting an item in `/approvals` arms the local alarm and marks `synced`; declining marks `declined`.
- **Group Management & Leave Cleanup:** Invite `XXXX-XXXX` copy/share/rotate (owner); shows `X / 10` Member count. Leaving or being removed runs `leave_group` (owner succession to oldest Member, or Group deletion if empty) and immediately cancels that Group's local alarms + deletes cached audio.
- **Delete Account (`/settings/guardrails` -> Account):** In-app confirmation flow invoking `delete-account` Edge Function: purges profile, **Personal Dailies**, `member_alarm_permissions`, and uploaded clips; executes Group owner succession; cancels/relays future **Shared Dailies** created by the user; anonymizes past shared items as *"Former Member"*; signs out and wipes local Drift DB & audio cache.

---

## 8. Flow 7: Offline, Force-Quit & Recovery Flows

| Scenario | System Behavior |
| :--- | :--- |
| **Sender offline on create/edit** | Saved atomically to Drift + `sync_queue`; UI shows *"Waiting for connection..."*; `OutboxSyncWorker` uploads/syncs on reconnect. |
| **Recipient offline or iOS force-quit** | `ForegroundResyncService.syncNow()` runs on launch/resume, pulls missed/updated `daily_recipients`, caches clips, and reconciles native alarms. |
| **Device crosses timezones** | On launch/resume, `flutter_timezone` detects OS timezone drift -> updates `users.timezone` -> immediately re-evaluates **Quiet Hours** across future local alarms. |
| **Audio expired (> 7 days post-schedule)** | `cleanup-expired-voice-clips` deletes Storage objects and client purges local `.m4a`/`.caf` files; card text/notes/checklists/replies remain intact with *"Voice clip expired"*. |
| **OS Exact Alarm / Full-Screen permission revoked** | Non-blocking timeline banner links to OS Settings; falls back safely to standard notification until restored. |
