# Shared Dailies App (v1) — Manual Setup & Physical-Device QA Checklist

All application code, SQL migrations, Edge Functions, native bridges, and automated unit/widget tests for **Shared Dailies v1** are complete and green. The items below require live cloud credentials, macOS/Xcode signing, or physical phones and were intentionally separated so autonomous execution never stalled.

---

## 1. Supabase Cloud Setup & Deployment

1. **Link & Apply SQL Migrations:**
   - Run `supabase link --project-ref <YOUR_PROJECT_REF>` and `supabase db push` (applies `202612200001_init_schema.sql` through `202612200004_alarm_push_webhooks.sql`).
   - Run Supabase Security Advisors (`get_advisors`) and verify zero un-RLSed tables in `public`.
2. **Set Edge Function Secrets (never commit to Git):**
   - `supabase secrets set FCM_PROJECT_ID=<id> FCM_ACCESS_TOKEN=<token> PUSH_WEBHOOK_SECRET=<random-32b> CRON_SECRET=<random-32b>`
3. **Deploy All 3 Edge Functions:**
   - `supabase functions deploy dispatch-alarm-push`
   - `supabase functions deploy cleanup-expired-voice-clips`
   - `supabase functions deploy delete-account`
4. **Configure Webhooks & Daily Cron:**
   - Database Webhooks -> `dispatch-alarm-push` (passing `x-webhook-secret`):
     1. `public.daily_recipients` (`INSERT`)
     2. `public.dailies` (`UPDATE` on `scheduled_at`, `alarm_type`, `voice_clip_path`, `deleted_at`)
     3. `public.daily_quick_replies` (`INSERT`, `mode = 'quick_reply'`)
   - Schedule `cleanup-expired-voice-clips` daily via Supabase Cron (`x-cron-secret`).

---

## 2. Firebase, OAuth & Local `.env.local` Injection

1. **Firebase (FCM v1 & APNs):**
   - Add Android app `com.shareddailies.shared_dailies` in Firebase Console and place `google-services.json` under `android/app/` (gitignored).
   - Add iOS app `com.shareddailies.sharedDailies`, upload Apple APNs `.p8` key in Firebase Console, and place `GoogleService-Info.plist` under `ios/Runner/` (gitignored).
2. **Supabase Auth Providers:**
   - Enable **Email OTP / Magic Link**, **Google Sign-In**, and **Apple Sign-In** in Supabase Dashboard -> Authentication -> Providers.
3. **Run Locally Without Committing Secrets:**
   - Create gitignored `.env.local` with `SUPABASE_URL`, `SUPABASE_ANON_KEY`, `GOOGLE_WEB_CLIENT_ID`, and `GOOGLE_IOS_CLIENT_ID`, then run:
     `flutter run --dart-define-from-file=.env.local`

---

## 3. macOS / Xcode Build (iOS 26+ `AlarmKit` & `< 26` Fallback)

1. Open `ios/Runner.xcworkspace` in Xcode on macOS, configure Signing & Capabilities (**Push Notifications**, **Background Modes: Audio / Background fetch / Remote notifications**, and **Sign in with Apple**).
2. Verify `AlarmKitBridge.swift` and `AudioConverter.swift` are included in the `Runner` target's Compile Sources.
3. For Android release signing, create gitignored `android/key.properties` and configure production certificate pins in `android/app/src/main/res/xml/network_security_config.xml`.

---

## 4. Physical Two-Device E2E QA Matrix

Verify these flows on two physical phones (Android + iOS `>= 26` and/or iOS `< 26`):
- [ ] **Lock-Screen Voice Alarm:** Sender records 5–15s clip -> recipient receives silent high-priority push -> sender timeline updates to *"Synced to their phone ✓"* -> alarm rings over locked screen (1s chime + looped voice).
- [ ] **Update / Soft-Delete Relay:** Sender reschedules or deletes synced Daily -> recipient device cancels old alarm and re-arms (or removes).
- [ ] **60s Ring Timeout & 3-Snooze Limit:** Unanswered ring stops at `60s` and shows persistent *"Missed alarm"* with Listen; Snooze increments `1/3` -> `2/3` -> `3/3` and disables at `3/3`.
- [ ] **Overlapping Same-Minute Alarms:** Two alarms for the same minute play sequentially without overlapping audio.
- [ ] **Quiet Hours & Self-Alarm Exemption:** Incoming Essential alarm inside Quiet Hours downgrades silently; self-scheduled alarm inside Quiet Hours still rings; editing Quiet Hours updates future armed alarms immediately.
- [ ] **Android Reboot & OEM Battery:** Armed Android alarm survives device reboot (`BOOT_COMPLETED`) and Doze idle.
- [ ] **iOS `< 26` Force-Quit Resync:** Opening app after force-quit recovers pending alarms via `ForegroundResyncService`.
- [ ] **Leave Group & Delete Account:** Leaving Group wipes local alarms + clips for that Group; Delete Account purges personal data and anonymizes past shared items as *"Former Member"*.
