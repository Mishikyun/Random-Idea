# Single Active Alarm Device per Member in v1

Each **Member** designates one physical phone as their **Active Alarm Device** in v1 rather than fanning out **Voice Alarms** to every device they have signed in on. Multi-device fan-out would blast wake-up audio on unattended tablets or spare phones and make per-recipient delivery confirmation (*"Synced to their phone ✓"*) ambiguous.

## Considered Options

- **Multi-device fan-out (`user_devices` table):** Adds device-targeting UX, multi-device sync ACK aggregation, and cross-device snooze/dismiss synchronization in v1.

## Consequences

- Settings must clearly show whether the current phone is the **Active Alarm Device** and offer a one-tap *"Make this my alarm device"* switch.
