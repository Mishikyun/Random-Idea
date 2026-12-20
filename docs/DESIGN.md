# Shared Dailies App (v1) — Design System & UI Specification

Visual, typographic, component, motion, and accessibility specification for **Shared Dailies App (v1)**, adhering to [frontend-ui-ux.md](file:///C:/Users/lance/.agents/rules/frontend-ui-ux.md) and [GLOSSARY.md](file:///d:/Program/Gravity/personal-projects/Random-Idea/GLOSSARY.md), implementing the **Warm & Tactile** aesthetic across all core screens.

---

## 1. Visual Direction: Warm & Tactile

- **Tone:** Intimate, calm, and human—designed to feel like a shared nightstand notebook rather than a sterile productivity calendar.
- **Surfaces:** Warm paper alabaster in Light Mode; cozy warm espresso-charcoal in Dark Mode (reduces nighttime glare when setting or dismissing alarms in bed).
- **Accent Philosophy:** Soft terracotta primary actions paired with three unmistakable semantic energy states for **Battery Status** (`Full Send`, `Normal`, `Survival Mode`).

---

## 2. Semantic Color Tokens (`AppColors` ThemeExtension)

| Token Name | Light Mode | Dark Mode | Usage |
| :--- | :--- | :--- | :--- |
| `bgCanvas` | `#FAF7F2` | `#161412` | Primary scaffold background |
| `bgSurface` | `#FFFFFF` | `#211E1B` | Daily cards, modal sheets |
| `bgSurfaceElevated` | `#F3EDE3` | `#2B2723` | Group filter pills, day strip, input wells |
| `textPrimary` | `#1F1B18` | `#F5EFE8` | Titles, times, alarm overlay headline (`>= 12:1` contrast) |
| `textSecondary` | `#635B53` | `#B8AEA3` | Creator attribution, metadata (`>= 4.5:1` contrast) |
| `borderHairline` | `#E6DED2` | `#36302B` | 1px card/divider strokes |
| `borderControl` | `#8C8177` | `#7A7269` | Interactive input/button boundaries (`>= 3.0:1` non-text contrast) |
| `accentPrimary` | `#B84B24` | `#E87D55` | Primary CTA, FAB, active voice waveform (`>= 4.5:1` with `accentPrimaryOn`) |
| `accentPrimaryOn` | `#FFFFFF` | `#161412` | Text/icons on primary accent |
| `statusSynced` | `#287051` | `#52B788` | *"Synced to their phone ✓"* badge |
| `statusWarning` | `#9E5914` | `#E09F3E` | *"Waiting for connection..."* / *"Pending approval"* |
| `statusDanger` | `#C23B3B` | `#E56B6F` | Declined, Missed Alarm, Delete Account, recording limit |
| `batteryFullSend` | `#287051` | `#52B788` | **Full Send** pill accent & soft tint (`12%` alpha) |
| `batteryNormal` | `#9A5D12` | `#E09F3E` | **Normal** pill accent & soft tint (`12%` alpha) |
| `batterySurvival` | `#6D5B8E` | `#A594C9` | **Survival Mode** pill, fallback note callout tint |
| `alarmScrim` | `#161412` | `#12100E` | Full-Screen Alarm Overlay backdrop (nightstand-safe dark) |

---

## 3. Typography Scale (`AppTypography`)

- **Font Families:**
  - Display / Headings: **`Plus Jakarta Sans`** (`-0.02em` letter spacing on display sizes).
  - Body / UI / Notes: **`Inter`** (high legibility at small sizes and lock-screen distances).
- **Floor:** Base body copy is `>= 16sp` with `1.5` line height (`24sp`).

| Token | Font | Size / Line Height | Weight | Tracking | Usage |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `alarmHeadline` | Plus Jakarta Sans | `32sp / 38sp` | `700` | `-0.02em` | Full-Screen Alarm Overlay Daily title |
| `screenTitle` | Plus Jakarta Sans | `24sp / 30sp` | `700` | `-0.02em` | Timeline header, Settings titles |
| `cardTitle` | Plus Jakarta Sans | `18sp / 24sp` | `600` | `-0.01em` | Timeline Daily card title |
| `bodyLarge` | Inter | `18sp / 27sp` | `400` | `0em` | Alarm Overlay attached little note |
| `bodyBase` | Inter | `16sp / 24sp` | `400` | `0em` | Daily notes, checklist items, modal inputs, Quick Replies |
| `timeTabular` | Inter | `15sp / 20sp` | `600` | `0em` (`tnum`) | Daily timestamps (tabular figures for alignment) |
| `labelBadge` | Inter | `13sp / 18sp` | `600` | `+0.01em` | Battery pills, Group pills, sync badges, Quiet Hours chips |

---

## 4. Spacing, Radii & Elevation

- **Base Grid:** `4px` (`space1 = 4`, `space2 = 8`, `space3 = 12`, `space4 = 16`, `space5 = 20`, `space6 = 24`, `space8 = 32`).
- **Corner Radii:**
  - Daily Cards / Fallback Callouts: `16px` (`radiusLg`)
  - Modal Sheets (top corners): `24px` (`radiusXl`)
  - Action Buttons / Inputs: `12px` (`radiusMd`)
  - Battery Pills / Group Pills / Status Badges: `999px` (`radiusFull`)
- **Elevation:** Flat hairline border (`1px solid borderHairline`) in Dark Mode; hairline + subtle warm shadow (`0 2px 10px rgba(31, 27, 24, 0.05)`) in Light Mode.

---

## 5. Core Screen & Component Specifications

### 1. Unified Timeline (`/timeline`)
- **Top App Bar:**
  - **Group Filter Chips:** Horizontal chip bar starting with **`All`** (default unified view), followed by each **Group** pill (`minHeight: 44px` hit target).
  - **Live Battery Status Pills:** Horizontal row of Member avatars (`28px`) + **Battery Status** label (`Full Send` / `Normal` / `Survival Mode`). Tap your own pill to switch modes—no separate duplicate Survival Mode toggle ([ADR 0004](file:///d:/Program/Gravity/personal-projects/Random-Idea/docs/adr/0004-survival-mode-visual-only-quiet-hours-silences.md)).
- **Horizontal Day Strip:** Compact scrollable strip showing **Yesterday**, **Today**, **Next 7 days**, and a calendar-jump button (`>= 44x44px`).
- **Daily Card:**
  - Left time rail (`timeTabular`, rendered in viewer's local timezone) + vertical hairline connector.
  - Card header: Subtle **`Personal`** (lock vector icon) or **`<Group>`** pill + creator attribution (*"Former Member"* if deleted).
  - Card body: Title, alarm type vector icon (Silent / Ping / Voice — never emoji-as-icons), note preview, checklist progress (`2/4 done`), inline **Play Voice Clip** control (or muted *"Voice clip expired"* label after 7 days), and latest **Quick Reply** preview.
  - Survival Mode active state: Non-essential cards (`is_essential = false`) switch to `bgSurfaceElevated` with a `"Non-essential in Survival Mode"` badge (preserving `>= 4.5:1` WCAG contrast on all text and interactive controls); cards with `fallback_note_text` display a soft `batterySurvival` tinted inset banner.
  - Footer: Single-recipient status or expandable multi-recipient aggregate badge (*"2/3 synced ✓"*) + overflow menu with **"Duplicate for tomorrow"**.
- **Floating Action Button (`+`):** `56x56px` circular `accentPrimary` FAB at bottom-right; tap opens Create Daily modal, long-press enters hold-to-record **Voice Alarm** directly.

### 2. Create / Edit Daily Modal (`/dailies/new`, `/dailies/:id/edit`)
- **Bottom Sheet Layout:** Drag handle, **Personal vs. Group** scope selector, Title input, Date/Time picker, "Shared with" Member chips including **"Also wake me up"** self-recipient toggle (`>= 44px` targets), and 3-way segmented Alert selector (`Silent` | `Ping` | `Voice Alarm`).
- **Hold-to-Record Voice Module:** `64x64px` circular mic trigger with `5s` min / `15s` max progress ring, live amplitude bars, slide-left-to-cancel hint, and inline preview player.
- **Co-Member Edit State:** When opened by a non-creator on a **Shared Daily**, schedule/alert/voice controls render as clearly labeled read-only metadata while `note_text`, `fallback_note_text`, and checklist items remain editable.

### 3. Full-Screen Alarm Overlay (`/alarm/:dailyId`)
- **Nightstand-Safe Always-Dark Canvas:** Uses `alarmScrim` regardless of system theme.
- **Hierarchy:** Sender avatar (`56px`) + *"Voice alarm from [Name]"* -> `alarmHeadline` title -> subtle pulsing 4-bar waveform -> scrollable `bodyLarge` card with attached note (or fallback note).
- **Bottom Action Cluster (Thumb-Zone):**
  - Full-width primary **`Dismiss`** button (`minHeight: 56px`, `accentPrimary`).
  - Side-by-side secondary row (`minHeight: 52px`, `12px` gap): **`Snooze (10m)`** (shows count e.g. `1/3`, disabled with *"Max snoozes reached"* at `3/3`) and **`Quick Reply`** (preset chips + `<= 140`-char input).
- **60s Ring Timeout:** Transitions cleanly into a persistent **Missed Alarm** notification with one-tap **Listen** action.

### 4. Guardrails, Active Device & Account Settings (`/settings/guardrails`)
- Grouped `bgSurface` cards:
  - **Active Alarm Device:** Shows current designated device name + badge (*"This phone receives alarms"* or *"Another device is active"* + **"Make this my alarm device"** CTA).
  - **Quiet Hours:** Enable toggle + Start/End pickers + detected IANA timezone + helper note (*"Silences incoming alerts from others; your own alarms still ring"*).
  - **Alarm Permissions:** Per-sender toggle inside each Group (*"Allow direct alarms"* vs. *"Ask me to accept first"*).
  - **Group & Danger Zone:** Invite code (`XXXX-XXXX`), `X / 10` Member list, **Leave Group**, and in-app **Delete Account** (`statusDanger` with explicit confirmation dialog).

---

## 6. Motion & Micro-Interaction Rules

Aligned with `emil-design-eng` and [frontend-ui-ux.md](file:///C:/Users/lance/.agents/rules/frontend-ui-ux.md):
- **Press Feedback:** Interactive buttons, Daily cards, and Battery Status pills scale to `0.97` immediately on pointer down (`80ms`).
- **Curves & Durations:** Strong ease-out (`Cubic(0.23, 1.0, 0.32, 1.0)`) for transitions under `300ms` (`140ms`–`240ms`). **Never** use `ease-in` for UI transitions.
- **Scale Origin:** Enter overlays/cards from `scale(0.95)` + `opacity: 0` (never from `scale(0)`).
- **GPU-Only Properties:** Animate `Transform` (`scale`, `translate`) and `Opacity` (`FadeTransition`, `ScaleTransition`, `AnimatedOpacity`).
- **Reduced Motion:** Honor `MediaQuery.disableAnimationsOf(context)` by replacing scale/slide motion with instant transitions or `100ms` cross-fades and disabling alarm waveform pulsing.

---

## 7. Accessibility Floor (WCAG 2.2 AA)

- **Contrast:** Every text/icon pair on `bgCanvas`, `bgSurface`, `bgSurfaceElevated`, and `alarmScrim` meets `>= 4.5:1` (`>= 3:1` for `18sp+` bold headings).
- **Touch Targets:** Minimum `44x44` logical px on all interactive controls with `>= 8px` spacing between adjacent targets.
- **Screen Readers (VoiceOver / TalkBack):** Explicit `Semantics` labels for Battery Status pills, Group filter chips, multi-recipient sync summaries, Snooze limit states, and checklist toggles.
- **Gate:** Every screen must pass `flutter_a11y_agent` inspection before milestone sign-off.
