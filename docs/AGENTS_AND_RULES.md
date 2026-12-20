# Shared Dailies App (v1) — Global Rules, Agents & Engineering Playbook

Canonical engineering governance for building the **Shared Dailies App (v1)** defined in [shared-dailies-app-v1-blueprint.md](file:///d:/Program/Gravity/personal-projects/Random-Idea/shared-dailies-app-v1-blueprint.md), [GLOSSARY.md](file:///d:/Program/Gravity/personal-projects/Random-Idea/GLOSSARY.md), and [docs/adr/](file:///d:/Program/Gravity/personal-projects/Random-Idea/docs/adr/0001-local-scheduling-alarm-relay.md). Every agent, subagent, and contributor must follow these rules, guardrails, and verification gates before planning or writing code.

---

## 1. Purpose & v1 Scope Boundary

**Shared Dailies** combines a shared daily timeline, contextual notes/checklists, personal voice-note alarms, shared energy status, and safety guardrails into one low-friction app (Flutter + Drift SQLite + Supabase + FCM).

### In Scope (v1 MVP)
- **Shared Daily Timeline:** Vertical chronological feed of personal and shared events.
- **Little Notes & Checklists:** Notes, mini checklists, and optional Survival Mode fallback notes attached to events.
- **Voice-Note-as-Alarm (Local-Scheduling Relay):** 5–15s recorded `.m4a`/`.opus` clips synced via silent high-priority FCM/APNs data pushes, cached locally, and registered as native OS alarms (`alarm`/`warm_alarm` on Android; `AlarmKit` on iOS 26+) with full-screen lock-screen UI (`Snooze (10m)`, `Dismiss`, `Quick Reply`) and delivery confirmation (`pending` -> `synced`).
- **Shared Battery Status & Survival Mode:** Live `full_send` / `normal` / `survival` status pills; Survival Mode dims non-essential Dailies (`is_essential = false`) and swaps in `fallback_note_text`.
- **Safety Guardrails:** Personal Quiet Hours (downgrading incoming shared alarms to silent notification + lock-screen note) and per-sender-to-recipient alarm permissions (`allow_direct_alarms` vs. acceptance prompt).

### Out of Scope / Deferred to v2 (Strict YAGNI Boundary)
- **Repeating / Recurring Dailies** (`RRULE`, daily/weekday schedules per [ADR 0002](file:///d:/Program/Gravity/personal-projects/Random-Idea/docs/adr/0002-one-off-dailies-without-recurrence-in-v1.md)).
- **Multi-Device Alarm Fan-Out** (`user_devices` per [ADR 0003](file:///d:/Program/Gravity/personal-projects/Random-Idea/docs/adr/0003-single-active-alarm-device-in-v1.md)).
- **Domino Shifting** (auto-rippling schedule delays across linked blocks).
- **Two-Way Google/Apple Calendar Sync** (`RRULE` and external OAuth sync).

> Do not design, scaffold, or abstract for v2 features during v1 implementation.

---

## 2. Global Rules Matrix (`~/.agents/rules/`)

All machine-wide rules under [~/.agents/rules/](file:///C:/Users/lance/.agents/rules/) apply to this project as classified below:

| Rule File | Status | Project Application to Shared Dailies v1 |
| :--- | :--- | :--- |
| [security.md](file:///C:/Users/lance/.agents/rules/security.md) ([SECURITY.md](file:///C:/Users/lance/.agents/SECURITY.md)) | **Mandatory** | Enable Supabase RLS on all tables; verify `auth.uid()` and group membership inside Edge Functions & `SECURITY DEFINER` RPCs; keep voice-clip Storage bucket private with `<= 15m` signed URLs and magic-byte/size validation; store auth tokens in Android Keystore / iOS Keychain; enforce TLS (`cleartextTrafficPermitted="false"`), `android:exported="false"` on non-public components, validated native platform channels, rate-limited `invite_code` joins, SkillSpector pre-install scans, Cloudflare `security-audit`, and Strix dynamic pentesting. |
| [planning.md](file:///C:/Users/lance/.agents/rules/planning.md) | **Mandatory** | Follow the Two-Phase Plan-Before-Code rule for any task touching `> 2` files or altering schemas, API contracts, Edge Functions, or RLS policies. Structure plans with Goal/Acceptance Criteria, Affected Files, Sequence, and Verification Commands. Run `egm-drift-report` to keep specs synced and enforce `verification-before-completion`. |
| [ponytail.md](file:///C:/Users/lance/.agents/rules/ponytail.md) | **Mandatory** | Apply the 7-rung Necessity Ladder and `karpathy-guidelines`: surface assumptions before coding, write surgical diffs, avoid unrequested abstractions or v2 speculation, reuse platform/Drift/Supabase primitives, and keep diffs minimal. |
| [database-sync.md](file:///C:/Users/lance/.agents/rules/database-sync.md) | **Mandatory** | Treat local **Drift (SQLite)** as the immediate authoritative write store so UI never blocks on network. Write remote mutations to an atomic `sync_queue` outbox table in the same local DB transaction using client-generated UUIDv4 `idempotency_key` values and server-side `UNIQUE` constraints. Dispatch sequentially per entity with exponential backoff + jitter. Isolate native alarm/audio bridges off the UI thread. |
| [frontend-ui-ux.md](file:///C:/Users/lance/.agents/rules/frontend-ui-ux.md) | **Mandatory** | Adapted for Flutter mobile: use `impeccable` as the primary UI refinement driver alongside `ui-ux-pro-max` and `emil-design-eng` motion discipline (`< 300ms` ease-out, never `ease-in`, immediate press scale feedback, never animate from `scale(0)`, GPU-composited transforms/opacity, `prefers-reduced-motion` / `MediaQuery.disableAnimations`). Enforce token-driven theming and WCAG 2.2 AA (`>= 4.5:1` contrast, `>= 44x44` logical px touch targets with `>= 8` px spacing). |
| [testing.md](file:///C:/Users/lance/.agents/rules/testing.md) | **Mandatory** | Follow Red-Green-Refactor TDD (`tdd`, `tdd-workflows-tdd-cycle`) for sync logic, Quiet Hours math, Survival Mode filtering, and Edge Functions. Cover happy paths, edge/boundary cases, error conditions, and async concurrency. Run Strix security checks on auth/RLS/Edge Functions and `verification-loop` before completion. |
| [debugging.md](file:///C:/Users/lance/.agents/rules/debugging.md) | **Mandatory** | Use the 4-Step Triage Loop (Isolate -> Root Cause -> Minimal Fix -> Verify) and condition-based waiting (ban `sleep()` flakiness). Never swallow errors in empty `try/catch` blocks. Critical for background FCM handlers, Android OEM battery/Exact Alarm quirks, and iOS `AlarmKit`. |
| [optimization.md](file:///C:/Users/lance/.agents/rules/optimization.md) | **Mandatory** | Profile before optimizing. Query `graphify` first if `graphify-out/` exists; consult `context7` for live Flutter/Drift/Supabase/AlarmKit APIs; index high-traffic Postgres columns (`dailies(group_id, scheduled_at)`, `daily_recipients(user_id, sync_status)`, `group_members(user_id)`). |
| [ecc.md](file:///C:/Users/lance/.agents/rules/ecc.md) | **Active** | Use `search-first`, `parallel-execution-optimizer`, `verification-loop`, `strategic-compact`, and `token-budget-advisor` selectively without loading unrelated workflows. |
| [hermes-agent.md](file:///C:/Users/lance/.agents/rules/hermes-agent.md) | **Active** | Persist verified architectural decisions, Android/iOS alarm platform quirks, and reusable build/test workflows in curated memory/skills. Never store secrets, tokens, or PII. |
| [ruflo.md](file:///C:/Users/lance/.agents/rules/ruflo.md) | **Escalation-Only** | Reserve Ruflo (`Coordinator -> Specialized Workers -> Reviewer`) strictly for complex multi-layer DAGs spanning Flutter + Native + Supabase + formal review gates. Never invoke for 1–2 turn edits. |
| [omniroute.md](file:///C:/Users/lance/.agents/rules/omniroute.md) | **Conditional** | Applies only if agent swarms or future features invoke external LLM endpoints (the v1 Shared Dailies app itself has no runtime LLM features). |
| [roblox.md](file:///C:/Users/lance/.agents/rules/roblox.md) & [video.md](file:///C:/Users/lance/.agents/rules/video.md) | **Not Applicable** | Excluded for the v1 mobile/backend build (re-enable `video.md` only if creating Remotion demo/launch videos later). |

---

## 3. Shared Dailies v1 Non-Negotiable Architecture & Security Guardrails

### Database, Schema & Row-Level Security (Supabase / Postgres)
- **RLS Everywhere:** Enable `ALTER TABLE ... ENABLE ROW LEVEL SECURITY;` on `users`, `groups`, `group_members`, `member_alarm_permissions`, `dailies`, `daily_checklist_items`, `daily_recipients`, and `daily_quick_replies` (plus `invite_join_attempts` locked to RPC-only).
- **Strict Membership & Identity Scoping:**
  - Personal Dailies (`group_id IS NULL`) are strictly private to `created_by = auth.uid()`; Shared Dailies are visible only where `auth.uid()` is a verified member in `group_members`.
  - Creator-only fields (`scheduled_at`, `alarm_type`, `voice_clip_path`, `is_essential`, `deleted_at`) are locked server-side via trigger while co-members may collaborate on notes and checklists; recipients may only update their own `daily_recipients` row (`user_id = auth.uid()`).
  - Any Edge Function or `SECURITY DEFINER` RPC (e.g., `join_group_by_invite_code`, `leave_group`, `dispatch-alarm-push`, `delete-account`) must independently verify `auth.uid()` and membership rather than trusting client-supplied IDs.
- **Resolved Domain Decisions ([GLOSSARY.md](file:///d:/Program/Gravity/personal-projects/Random-Idea/GLOSSARY.md) & [DATABASE_SCHEMA.md](file:///d:/Program/Gravity/personal-projects/Random-Idea/docs/DATABASE_SCHEMA.md)):**
  - All Phase 0 gaps (checklists, quick replies, IANA timezone, single `active_device_id`, per-sender `member_alarm_permissions`, 10-member cap & succession, 7-day audio retention, 60s ring timeout -> `missed`, max 3 snoozes, and `delete-account`) are locked in [DATABASE_SCHEMA.md](file:///d:/Program/Gravity/personal-projects/Random-Idea/docs/DATABASE_SCHEMA.md) and `docs/adr/0001`–`0006`.

### Voice-Clip Storage & Local Audio Cache
- **Private Bucket Only:** Store `.m4a` / `.opus` voice clips in a private Supabase Storage bucket (`public = false`) partitioned by group (`{group_id}/{daily_id}/{uuid}.m4a`) or personal (`personal/{user_id}/{daily_id}/{uuid}.m4a`) with Storage RLS policies.
- **Upload Validation & Keying:** Validate audio magic bytes/MIME type, enforce strict duration (5–15s) and file-size caps (`<= 1.5 MB`) prior to buffering, and store files under random UUID keys (strip client filenames to prevent traversal).
- **Short-Lived Signed URLs & 7-Day Retention:** Serve clips only via short-lived signed URLs (`TTL <= 15 minutes`). Purge cloud objects and local cached audio files **7 days** after `scheduled_at` (or immediately on Group leave/removal or Account Deletion).

### Local-Scheduling Relay & Offline-First Sync
- **Never Use Push Notifications as the Alarm:** Silent high-priority FCM/APNs data pushes only wake the background handler to fetch/cache the voice clip, check Quiet Hours & `allow_direct_alarms`, and register a native OS alarm.
- **Atomic Local Outbox (`sync_queue`):** Every local write (event creation, checklist toggle, battery status update, `sync_status = 'synced'`/`'dismissed'`/`'declined'`) must commit to Drift SQLite and `sync_queue` in one atomic transaction with a client-generated UUIDv4 `idempotency_key`.
- **Foreground Resync Fallback:** Because iOS throttles silent background pushes (especially if force-quit) and Android OEMs aggressively kill background work, run a deterministic resync whenever the app opens or regains connectivity.

### Mobile Native & Bridge Hardening
- **Credential Storage:** Store Supabase session/refresh tokens in iOS Keychain / Android Keystore (e.g., `flutter_secure_storage`), never plaintext `SharedPreferences` or unencrypted SQLite.
- **Network Security:** Disable cleartext HTTP in production (`cleartextTrafficPermitted="false"` in Android `network_security_config.xml`) and enforce TLS 1.2+/1.3 (plus certificate pinning for production API endpoints).
- **Android Components & Permissions:** Set `android:exported="false"` on all internal Activities, Services, and BroadcastReceivers (including alarm/boot receivers unless explicitly required by the OS); validate incoming `Intent` extras and platform-channel payloads.
- **Platform Channel Isolation:** Never block the Flutter UI thread with synchronous native bridge calls; validate all arguments crossing Dart <-> Kotlin (`alarm`/`warm_alarm`) and Dart <-> Swift (`AlarmKit` for iOS 26+, plus defined fallback behavior for iOS `< 26`).

### Abuse, Privacy & Logging Guardrails
- **Rate Limiting:** Rate-limit `invite_code` lookup/join attempts and push-trigger Edge Functions to block brute-force enumeration and alarm spam.
- **Zero PII/Secrets in Logs or URLs:** Never pass JWTs, FCM tokens, or signed URLs in crash logs or analytics; mask production error messages returned to clients.

---

## 4. Required Agents & Subagents Roster

Use the built-in subagents below according to task scope:

| Agent / Subagent | Role in Shared Dailies v1 | When to Invoke |
| :--- | :--- | :--- |
| **`research`** | Read-only codebase, package, and platform investigation. | Evaluating `alarm` vs. `warm_alarm`, Android `USE_FULL_SCREEN_INTENT` / Exact Alarm / `BOOT_COMPLETED` rules, iOS 26 `AlarmKit` constraints, and Drift/Supabase Realtime patterns. |
| **`flutter_a11y_agent`** | Flutter accessibility & WCAG 2.2 AA auditor. | Mandatory audit on every screen (Today's Timeline, Create/Edit Event Modal, Full-Screen Alarm Overlay, Group & Guardrails Settings) before milestone sign-off. |
| **`self`** | Isolated implementation worker (`subagent-driven-development`). | Parallel independent feature slices (e.g., Supabase migrations/RLS in one slice, Drift schema/outbox in another) paired with `using-git-worktrees` when appropriate. |
| **`egm-design`** | Architecture, scalability & unmitigated risk critic. | Auditing the local-scheduling relay, battery/alarm reliability, and multi-device sync edge cases before coding. |
| **`egm-implementation-readiness`** | Pragmatic tech lead verifying executable plans. | Auditing implementation plans so no schema, permission, or error-handling decisions are left ambiguous. |
| **`egm-codebase-details`** | Technical auditor checking spec-to-code fidelity. | Checking SQL schemas, Drift models, and Edge Functions for drift against the blueprint. |
| **`egm-zoom-out`** | Minimalism & YAGNI guardian. | Stripping v2 creep (Domino Shifting, external calendar sync) and over-engineered abstractions. |
| **`egm-synthesizer`** | Aggregator for parallel EGM reviews. | Consolidating multi-reviewer spec/architecture feedback into one actionable action list. |

### Orchestration Escalation Ladder
1. **1–2 files / simple fix:** Single agent directly (no subagents, no swarm).
2. **2+ independent parallel slices (no shared state):** Native `invoke_subagent` (`research`, `self`, `flutter_a11y_agent`, EGM reviewers).
3. **Complex multi-layer DAG (Flutter + Native Android/iOS + Supabase + formal review gates):** Escalate to **Ruflo** (`Coordinator -> Specialized Workers -> Reviewer`) only when warranted.

---

## 5. Required Skills Mapped to the 4-Week Build Roadmap

### Always-On Baseline (Priority 0)
- `skill-inspector` (before adding any external skill/plugin/MCP), `security-audit`, `karpathy-guidelines`, `ponytail`, `ecc-guide`, `context7-mcp` / `context7-cli`.

### Phase 0 — Spec Refinement & Implementation Planning (Before Coding)
- `grill-me`, `domain-modeling`, `writing-plans`, `autoplan`, `plan-eng-review`, `plan-design-review`, `egm-drift-report`.

### Week 1 — Auth, Group Invite Flow, Drift SQLite & Supabase Sync
- **Database & Backend:** `postgresql`, `postgres-patterns`, `database-migrations-sql-migrations`.
- **Flutter Architecture & Local Store:** `flutter-expert`, `dart-flutter-patterns`, `flutter-apply-architecture-best-practices`, `flutter-setup-declarative-routing`, `flutter-implement-json-serialization`.

### Week 2 — Local Alarm Engine & Core Screens UI
- **Native Alarm Bridges:** `android-clean-architecture`, `mobile-native`, `ios-developer`, `write-swift`, `swift-concurrency-6-2`.
- **UI/UX, Motion & Accessibility:** `impeccable`, `ui-ux-pro-max`, `emil-design-eng`, `animation-performance`, `flutter-build-responsive-layout`.

### Week 3 — Voice Recording, Private Storage, Background Cache & FCM Relay
- **Push & Security:** `firebase-basics`, `mobile-security-coder`, `api-security-testing`.
- **Async & Background Triage:** `systematic-debugging`, `diagnosing-bugs`.

### Week 4 — Battery Status, Survival Mode, Quiet Hours, QA & Ship
- **Testing & Quality:** `tdd`, `flutter-add-widget-test`, `flutter-add-integration-test`, `dart-run-static-analysis`, `dart-collect-coverage`, `ios-qa`.
- **Security & Final Verification:** `penetration-testing-with-strix`, `verification-loop`, `ponytail-review`, `requesting-code-review`, `finishing-a-development-branch`.

---

## 6. Required MCP Servers & Tooling

| MCP Server | Key Tools | Purpose in Shared Dailies v1 |
| :--- | :--- | :--- |
| **`supabase`** | `apply_migration`, `execute_sql`, `list_tables`, `list_migrations`, `deploy_edge_function`, `get_advisors`, `query_logs`, `search_docs` | Manage Postgres schema migrations, verify RLS policies via `get_advisors`, deploy/debug the FCM push-relay Edge Function, and inspect logs. |
| **`context7_context7`** | `resolve-library-id`, `query-docs` | Pull current documentation for Flutter, Drift, `supabase_flutter`, `firebase_messaging`, Android `alarm`/`warm_alarm`, and iOS 26 `AlarmKit` before coding against APIs. |
| **`mobbin_mobbin`** *(Optional)* | `search_flows`, `search_screens` | Reference proven mobile patterns for timelines, modal pickers, and lock-screen/permission onboarding flows. |
| **`figma_figma`** *(Optional)* | `get_design_context`, `get_variable_defs` | Sync design tokens or component specs if UI designs are authored in Figma. |

---

## 7. Milestone Definition of Done (Pre-Flight Gate)

No week or feature milestone is complete until all of the following pass with observed command output:
1. **Static Analysis & Tests Green:** `dart analyze` / `flutter analyze`, unit tests, widget tests, and integration tests pass after the final edit with zero skipped/relaxed assertions.
2. **Security & RLS Verified:** Supabase `get_advisors` shows no exposed un-RLSed tables; Edge Functions enforce `auth.uid()` + group membership; Strix checks pass on auth, invite join, and push-relay endpoints; zero secrets/PII in logs or source.
3. **Accessibility Verified:** `flutter_a11y_agent` audit passes across all modified screens (contrast, touch targets, semantics, reduced motion).
4. **Zero Spec Drift & Clean Diff:** `egm-drift-report` reconciles code vs. blueprint/canonical spec, and `ponytail-review` / `unslop` confirms minimal diffs with no v2 bloat.
