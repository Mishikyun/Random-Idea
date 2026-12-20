# Seven-Day Voice Clip Retention Across Cloud and Local Cache

Recorded **Voice Alarm** clips remain replayable from the timeline card and **Missed Alarm** notification for 7 days after the **Daily**'s scheduled time, after which scheduled cleanup purges the audio from both cloud storage and local device cache while preserving the **Daily**'s text, notes, checklists, and replies.

## Considered Options

- **24-hour local purge with indefinite cloud storage:** Blocks weekend/mid-week replay of missed voice notes while accumulating orphaned cloud audio indefinitely.

## Consequences

- Requires a scheduled server-side cleanup job alongside client foreground housekeeping, and UI handling for expired audio (*"Voice clip expired after 7 days"*).
