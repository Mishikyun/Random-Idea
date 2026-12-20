# Shared Dailies App — v1 Blueprint

## 1. Product Vision & v1 Scope

A shared daily timeline, voice-alarm, and notes app designed for couples, families, or close groups. Instead of treating calendars, alarms, and notes as separate tools, it combines them into personal, low-friction daily nudges.

### In Scope for v1 (MVP)

* **Shared Daily Timeline:** A clean vertical timeline for personal and shared events (e.g., *"Our Date Night"*).
* **Little Notes & Checklists:** Rich text notes, mini checklists, and optional fallback notes attached directly to each event.
* **Voice-Note-as-Alarm:** Record a short voice clip (5–15 seconds) that plays as the actual alarm ringtone on your partner's or family member's phone.
* **Shared Battery Status:** Each member sets their daily energy mode (**Full Send**, **Normal**, **Survival Mode**), visible on the shared dashboard.
* **Safety Guardrails:** Personal Quiet Hours, per-member alarm permissions, and delivery sync indicators (*"Synced to their phone ✓"*).

### Deferred to v2

* **Domino Shifting:** Auto-rippling schedule delays across linked elastic/anchored blocks.
* **Two-Way Google/Apple Calendar Sync:** Keep v1 self-contained to avoid `RRULE` and OAuth complexity.

---

## 2. Core Screens & UX Flow

1. **Today's Timeline (Home)**

   * **Top Bar:** Group switcher + live **Battery Status** pills for each member (tap yours to switch between Full Send / Normal / Survival Mode).
   * **Vertical Timeline:** Chronological cards showing time, title, who created it, a note preview, and an icon indicating Silent / Ping / Voice Alarm.
   * **Survival Mode Filter:** Toggling Survival Mode dims non-essential blocks and swaps in fallback notes where available.
   * **Floating Action Button (+):** Quick-add event with a hold-to-record voice button.

2. **Create / Edit Event Modal**

   * **Title & Time:** Simple pickers + "Shared with" member selector.
   * **Alarm Type:** Silent | Standard Ping | Voice Alarm (record/preview clip).
   * **Little Notes:** Main note/checklist + optional *"Survival Mode fallback note"* (e.g., *"Too tired? Order takeout instead"*).

3. **Full-Screen Alarm Overlay**

   * Displays over the lock screen with the event title, sender's avatar, and attached little note in large text.
   * Plays a gentle 1-second chime followed by the cached voice clip on loop.
   * **Actions:** `Snooze (10m)` | `Dismiss` | `Quick Reply` (e.g., *"On my way!"*).

4. **Group & Guardrails Settings**

   * Invite family/partner via simple invite code or link.
   * **Quiet Hours:** Schedule window where incoming shared alarms automatically downgrade to a silent notification + lock-screen note.
   * **Permission per Member:** Toggle between *"Allow direct alarms"* and *"Ask me to accept first."*

---

## 3. Database Schema (PostgreSQL / Supabase)

```sql
-- 1. Users
CREATE TABLE users (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  display_name TEXT NOT NULL,
  avatar_url TEXT,
  battery_mode TEXT NOT NULL DEFAULT 'normal', -- 'full_send' | 'normal' | 'survival'
  quiet_hours_start TIME,
  quiet_hours_end TIME,
  fcm_token TEXT,
  updated_at TIMESTAMPTZ DEFAULT now()
);

-- 2. Groups (Family / Couple)
CREATE TABLE groups (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL,
  invite_code TEXT UNIQUE NOT NULL,
  created_at TIMESTAMPTZ DEFAULT now()
);

-- 3. Group Memberships & Guardrails
CREATE TABLE group_members (
  group_id UUID REFERENCES groups(id) ON DELETE CASCADE,
  user_id UUID REFERENCES users(id) ON DELETE CASCADE,
  allow_direct_alarms BOOLEAN DEFAULT true,
  joined_at TIMESTAMPTZ DEFAULT now(),
  PRIMARY KEY (group_id, user_id)
);

-- 4. Events / Dailies
CREATE TABLE events (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  group_id UUID REFERENCES groups(id) ON DELETE CASCADE,
  created_by UUID REFERENCES users(id),
  title TEXT NOT NULL,
  scheduled_at TIMESTAMPTZ NOT NULL,
  alarm_type TEXT NOT NULL DEFAULT 'ping', -- 'silent' | 'ping' | 'voice_alarm'
  voice_clip_url TEXT,                     -- Storage path to .m4a / .opus file
  note_text TEXT,
  fallback_note_text TEXT,                 -- Shown when user is in Survival Mode
  is_essential BOOLEAN DEFAULT false,      -- Kept visible in Survival Mode
  created_at TIMESTAMPTZ DEFAULT now()
);

-- 5. Per-Recipient Alarm Sync Status
CREATE TABLE event_recipients (
  event_id UUID REFERENCES events(id) ON DELETE CASCADE,
  user_id UUID REFERENCES users(id) ON DELETE CASCADE,
  sync_status TEXT NOT NULL DEFAULT 'pending', -- 'pending' | 'synced' | 'dismissed' | 'declined'
  synced_at TIMESTAMPTZ,
  PRIMARY KEY (event_id, user_id)
);
```

---

## 4. Tech Stack & Alarm-Sync Architecture

### Recommended Stack

* **Mobile App:** **Flutter** (single codebase for Android & iOS).
* **Local Storage (Offline-First):** **Drift (SQLite)** for events/notes + local app directory for cached voice clips.
* **Alarm Engine:**
  * **Android:** `alarm` or `warm_alarm` Flutter package (handles `USE_FULL_SCREEN_INTENT`, Exact Alarms, and `BOOT_COMPLETED` re-registration).
  * **iOS (iOS 26+):** **AlarmKit** via platform channels/plugin for system-level Lock Screen alarms.
* **Backend & Storage:** **Supabase** (Postgres, Realtime subscriptions, Storage bucket for voice clips, and Edge Functions for push triggers) + **Firebase Cloud Messaging (FCM)** for high-priority data pushes.

### How Shared Voice Alarms Sync Reliably

Never rely on a standard push notification to act as the alarm itself. Use a **local-scheduling relay**:

1. **Sender creates event:** App uploads the `.m4a` voice clip to Supabase Storage and inserts rows into `events` and `event_recipients` (`sync_status = 'pending'`).
2. **High-priority data push:** A Supabase Edge Function sends a silent, high-priority FCM/APNs data message to the recipient's device.
3. **Background fetch & cache:** The recipient's phone wakes a background handler, downloads the voice clip to local storage, and checks the user's **Quiet Hours** and **Guardrails**.
4. **Local OS alarm registration:** The app registers a native local alarm pointing to the cached audio file.
5. **Delivery confirmation:** The recipient's app updates `event_recipients.sync_status = 'synced'`, so the sender's UI flips from *"Waiting for connection..."* to *"Synced to their phone ✓"*.
6. **Fallback:** Whenever the recipient opens the app, it runs a quick resync to catch any missed events and deletes expired local audio clips.

---

## 5. Suggested Build Roadmap

* **Week 1:** Auth, Group invite flow, and local SQLite + Supabase sync for basic events and notes.
* **Week 2:** Local alarm engine setup (Android Exact Alarm & Full-Screen Intent permissions + custom alarm screen).
* **Week 3:** Voice recording, Supabase Storage upload, background caching, and FCM relay.
* **Week 4:** Battery Status modes, Survival Mode filtering/fallback notes, Quiet Hours, and end-to-end testing on physical devices.