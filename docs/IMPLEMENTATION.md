# Shared Dailies App (v1) — 4-Week Implementation Roadmap

Actionable build plan for **Shared Dailies App (v1)** translating [shared-dailies-app-v1-blueprint.md](file:///d:/Program/Gravity/personal-projects/Random-Idea/shared-dailies-app-v1-blueprint.md) into concrete engineering tasks, reconciled with all 18 domain decisions.

### Canonical Reference Suite
- **Domain Language & ADRs:** [GLOSSARY.md](file:///d:/Program/Gravity/personal-projects/Random-Idea/GLOSSARY.md) | [docs/adr/](file:///d:/Program/Gravity/personal-projects/Random-Idea/docs/adr/0001-local-scheduling-alarm-relay.md)
- **Agent & Skill Governance:** [AGENTS_AND_RULES.md](file:///d:/Program/Gravity/personal-projects/Random-Idea/docs/AGENTS_AND_RULES.md)
- **Repo & Coding Rules:** [PROJECT_RULES.md](file:///d:/Program/Gravity/personal-projects/Random-Idea/docs/PROJECT_RULES.md)
- **Architecture & NFRs:** [TECHNICAL_REQUIREMENTS.md](file:///d:/Program/Gravity/personal-projects/Random-Idea/docs/TECHNICAL_REQUIREMENTS.md)
- **Postgres & Drift Schema:** [DATABASE_SCHEMA.md](file:///d:/Program/Gravity/personal-projects/Random-Idea/docs/DATABASE_SCHEMA.md)
- **User Journeys & Relay Flows:** [APP_FLOW.md](file:///d:/Program/Gravity/personal-projects/Random-Idea/docs/APP_FLOW.md)
- **Design Tokens & Motion:** [DESIGN.md](file:///d:/Program/Gravity/personal-projects/Random-Idea/docs/DESIGN.md)

---

## 1. Dependency Manifest & Bootstrap

### Flutter (`pubspec.yaml` Core Packages)
- **State & Routing:** `flutter_riverpod`, `riverpod_annotation`, `go_router`, `freezed_annotation`
- **Local Store & Security:** `drift`, `sqlite3_flutter_libs`, `path_provider`, `flutter_secure_storage`, `uuid`, `crypto`
- **Backend & Auth:** `supabase_flutter`, `google_sign_in`, `sign_in_with_apple`
- **Push & Timezone:** `firebase_core`, `firebase_messaging`, `flutter_timezone`, `connectivity_plus`
- **Audio & Alarms:** `record`, `just_audio`, `alarm` (Android), `flutter_local_notifications` (iOS `< 26` Time-Sensitive fallback + Missed/Approval/Quick Reply notifications)
- **Dev / Codegen:** `build_runner`, `drift_dev`, `riverpod_generator`, `freezed`, `json_serializable`, `flutter_lints`, `mocktail`

### Supabase Edge Functions (`supabase/functions/`)
- **Runtime:** Deno (Supabase Edge Runtime)
- **Functions:** `dispatch-alarm-push`, `cleanup-expired-voice-clips` (cron), `delete-account`
- **Dependencies:** `@supabase/supabase-js`, Google OAuth2 JWT signing (`jose` / Web Crypto API) for FCM v1 HTTP API

---

## 2. Week 1 — Auth, Groups, Drift SQLite & Basic Sync

**Goal:** Authenticated **Members** can create/join **Groups** (capped at 10 with owner succession), designate an **Active Alarm Device**, persist **Personal Dailies** and **Shared Dailies** offline-first in Drift SQLite, and sync bidirectionally with Supabase Postgres + Realtime.

### Tasks
1. **Flutter Workspace & Core Scaffold**
   - Files: `pubspec.yaml`, `analysis_options.yaml`, `lib/core/config/app_config.dart`, `lib/core/theme/app_theme.dart`, `lib/app/router.dart`
   - Configure strict analyzer (`strict-casts`, `strict-inference`, `strict-raw-types`), `AppColors`/`AppTypography`/`AppMotion` from `DESIGN.md`, and `go_router` routes (`/timeline`, `/dailies/new`, `/dailies/:id/edit`, `/alarm/:dailyId`, `/settings/guardrails`, `/approvals`).
   - Verify: `flutter analyze` exits `0`.
2. **Supabase Schema, Triggers, RLS, RPCs & Storage Migration**
   - Files: `supabase/migrations/202612200001_init_schema.sql`, `202612200002_triggers_rls_rpcs.sql`, `202612200003_voice_clips_bucket.sql`
   - Create all 8 domain tables (`users` with `active_device_id`/`active_device_name`, `groups`, `group_members`, `member_alarm_permissions`, `dailies` with nullable `group_id`/`created_by`, `daily_checklist_items`, `daily_recipients` with `missed` + `snooze_count`, `daily_quick_replies`), `invite_join_attempts`, indexes, `enforce_group_member_cap` (10), `handle_group_member_departure`, `enforce_daily_creator_only_fields`, `reset_recipients_on_daily_reschedule`, `join_group_by_invite_code`, `leave_group`, RLS policies, and `voice-clips` Storage RLS (group + `personal/{user_id}/` paths).
   - Verify: Apply via `supabase` MCP (`apply_migration`), check `get_advisors` returns zero un-RLSed tables, and run SQL tests proving Personal Daily privacy, 10-member cap, owner succession, and non-creator field locks.
3. **Auth, Active Alarm Device & Timezone Sync**
   - Files: `lib/core/security/secure_token_storage.dart`, `lib/features/auth/data/auth_repository.dart`, `lib/features/auth/presentation/auth_screen.dart`, `lib/features/auth/presentation/profile_setup_screen.dart`, `supabase/functions/delete-account/index.ts`
   - Wire Email OTP/Magic Link, Google & Apple Sign-In, Keychain/Keystore storage, persistent `active_device_id`, OS timezone sync on launch/resume, and the `delete-account` Edge Function scaffold.
   - Verify: Widget + unit tests pass (`flutter test test/features/auth/`).
4. **Group Creation, Invite Join & Leave Cleanup**
   - Files: `lib/features/groups/data/group_repository.dart`, `lib/features/groups/presentation/group_onboarding_screen.dart`
   - Implement Crockford Base32 `XXXX-XXXX` generator, `join_group_by_invite_code` (rate-limit & 10-member cap errors), and `leave_group` with immediate local alarm/audio wipe for that Group.
   - Verify: Unit tests for invite normalization/errors + local cleanup verification.
5. **Drift Schema, Atomic `sync_queue` Outbox & Realtime Sync**
   - Files: `lib/core/database/app_database.dart`, `lib/core/database/tables/*.dart`, `lib/features/sync/data/outbox_sync_worker.dart`, `lib/features/sync/data/foreground_resync_service.dart`
   - Implement mirrors (`local_dailies`, `local_daily_checklist_items`, `local_daily_recipients`, `local_daily_quick_replies`, etc.) plus `sync_queue`, `local_voice_clips`, and `local_scheduled_alarms`. Commit domain mutations + `sync_queue` in one `transaction()`.
   - Verify: TDD unit tests using `NativeDatabase.memory()` proving atomic rollback, UUIDv4 `idempotency_key` deduplication, and sequential backoff retries.

---

## 3. Week 2 — Local Alarm Engine & Core Screens UI

**Goal:** Native local alarms fire reliably over the lock screen on Android and iOS (`AlarmKit` on iOS 26+, Time-Sensitive `.caf` fallback on iOS `< 26`) with 60s timeout, max 3 snoozes, and overlap queueing; Unified Timeline, Day Strip, Create/Edit Daily Modal, and Alarm Overlay match `DESIGN.md`.

### Tasks
1. **Android Exact Alarm, Full-Screen Intent & Boot Persistence**
   - Files: `android/app/src/main/AndroidManifest.xml`, `android/app/src/main/res/xml/network_security_config.xml`, `lib/features/alarms/engine/android_alarm_engine.dart`
   - Configure `SCHEDULE_EXACT_ALARM`/`USE_EXACT_ALARM`, `USE_FULL_SCREEN_INTENT`, `RECEIVE_BOOT_COMPLETED`, `android:exported="false"` on internal receivers/services, `cleartextTrafficPermitted="false"`, and `alarm` package integration + reboot re-registration from `local_scheduled_alarms`.
   - Verify: Unit tests for engine adapter + physical Android lock-screen alarm test.
2. **iOS 26+ `AlarmKit` Bridge & iOS `< 26` Time-Sensitive `.caf` Fallback**
   - Files: `ios/Runner/AlarmKitBridge.swift`, `ios/Runner/AudioConverter.swift`, `ios/Runner/Info.plist`, `lib/features/alarms/engine/ios_alarm_engine.dart`
   - Implement `MethodChannel('com.shareddailies.alarmkit')` branching on `operatingSystemVersion.majorVersion >= 26` (`AlarmManager.shared` vs. `<= 15s` `.caf` in `Library/Sounds/` + `.timeSensitive` notification).
   - Verify: Swift/Dart unit tests for path validation (`../` rejection), duration clamping, and OS-branch routing.
3. **Full-Screen Alarm Overlay, Overlap Queue, 60s Timeout & 3-Snooze Limit (`/alarm/:dailyId`)**
   - Files: `lib/features/alarms/presentation/alarm_overlay_screen.dart`, `lib/features/alarms/application/alarm_playback_controller.dart`, `lib/features/alarms/application/alarm_playback_queue.dart`
   - Build always-dark nightstand UI (`alarmScrim`), 1s gentle chime + looped cached clip (`just_audio`), `60s` ring cap transitioning to `'missed'` + persistent Listen notification, FIFO `AlarmPlaybackQueue` for overlapping same-minute triggers, `Dismiss`, `Snooze (10m)` capped at `snooze_count == 3`, and `Quick Reply` (`<= 140` chars -> `daily_quick_replies`).
   - Verify: Unit & widget tests for 60s timeout -> `missed`, 3-snooze cap, FIFO overlap queue, and `MediaQuery.disableAnimations`.
4. **Unified Timeline, Day Strip & Create/Edit Daily Modal UI**
   - Files: `lib/features/timeline/presentation/timeline_screen.dart`, `lib/features/timeline/presentation/widgets/timeline_daily_card.dart`, `lib/features/timeline/presentation/widgets/day_strip.dart`, `lib/features/dailies/presentation/daily_editor_sheet.dart`
   - Build unified **"All"** default timeline + Group filter chips, horizontal day strip (Yesterday / Today / Next 7 days + calendar jump), expandable multi-recipient badge (*"2/3 synced ✓"*), *"Duplicate for tomorrow"* action, Private Personal vs. Shared Daily scope, *"Also wake me up"* toggle, and co-member read-only schedule lock with editable notes/checklists.
   - Verify: Widget tests + `flutter_a11y_agent` inspection across light/dark themes.

---

## 4. Week 3 — Voice Recording, Storage, 7-Day Retention & FCM Relay

**Goal:** Senders record 5–15s `.m4a` voice clips, upload them to private Storage, relay creates/updates/soft-deletes/Quick Replies via `dispatch-alarm-push`, and enforce 7-day retention + in-card replay.

### Tasks
1. **Hold-to-Record Voice Clip Module (5–15s) & In-Card Replay**
   - Files: `lib/features/dailies/presentation/widgets/voice_recorder_control.dart`, `lib/features/dailies/data/voice_clip_validator.dart`, `lib/features/dailies/presentation/widgets/voice_clip_player.dart`
   - Record AAC-LC `.m4a` (`audio/mp4`, mono, 44.1 kHz, 64 kbps, `<= 1.5 MB`), enforce `5,000 ms`–`15,000 ms`, validate magic bytes (`ftyp` / `OggS`), support preview + in-card replay (showing *"Voice clip expired"* once `voice_clip_path` is purged).
   - Verify: Unit tests for duration bounds, size ceiling, and invalid magic-byte rejection.
2. **Private Storage Upload, Signed URL Cache & 7-Day Retention**
   - Files: `lib/features/sync/data/voice_clip_storage_service.dart`, `lib/features/sync/data/local_clip_cache_service.dart`, `supabase/functions/cleanup-expired-voice-clips/index.ts`
   - Upload to `{group_id}/{daily_id}/{uuid}.m4a` or `personal/{user_id}/{daily_id}/{uuid}.m4a`, cache via `<= 900s` signed URLs, purge local `.m4a`/`.caf` files `> 7 days` post-`scheduled_at`, and deploy daily cron Edge Function clearing expired cloud clips while preserving text/notes/checklists/replies.
   - Verify: Integration test verifying unauthorized access fails (`403`) and 7-day expiry purge deletes audio without deleting Daily metadata.
3. **`dispatch-alarm-push` Edge Function (Upsert, Cancel & Quick Reply)**
   - Files: `supabase/functions/dispatch-alarm-push/index.ts`, `supabase/migrations/202612200004_alarm_push_webhooks.sql`
   - Trigger on `daily_recipients INSERT`, `dailies UPDATE` (`scheduled_at`/`alarm_type`/`voice_clip_path`/`deleted_at`), and `daily_quick_replies INSERT`. Send data-only high-priority FCM/APNs to recipient's `active_device_id` (`action = 'upsert' | 'cancel'`), and active push **only to Daily creator** for Quick Replies. Enforce per-group burst rate limits.
   - Verify: Deno unit tests + Strix API security checks (`401`/`403` on spoofed IDs/non-members).
4. **Self-Recipient Fast Path & Recipient Background FCM Handler**
   - Files: `lib/features/alarms/background/fcm_background_handler.dart`, `lib/features/alarms/application/local_alarm_scheduler.dart`
   - Route self-recipients (`user_id == created_by`) directly to local OS scheduling without FCM. On remote push in background isolate: handle `cancel`, cancel stale alarm on edit, check `member_alarm_permissions` (re-entering `awaiting_approval` on non-direct time/voice edits), check **Quiet Hours** (ignoring self-alarms, strictly downgrading others even if Essential), cache audio (with chime fallback after 3 retries), arm OS alarm, and ACK `synced`.
   - Verify: Unit tests for every relay branch + live two-device relay tests (create, reschedule, delete, Quick Reply).

---

## 5. Week 4 — Battery Status, Quiet Hours, Account Lifecycle & QA

**Goal:** Unified Battery Status / Survival Mode, dynamic Quiet Hours & timezone re-evaluation, Active Alarm Device switching, Leave Group / Delete Account flows, and physical-device E2E + security + a11y sign-off.

### Tasks
1. **Unified User-Global Battery Status & Survival Mode**
   - Files: `lib/features/timeline/presentation/widgets/battery_status_bar.dart`, `lib/features/timeline/application/survival_mode_filter.dart`
   - Implement single tap-to-switch `full_send` / `normal` / `survival` pills synced globally via Drift + Realtime; dim non-essential Dailies (`0.42` opacity) and swap in `fallback_note_text` without altering alarm behavior.
   - Verify: Widget tests proving single-switch behavior, Realtime sync, and visual-only guarantee.
2. **Quiet Hours Re-Evaluation, Active Device Switch & Pending Approvals**
   - Files: `lib/features/guardrails/domain/quiet_hours_evaluator.dart`, `lib/features/guardrails/application/alarm_guardrail_reevaluator.dart`, `lib/features/guardrails/presentation/guardrails_settings_screen.dart`, `lib/features/guardrails/presentation/pending_approvals_screen.dart`
   - Implement IANA-timezone Quiet Hours evaluator (midnight wraparound, DST, `created_by != currentUserId` check), immediate `reconcileFutureAlarms()` on Quiet Hours edit or OS timezone change, *"Make this my alarm device"* switch (tearing down alarms on superseded device), per-sender `member_alarm_permissions` toggles, and `/approvals` Accept/Decline actions.
   - Verify: Exhaustive TDD unit tests covering DST, overnight wraparound, self-alarm exemption, and retroactive re-evaluation.
3. **In-App Delete Account & Physical Device E2E Matrix**
   - Files: `lib/features/auth/presentation/delete_account_dialog.dart`, finalized `supabase/functions/delete-account/index.ts`
   - Complete & test `delete-account` end-to-end (purge Personal Dailies/permissions/clips, Group succession, cancel future Shared Dailies, anonymize past Shared Dailies as *"Former Member"*, wipe local Drift/cache).
   - Run full physical-device E2E matrix on Android (locked screen, Doze, reboot, OEM battery prompt) & iOS (`>= 26` AlarmKit and `< 26` Time-Sensitive `.caf` + force-quit foreground resync):
     - Create -> reschedule -> soft-delete relay; 60s timeout -> `missed` + Listen; 3-snooze cap; overlapping same-minute alarms; Quick Reply creator-only push; 7-day audio replay; Leave Group alarm wipe.
4. **Final Security, Accessibility & Zero-Drift Sign-Off**
   - Run `flutter analyze`, `flutter test --coverage`, Supabase `get_advisors`, Strix pentesting on auth/invite/push/`delete-account` Edge Functions, `flutter_a11y_agent` across all screens, `egm-drift-report` against `docs/` + `GLOSSARY.md` + `docs/adr/`, and `ponytail-review`.

---

## 6. Weekly Definition of Done (Verification Gate)

Every week closes only when:
- [ ] `flutter analyze` passes with 0 warnings/errors.
- [ ] All unit & widget tests written for the week's slice pass after the final edit.
- [ ] `supabase` `get_advisors` and RLS tests confirm zero unauthorized data access.
- [ ] `flutter_a11y_agent` reports zero WCAG 2.2 AA violations on modified UI.
- [ ] `egm-drift-report` confirms zero divergence from [DATABASE_SCHEMA.md](file:///d:/Program/Gravity/personal-projects/Random-Idea/docs/DATABASE_SCHEMA.md), [APP_FLOW.md](file:///d:/Program/Gravity/personal-projects/Random-Idea/docs/APP_FLOW.md), [GLOSSARY.md](file:///d:/Program/Gravity/personal-projects/Random-Idea/GLOSSARY.md), and `docs/adr/0001`–`0006`.
- [ ] Clean secret check (`git status` / `.gitignore` verified for public repo), pushed on branch `week-N` (`git push -u origin week-N`), merged to `main` (`--no-ff`), tagged `week-N`, and pushed (`git push origin main --follow-tags`) before branching `week-(N+1)` from `main`.
