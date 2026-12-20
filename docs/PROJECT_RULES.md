# Shared Dailies App (v1) — Project Rules & Engineering Standards

This document defines the **repository-level engineering, code style, architecture, and workflow rules** for **Shared Dailies App (v1)**.
- For AI agent orchestration, skill routing, and machine-wide guardrails, see [AGENTS_AND_RULES.md](file:///d:/Program/Gravity/personal-projects/Random-Idea/docs/AGENTS_AND_RULES.md).
- For canonical domain terminology, see [GLOSSARY.md](file:///d:/Program/Gravity/personal-projects/Random-Idea/GLOSSARY.md).
- For hard-to-reverse architectural trade-offs, see [docs/adr/](file:///d:/Program/Gravity/personal-projects/Random-Idea/docs/adr/0001-local-scheduling-alarm-relay.md).

---

## 1. Scope Freeze & YAGNI Discipline

All contributions must strictly honor the v1 scope in [shared-dailies-app-v1-blueprint.md](file:///d:/Program/Gravity/personal-projects/Random-Idea/shared-dailies-app-v1-blueprint.md) and our settled ADRs:

- **Allowed in v1:**
  - Unified **"All"** Timeline + Group filter + horizontal day strip (one-off **Personal Dailies** and **Shared Dailies**, plus *"Duplicate for tomorrow"* per [ADR 0002](file:///d:/Program/Gravity/personal-projects/Random-Idea/docs/adr/0002-one-off-dailies-without-recurrence-in-v1.md)).
  - Little Notes, Checklists, and **Quick Replies** (with creator-only schedule/alert/voice controls and co-member note/checklist collaboration).
  - **Voice-Note-as-Alarm** local-scheduling relay targeting a **Member**'s single **Active Alarm Device** ([ADR 0001](file:///d:/Program/Gravity/personal-projects/Random-Idea/docs/adr/0001-local-scheduling-alarm-relay.md), [ADR 0003](file:///d:/Program/Gravity/personal-projects/Random-Idea/docs/adr/0003-single-active-alarm-device-in-v1.md)), 7-day audio retention ([ADR 0006](file:///d:/Program/Gravity/personal-projects/Random-Idea/docs/adr/0006-seven-day-voice-clip-retention.md)), 60s ring timeout -> **Missed Alarm**, max 3 snoozes, sequential overlap queueing.
  - Unified user-global **Battery Status** (`full_send` / `normal` / `survival`, visual-only per [ADR 0004](file:///d:/Program/Gravity/personal-projects/Random-Idea/docs/adr/0004-survival-mode-visual-only-quiet-hours-silences.md)).
  - **Quiet Hours** (strictly downgrades incoming alerts from other **Members**, never self-scheduled alarms, per [ADR 0005](file:///d:/Program/Gravity/personal-projects/Random-Idea/docs/adr/0005-quiet-hours-no-sender-bypass.md)), per-sender-to-recipient **Alarm Permissions**, **Groups** capped at 10 **Members** with owner succession, and in-app **Delete Account**.
- **Frozen / Excluded from v1 (Deferred to v2):**
  - Repeating/recurring Daily templates (`RRULE`, daily/weekday schedules per [ADR 0002](file:///d:/Program/Gravity/personal-projects/Random-Idea/docs/adr/0002-one-off-dailies-without-recurrence-in-v1.md)).
  - Multi-device alarm fan-out (`user_devices` per [ADR 0003](file:///d:/Program/Gravity/personal-projects/Random-Idea/docs/adr/0003-single-active-alarm-device-in-v1.md)).
  - Domino Shifting (auto-rippling linked schedule delays).
  - Two-way Google/Apple Calendar sync (`CalDAV`, external calendar OAuth).
- **Rule:** Do not add speculative database columns, UI toggles, feature flags, or abstraction layers for v2 features. Follow the 7-rung Necessity Ladder from [ponytail.md](file:///C:/Users/lance/.agents/rules/ponytail.md).

---

## 2. Canonical Repository Layout (Feature-First)

```text
shared_dailies/
├── lib/
│   ├── main.dart                          # App bootstrap, secure storage init, background FCM handler registration
│   ├── app/
│   │   ├── app.dart                       # Root MaterialApp.router + ThemeExtension injection
│   │   ├── router.dart                    # go_router routes & auth/group guards
│   │   └── di.dart                        # Top-level Riverpod overrides if needed
│   ├── core/
│   │   ├── config/                        # Env config (--dart-define), constants (audio limits, 60s ring, snooze 600s)
│   │   ├── database/                      # Drift AppDatabase, tables, DAOs, sync_queue outbox
│   │   ├── network/                       # Supabase client wrapper, connectivity observer
│   │   ├── security/                      # flutter_secure_storage wrapper, input validators
│   │   ├── theme/                         # Design tokens, Warm & Tactile light/dark ThemeData
│   │   └── widgets/                       # Shared accessible primitives (min 44x44 targets, press scale)
│   └── features/
│       ├── auth/                          # Email OTP/Magic Link, Google & Apple Sign-In, profile/timezone, Delete Account
│       ├── groups/                        # Group creation, XXXX-XXXX invite join, 10-member cap, leave/succession
│       ├── timeline/                      # Unified All/Group filter, day strip, Battery Status pills, Survival Mode
│       ├── dailies/                       # Create/Edit Daily sheet, Personal vs Shared, checklists, voice recorder, replay
│       ├── alarms/                        # Local alarm engine (Android alarm pkg, iOS AlarmKit/TimeSensitive), overlay, queue
│       ├── guardrails/                    # Quiet Hours, member_alarm_permissions toggles, Pending Approvals, Active Device
│       └── sync/                          # Outbox worker, Realtime listeners, foreground resync, 7-day cache cleanup
├── android/                               # AndroidManifest permissions, network_security_config.xml, Kotlin config
├── ios/                                   # Runner/AlarmKitBridge.swift (MethodChannel), Info.plist, Sounds/
├── supabase/
│   ├── migrations/                        # Sequential SQL migrations (tables, indexes, RLS, triggers, RPCs, buckets)
│   └── functions/
│       ├── dispatch-alarm-push/           # Deno Edge Function: INSERT/UPDATE/delete relay + Quick Reply creator push
│       ├── cleanup-expired-voice-clips/   # Scheduled cron Edge Function: purge Storage voice clips 7 days post-schedule
│       └── delete-account/                # Authenticated Edge Function: account deletion, succession & anonymization
├── test/                                  # Unit & widget tests mirroring lib/
├── integration_test/                      # End-to-end Flutter integration tests
└── docs/                                  # Canonical specification & ADR suite
```

---

## 3. Dart & Flutter Coding Standards

### Static Analysis & Type Safety
`analysis_options.yaml` must enable strict mode with zero warnings tolerated in CI:
- `strict-casts: true`
- `strict-inference: true`
- `strict-raw-types: true`
- Enforce `flutter_lints` plus `avoid_print`, `prefer_const_constructors`, `prefer_final_locals`, `unawaited_futures`, and `discarded_futures`.

### Ubiquitous Language & Data Modeling
- **Follow `GLOSSARY.md` Everywhere:** Use `Daily` (`PersonalDaily`, `SharedDaily`) instead of `Event`/`Block`/`Task` in new Dart symbols, UI copy, routes (`/dailies/new`), and database tables (`dailies`, `daily_checklist_items`, `daily_recipients`, `daily_quick_replies`).
- **Riverpod Only:** Use `flutter_riverpod` + `riverpod_annotation` (`@riverpod`). Do not mix `Bloc`, `Provider`, or `GetX`.
- **Offline-First Single Source of Truth:** UI providers must watch Drift SQLite streams (`Stream<T>`), never raw Supabase HTTP responses. Mutations write to Drift + `sync_queue` atomically first, then sync asynchronously.
- **Immutable State:** Use `freezed` or immutable `@immutable` classes for state/DTOs. Never mutate state objects in place.
- **No UI-Thread Blocking:** Never invoke synchronous native platform channels, file I/O (`dart:io` sync methods), or audio transcoding on the main UI isolate.

### UI & Design Token Discipline
- **Zero Hardcoded Colors/Spacing/Durations:** Always read from the `AppColors`, `AppTypography`, `AppSpacing`, and `AppMotion` theme extensions defined in [DESIGN.md](file:///d:/Program/Gravity/personal-projects/Random-Idea/docs/DESIGN.md).
- **Accessibility Floor:** Every interactive widget must meet `>= 44x44` logical px hit area, provide explicit `Semantics` labels where icons lack text, and honor `MediaQuery.disableAnimationsOf(context)`.

---

## 4. Naming Conventions

| Layer | Convention | Examples |
| :--- | :--- | :--- |
| **Dart files & directories** | `snake_case.dart` | `timeline_screen.dart`, `sync_queue_dao.dart`, `dailies/` |
| **Dart types & enums** | `UpperCamelCase` | `BatteryMode`, `SyncStatus`, `AlarmEngine`, `DailyModel` |
| **Riverpod providers** | `lowerCamelCase` + `Provider` suffix | `activeGroupFilterProvider`, `timelineDailiesProvider` |
| **SQL tables, columns & functions** | `snake_case` (plural tables) | `dailies`, `daily_recipients`, `member_alarm_permissions`, `is_group_member` |
| **Supabase Edge Functions** | `kebab-case` | `dispatch-alarm-push`, `cleanup-expired-voice-clips`, `delete-account` |
| **Platform Channels** | Reverse-DNS domain string | `com.shareddailies.alarmkit` |
| **Storage paths** | `{group_id}/{daily_id}/{uuid}.m4a` or `personal/{user_id}/{daily_id}/{uuid}.m4a` | `9a1b.../4c2d.../8f0e....m4a` |

---

## 5. Secrets, Configuration & Environment Policy

- **Zero Secrets in Repo:** Never commit `.env`, `google-services.json` service keys, `AuthKey_*.p8`, `.pem`, `.key`, `*.jks`, or Supabase `service_role` keys. Ensure `.gitignore` covers all credential files.
- **Client-Safe Env Injection:** Pass public Supabase URL, Supabase anon key, and Google OAuth client IDs via `--dart-define-from-file=.env.local` (gitignored), never hardcoded in Dart source.
- **Edge Function Secrets:** Store `FCM_SERVICE_ACCOUNT_JSON` (or Firebase credentials) and Supabase service keys strictly in Supabase Edge Function Secrets (`supabase secrets set`).
- **Logs & Diagnostics:** Never log JWTs, `fcm_token`, signed audio URLs, email addresses, or raw database errors to console or crash telemetry.

---

## 6. Git Workflow, Commits & Code Review Gates

- **Branch Naming:**
  - `feat/<scope>-<short-slug>` (e.g., `feat/week1-drift-outbox`)
  - `fix/<scope>-<short-slug>` (e.g., `fix/android-exact-alarm-boot`)
  - `docs/<short-slug>` / `chore/<short-slug>`
- **Conventional Commits:** `feat:`, `fix:`, `refactor:`, `test:`, `docs:`, `chore:` with imperative subject (`<= 72` chars).
- **Atomic PRs / Slices:** Keep each branch/PR scoped to a single task or milestone slice. Never bundle schema migrations, native bridge changes, and unrelated UI polish into one unreviewable diff.
- **Merge Gates (All Must Pass Before Merging to `main`):**
  1. `flutter analyze` exits with 0 issues.
  2. `flutter test` passes with zero skipped/relaxed assertions.
  3. Any schema/RLS/Edge Function change passes Supabase `get_advisors` + Strix API/security verification.
  4. Any UI change passes `flutter_a11y_agent` accessibility checks.
  5. Canonical docs ([DATABASE_SCHEMA.md](file:///d:/Program/Gravity/personal-projects/Random-Idea/docs/DATABASE_SCHEMA.md), [APP_FLOW.md](file:///d:/Program/Gravity/personal-projects/Random-Idea/docs/APP_FLOW.md), [TECHNICAL_REQUIREMENTS.md](file:///d:/Program/Gravity/personal-projects/Random-Idea/docs/TECHNICAL_REQUIREMENTS.md), [GLOSSARY.md](file:///d:/Program/Gravity/personal-projects/Random-Idea/GLOSSARY.md)) match the code (`egm-drift-report` clean).
- **Weekly Milestone Release & GitHub Push (Option A):**
  - Canonical remote: `origin` -> `https://github.com/Mishikyun/Random-Idea.git` (`main`, public repository — verify `git status` and `.gitignore` for zero tracked secrets before every push).
  - Start each week on a dedicated branch from `main`: `git checkout main; git checkout -b week-N` (`week-1` through `week-4`).
  - Upon passing that week's full Review -> QA -> Fix gate: push the branch (`git push -u origin week-N`), merge cleanly into `main` (`git checkout main; git merge --no-ff week-N`), create an annotated tag (`git tag -a week-N -m "Complete Week N"`), and push `main` + tags (`git push origin main --follow-tags`), keeping the remote `week-N` branch intact for history before branching `week-(N+1)` from `main`.
