# One-Off Dailies Without Recurrence in v1

Despite the product name *Shared Dailies*, v1 models every **Daily** as a strictly one-off scheduled entry and defers repeating routines (`RRULE` / daily / weekday templates) to v2 alongside Domino Shifting and two-way calendar sync. Supporting recurrence in v1 would force separate template vs. occurrence tables, per-day checklist/dismissal overrides, and background re-arming loops across a 4-week build window.

## Consequences

- Users repeat frequent routines in v1 via a lightweight *"Duplicate for tomorrow"* action rather than managing recurrence rules.
