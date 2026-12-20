# Local-Scheduling Alarm Relay with OS-Specific iOS Fallback

Standard push notifications cannot reliably wake a sleeping user or loop custom audio over a locked screen. Instead, **Shared Dailies** uses silent high-priority data pushes solely as a wake-up relay so each recipient's **Active Alarm Device** downloads the voice clip, checks guardrails, and registers a native OS alarm locally (Android Exact Alarms with Full-Screen Intent; Apple `AlarmKit` on iOS 26+, falling back to Time-Sensitive local notifications with a 15-second `.caf` custom sound on iOS `< 26`).

## Considered Options

- **Direct push notification as the alarm:** Unreliable under OS throttling, cannot loop custom voice audio reliably, and fails offline once delivered late.
- **iOS 26+ `AlarmKit` only (no `< 26` fallback):** Leaves users on iOS `< 26` unable to receive shared voice alarms during v1 adoption.

## Consequences

- Because alarms live natively on the recipient's phone once synced, any schedule edit, voice-clip edit, or soft-delete by the creator must also trigger a push relay so recipients reschedule or cancel their armed native alarms.
- On iOS `< 26`, force-quitting the app throttles silent background pushes, so the app must run a deterministic foreground resync on launch/resume to catch any unscheduled **Dailies**.
