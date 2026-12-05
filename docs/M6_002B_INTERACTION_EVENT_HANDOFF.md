# M6-002B — Interaction and mission-event bridge handoff

**Branch:** `development/godot-4.7.2-foundation`  
**Base HEAD:** `1bdfaea0919698ab92df12c52d2e104cfcb58f2d`  
**Status:** First bounded source increment implemented; Godot verification pending.

## Delivered in this increment

- Added `MissionManager.record_objective_event_once(event_id, objective_type, target_id, amount)`.
- Stable event IDs are exported with mission state and restored with the active mission/objective ledger.
- Duplicate, empty and malformed event IDs are rejected/ignored deterministically.
- A failed autosave rolls back both objective progress and the event claim; the event is not consumed until the save transaction succeeds.
- Existing mission saves without the optional `consumed_event_ids` field remain readable as an empty ledger. The outer save schema remains version 1 because the mission-state addition is backward-compatible and optional.
- Added a focused test for first interaction, duplicate event suppression, distinct event IDs, save-state export/restore and malformed ledger rejection.

## Scope boundary

This increment is infrastructure only. It does not author Ashenbrook dialogue, NPC identities, the settlement mission speaker, Daren's side-story content, XP allocations, equipment identity/stats or inventory persistence. It does not yet add a player-facing interaction detector, dialogue panel or authored mission resources; those remain the next M6-002B implementation increment and must consume this stable event contract.

## Verification requested

Run with Godot 4.7.2:
- Headless import and editor startup.
- `--check-only --script scripts/missions/mission_manager.gd`.
- `--check-only --script tests/m6_002b_mission_event_tests.gd`.
- `--headless --script tests/m6_002b_mission_event_tests.gd`.
- M5-001, M5-002, M6-002A and all M1–M4 regression suites.
- Confirm legacy mission-state save without `consumed_event_ids` still loads.
- Report exact HEAD, command output, assertion totals, warnings/errors and working-tree status.

No Godot import, static, editor, runtime, Android-device or release verification is claimed by this source commit.
