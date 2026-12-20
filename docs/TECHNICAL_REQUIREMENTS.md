# Shared Dailies App (v1) — Technical Requirements & Architecture

Canonical technical specification for **Shared Dailies App (v1)**, implementing [shared-dailies-app-v1-blueprint.md](file:///d:/Program/Gravity/personal-projects/Random-Idea/shared-dailies-app-v1-blueprint.md) in compliance with [PROJECT_RULES.md](file:///d:/Program/Gravity/personal-projects/Random-Idea/docs/PROJECT_RULES.md), [AGENTS_AND_RULES.md](file:///d:/Program/Gravity/personal-projects/Random-Idea/docs/AGENTS_AND_RULES.md), [GLOSSARY.md](file:///d:/Program/Gravity/personal-projects/Random-Idea/GLOSSARY.md), and [docs/adr/](file:///d:/Program/Gravity/personal-projects/Random-Idea/docs/adr/0001-local-scheduling-alarm-relay.md).

---

## 1. Platform, SDK & Stack Matrix

| Component | Requirement / Version Floor | Notes |
| :--- | :--- | :--- |
| **Flutter SDK** | `>= 3.29.0` | Single codebase for Android & iOS |
| **Dart SDK** | `>= 3.7.0` | Strict analysis (`strict-casts`, `strict-inference`, `strict-raw-types`) |
| **Android Target** | `minSdk 26` (Android 8.0), `targetSdk 35` (Android 15) | Required for notification channels, Exact Alarms, and Full-Screen Intent |
| **iOS Target** | Deployment target `16.0` | Runtime OS branch: `>= 26.0` uses `AlarmKit`; `< 26.0` uses Time-Sensitive `.caf` fallback |
| **Local Database** | **Drift (SQLite)** (`drift` + `sqlite3_flutter_libs`) | Authoritative offline-first store + `sync_queue` outbox |
| **State & Routing** | `flutter_riverpod` (`riverpod_annotation`) + `go_router` | Reactive Drift stream bindings |
| **Backend** | **Supabase** (Auth, Postgres 15+, Realtime, Storage, Edge Functions) | Deno runtime for 3 Edge Functions (`dispatch-alarm-push`, `cleanup-expired-voice-clips`, `delete-account`) |
| **Push Relay** | **Firebase Cloud Messaging (FCM v1)** + **APNs** | Silent high-priority data messages for alarm relay; active push for Quick Replies & Missed/Approval notices |
| **Android Alarm Engine** | `alarm` Flutter package (`android_exact`) | Exact alarms, Full-Screen Intent, `BOOT_COMPLETED` persistence |
| **iOS 26+ Alarm Engine** | Custom Swift `MethodChannel` (`com.shareddailies.alarmkit`) | Wraps Apple `AlarmKit` framework |
| **iOS `< 26` Fallback** | `flutter_local_notifications` (`ios_timesensitive_fallback`) | `.timeSensitive` interruption + `<= 15s` `.caf` custom sound |
| **Audio Record/Play** | `record` (AAC-LC `.m4a`) + `just_audio` | Hold-to-record capture, alarm loop playback & 7-day in-card replay |

---

## 2. System Architecture

```mermaid
flowchart LR
  subgraph Client["Flutter App (Android / iOS)"]
    UI["Screens & Riverpod"]
    Drift["Drift SQLite + sync_queue"]
    Cache["App Support Audio Cache (.m4a / .caf, 7d TTL)"]
    Native["Native Alarm Bridge (Android alarm / iOS AlarmKit / iOS TimeSensitive)"]
    UI <--> Drift
    UI --> Native
    Native --> Cache
  end

  subgraph Supabase["Supabase Cloud"]
    Auth["Supabase Auth (Email OTP, Google, Apple)"]
    PG["Postgres + RLS + Triggers + RPCs"]
    RT["Supabase Realtime"]
    Storage["Private Bucket: voice-clips (7d retention)"]
    EF1["Edge Function: dispatch-alarm-push"]
    EF2["Cron Function: cleanup-expired-voice-clips"]
    EF3["Edge Function: delete-account"]
    PG --> EF1
    EF2 --> Storage
    EF3 --> PG
    EF3 --> Storage
    EF3 --> Auth
  end

  subgraph Push["Push Network"]
    FCM["FCM v1 / APNs"]
  end

  UI <--> Auth
  Drift <--> PG
  RT --> Drift
  Client <--> Storage
  EF1 --> FCM
  FCM -->|"Silent high-priority data push / Quick Reply"| Native
```

---

## 3. Authentication, Active Alarm Device & Timezone Sync

- **Supported Providers (v1):**
  1. **Email OTP / Magic Link** (Supabase Auth passwordless flow; OTP TTL `<= 5 minutes`, Magic Link TTL `<= 15 minutes`, single-use).
  2. **Google Sign-In** (`google_sign_in` + Supabase `signInWithIdToken`).
  3. **Apple Sign-In** (`sign_in_with_apple` + Supabase `signInWithIdToken`).
- **Session Persistence & Rotation:** Store Supabase tokens via `flutter_secure_storage` (iOS Keychain `first_unlock_this_device`, Android Keystore / EncryptedSharedPreferences). Enable single-use refresh token rotation.
- **Single Active Alarm Device ([ADR 0003](file:///d:/Program/Gravity/personal-projects/Random-Idea/docs/adr/0003-single-active-alarm-device-in-v1.md)):**
  - Each phone generates a persistent app-scoped `device_id` stored in secure storage.
  - Only the phone whose `device_id` matches `users.active_device_id` stores its `fcm_token` on `users` and schedules incoming alarms.
  - When a **Member** taps *"Make this my alarm device"* in Settings, `users.active_device_id`, `active_device_name`, `fcm_token`, `platform`, and `os_major_version` update to the new device; the previous device detects the mismatch on foreground/push and cancels stale local alarms.
- **Automatic Timezone Sync:**
  - Every `dailies.scheduled_at` is stored as an absolute `TIMESTAMPTZ` instant and rendered in the viewing **Member**'s local timezone.
  - On app launch and `AppLifecycleState.resumed`, `flutter_timezone` compares OS timezone against `users.timezone`. If changed, the app updates `users.timezone` and runs `AlarmGuardrailReevaluator.reconcileFutureAlarms()` immediately.

---

## 4. Offline-First Sync & Atomic Outbox Contract

Per [database-sync.md](file:///C:/Users/lance/.agents/rules/database-sync.md):

- **Authoritative Local Writes:** Every mutation (create/edit/delete **Daily**, toggle checklist, update `battery_mode`, send **Quick Reply**, update `sync_status`) commits to Drift SQLite and appends a row to `sync_queue` in a single `db.transaction(...)`.
- **Idempotency Keys:** `dailies`, `daily_checklist_items`, `daily_quick_replies`, and `sync_queue` entries carry a client-generated UUIDv4 `idempotency_key` backed by Postgres `UNIQUE(idempotency_key)`.
- **Sequential Dispatch:** `OutboxSyncWorker` processes `sync_queue` sequentially per `entity_id` with exponential backoff + jitter (`2s`, `4s`, `8s`, `16s`, `32s`, max `5m`).
- **Realtime & Foreground Resync:** Subscribe to Supabase Realtime `postgres_changes` for personal `dailies` (`created_by = auth.uid()`) and all active `group_id`s. On launch, resume, or reconnect, `ForegroundResyncService.syncNow()` flushes `sync_queue`, pulls missed/updated **Dailies**, caches missing audio, reconciles local alarms, and purges expired audio (`scheduled_at + 7 days < now`).

---

## 5. Local-Scheduling Relay, Updates & Quick Replies

Per [ADR 0001](file:///d:/Program/Gravity/personal-projects/Random-Idea/docs/adr/0001-local-scheduling-alarm-relay.md), push notifications never act as the alarm itself:

1. **Self-Recipient Fast Path:**
   - For **Personal Dailies** (`group_id IS NULL`) or when the creator includes themselves in `daily_recipients` (`user_id = created_by`), the creator's **Active Alarm Device** registers the native OS alarm locally and sets `sync_status = 'synced'` without sending an FCM push.
2. **Sender Upload & Relay (`dispatch-alarm-push`):**
   - Triggered on `daily_recipients INSERT` (`user_id != dailies.created_by`), on `dailies UPDATE` when `scheduled_at`, `alarm_type`, `voice_clip_path`, or `deleted_at` changes, and on `daily_quick_replies INSERT`.
   - **Alarm Upsert / Cancel Payload (`action = 'upsert' | 'cancel'`):**
     - Verifies membership and targets `users.fcm_token` (`active_device_id`).
     - If `deleted_at IS NOT NULL` or `alarm_type == 'silent'`, sends `action = 'cancel'` so recipients disarm local alarms.
     - Otherwise mints a `<= 900s` (15m) signed URL for `voice_clip_path` and sends a data-only high-priority FCM (`priority: "high"`) / APNs background (`content-available: 1`) message containing non-PII IDs (`daily_id`, `group_id`, `action`, `alarm_type`, `scheduled_at`, `signed_clip_url`).
   - **Quick Reply Push (`mode = 'quick_reply'`):**
     - Sends a standard active push notification **only to the Daily's creator** (`dailies.created_by`) with sender display name + truncated preview; `synced`, `snoozed`, `dismissed`, and `missed` states update quietly via Realtime without push spam.
3. **Recipient Background Handler Evaluation Order:**
   - If `action == 'cancel'`: cancel `local_scheduled_alarms` entry and return.
   - If `action == 'upsert'` on an already-armed Daily where `scheduled_at` or `voice_clip_path` changed: cancel the prior native alarm first.
   - **Alarm Permission Check:** Read `member_alarm_permissions(group_id, sender_id, recipient_id)`. If `allow_direct_alarms == false` (including when a non-direct sender edits time/voice on a previously accepted Daily), set `sync_status = 'awaiting_approval'` and show a non-alarm approval notification.
   - **Quiet Hours Check ([ADR 0005](file:///d:/Program/Gravity/personal-projects/Random-Idea/docs/adr/0005-quiet-hours-no-sender-bypass.md)):** Evaluate `scheduled_at` in recipient's `users.timezone` against `[quiet_hours_start, quiet_hours_end]` (with midnight wraparound). Only applies when `created_by != auth.uid()`. If inside Quiet Hours (even if `is_essential == true`), set `downgraded_by_quiet_hours = true`, `sync_status = 'synced'`, and schedule a silent notification + lock-screen note.
   - **Audio Cache & Arm:** Download `.m4a` (`<= 1.5 MB`, verify magic bytes), save under `ApplicationSupportDirectory/voice_clips/{daily_id}.m4a` (plus `.caf` in `Library/Sounds/` on iOS `< 26`), arm native OS alarm, and update `daily_recipients.sync_status = 'synced'`. (If download fails after 3 short retries, arm alarm with bundled gentle chime fallback.)

---

## 6. Platform Alarm Engine, Ringing, Snooze & Overlap Rules

### Ringing, Timeout, Snooze & Overlap Contract
- **60-Second Ring Timeout:** A ringing **Voice Alarm** plays a 1s gentle chime intro followed by the looped cached voice clip for at most **60 seconds**. If neither dismissed nor snoozed by `60s`, playback stops cleanly, `daily_recipients.sync_status` updates to `'missed'`, and a persistent **"Missed alarm from [Name]"** notification appears with a one-tap **Listen** action.
- **Max 3 Snoozes (`10m` / `600s`):** Each snooze increments `daily_recipients.snooze_count` (and `local_scheduled_alarms.snooze_count`) up to `3`. When `snooze_count == 3`, the **Snooze (10m)** button is disabled (`"Snooze limit reached (3/3)"`).
- **Sequential Overlap Queue:** `AlarmPlaybackQueue` guarantees only one alarm rings at a time. Same-minute or overlapping triggers queue FIFO and surface the next **Alarm Overlay** immediately when the active alarm is dismissed, snoozed, or hits its 60s timeout.

### Android (`alarm_engine = 'android_exact'`)
- Manifest permissions: `SCHEDULE_EXACT_ALARM` / `USE_EXACT_ALARM`, `USE_FULL_SCREEN_INTENT`, `RECEIVE_BOOT_COMPLETED`, `WAKE_LOCK`, `POST_NOTIFICATIONS`, `RECORD_AUDIO`, `FOREGROUND_SERVICE` / `FOREGROUND_SERVICE_MEDIA_PLAYBACK`.
- Set `android:exported="false"` on internal Services/Receivers; re-register all future `local_scheduled_alarms` on `BOOT_COMPLETED` and `MY_PACKAGE_REPLACED`; prompt OEM battery optimization exemption during onboarding/settings.

### iOS (`>= 26.0`: `ios_alarmkit` | `< 26.0`: `ios_timesensitive_fallback`)
- Native Swift bridge checks `ProcessInfo.processInfo.operatingSystemVersion.majorVersion`.
- **iOS 26+:** Uses `AlarmManager.shared` (`AlarmKit`) via `MethodChannel('com.shareddailies.alarmkit')`.
- **iOS `< 26`:** Converts cached `.m4a` to `<= 15s` Linear PCM `.caf` in `Library/Sounds/` and schedules `UNNotificationRequest` with `interruptionLevel = .timeSensitive`. Runs foreground resync on resume to recover silent pushes throttled after force-quit.

---

## 7. Audio, 7-Day Retention & Storage Constraints

| Parameter | Specification |
| :--- | :--- |
| **Duration** | Minimum `5,000 ms` (5s), Maximum `15,000 ms` (15s) |
| **Preferred Codec / Container** | AAC-LC in `.m4a` (`audio/mp4`), mono, `44.1 kHz`, `64 kbps` (~120 KB for 15s); `.opus` also accepted |
| **Max File Size** | `1,572,864 bytes` (`1.5 MB`) enforced client-side, bucket policy, and Edge validation |
| **Magic-Byte Verification** | Validate `ftyp` (`M4A ` / `mp42` / `isom`) or `OggS` header before upload & before local playback |
| **Storage Bucket & Paths** | Private `voice-clips` (`public = false`): `{group_id}/{daily_id}/{uuid}.m4a` or `personal/{user_id}/{daily_id}/{uuid}.m4a` |
| **Signed URL TTL** | `<= 900 seconds` (15 minutes) |
| **Audio Retention ([ADR 0006](file:///d:/Program/Gravity/personal-projects/Random-Idea/docs/adr/0006-seven-day-voice-clip-retention.md))** | **7 days** after `dailies.scheduled_at`. `cleanup-expired-voice-clips` cron purges expired cloud objects daily and sets `voice_clip_path = NULL` (keeping title/notes/checklists/replies intact); client purges local `.m4a`/`.caf` files `> 7 days` past `scheduled_at` and immediately on Group leave/removal. |

---

## 8. Security, Lifecycle & Performance NFRs

### Security, Lifecycle & Abuse Protection
- **TLS & Pinning:** TLS 1.2+ (1.3 preferred), `cleartextTrafficPermitted="false"`, certificate pinning in production Android `network_security_config.xml` and iOS ATS.
- **Native Bridge Validation:** Validate UUIDs, finite timestamps, and canonical paths inside `ApplicationSupportDirectory` / `Library/Sounds/` before crossing `MethodChannel`.
- **Rate Limiting:** `join_group_by_invite_code`: max `5` failed attempts / 15m (`Crockford Base32` `XXXX-XXXX`); `dispatch-alarm-push`: max `20` pushes / minute / group.
- **Group Cap & Leave Cleanup:** Groups cap at `10` **Members** (`enforce_group_member_cap` trigger); leaving or removal (`leave_group` RPC) runs owner succession and triggers immediate local cancellation of that Group's `local_scheduled_alarms` + deletion of cached clips.
- **Account Deletion (`delete-account` Edge Function):** Authenticated in-app endpoint that deletes user's **Personal Dailies**, `member_alarm_permissions`, uploaded voice clips, cancels/relays future **Shared Dailies** created by the user, executes **Group** owner succession / empty group deletion, anonymizes past **Shared Dailies** (`created_by = NULL`, `created_by_deleted = true`), and deletes `auth.users`.

### Performance Targets
- **Cold App Start to Interactive Timeline:** `< 1,500 ms` (renders immediately from Drift SQLite).
- **Timeline Frame Budget:** `<= 16 ms`/frame (60 fps) / `<= 8 ms` (120 Hz ProMotion).
- **Local Mutation Latency:** `< 50 ms` from tap to Drift commit + UI update.
- **Relay Delivery Latency (Active Network):** `< 5 seconds` from sender upload completion to recipient `sync_status = 'synced'`.
