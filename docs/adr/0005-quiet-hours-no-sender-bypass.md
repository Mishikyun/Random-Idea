# Quiet Hours Always Wins (No Sender Bypass)

Even when a sender marks a **Shared Daily** as Essential, **Quiet Hours** strictly downgrades every incoming shared alert from another **Member** to a silent notification and lock-screen note with zero sender-side bypass; self-scheduled alarms (on **Personal Dailies** or when a creator includes themselves on a **Shared Daily**) always ring as configured. Whenever a **Member** edits their **Quiet Hours** window, the app immediately re-evaluates locally scheduled future alarms—downgrading newly covered alarms and re-arming uncovered ones.

## Consequences

- Prevents future contributors from adding an "Essential bypass" flag that could erode recipient sleep trust.
- Requires locally cached audio and metadata for future **Shared Dailies** to remain accessible during the **Quiet Hours** window so re-arming works without another network round-trip.
