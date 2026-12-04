# M5-002 — Checkpoint Death Recovery and Scene Routing

**Status:** Source implementation committed; Godot 4.7.2 verification pending Antigravity.  
**Branch:** `development/godot-4.7.2-foundation`  
**Base:** `fa83a992446df0946a68860e1e131cc5ecf73bfa`  
**Latest source correction:** `dd899c1398f47e90e4984a0a51d27ca2b3bb7c1b`  
**Scope:** Connect the existing M5 mission/save/checkpoint foundation to the live player scene lifecycle without changing the approved recovery rules.

## Approved behaviour

- One automatic campaign save slot; no manual save/load UI.
- On death, route to the last activated checkpoint scene and authored spawn marker.
- Restore full player health and clear transient dodge state.
- Preserve active mission and in-progress objective counts in the live campaign runtime; do not reset objectives on death.
- On application restart, restore the latest saved objective state and campaign ledgers before resuming at the saved checkpoint.
- Do not overwrite an existing malformed save with a new campaign automatically.

## Implementation

- Added persistent `CampaignRuntime` autoload to own SaveManager, MissionManager and CheckpointManager across scene changes.
- Added authored `CheckpointSpawnMarker` nodes, registered against stable checkpoint/spawn IDs.
- Initial M2 arena checkpoint is `m2_arena_start` / `start`.
- CampaignRuntime binds the active Player's progression, occupation, mastery and health components; loads once; and keeps manager state alive across scene transitions.
- Player death routes to the saved checkpoint scene when needed, then applies the registered spawn transform, clears velocity/dodge state and calls HealthComponent.reset_health().
- Invalid existing save data blocks automatic new-campaign overwrite.
- Added `tests/m5_002_checkpoint_recovery_tests.gd` and `scenes/arenas/m5_recovery_fixture.tscn` to exercise same-scene recovery, cross-scene return, full-health restoration, spawn placement and objective retention.
- Typed the autoload controller as `CampaignRuntimeController` for safe test access and clear stale spawn-marker references whenever a scene's checkpoint registry is refreshed.

## Verification required

Run on exact pushed HEAD with Godot `4.7.2.stable.official.ed1daf0bf`:

1. Headless import and static checks for every changed/new GDScript.
2. `tests/m5_002_checkpoint_recovery_tests.gd`.
3. `tests/m5_001_missions_save_tests.gd` and all M1–M4 regression suites.
4. Editor startup and windowed M2 arena smoke.
5. Runtime probe for same-scene death recovery and cross-scene checkpoint routing using `scenes/arenas/m5_recovery_fixture.tscn`.
6. Confirm the test save, backup and temp files are removed.
7. Report exact commands, exit codes, assertion totals, warnings/errors, working-tree status and exact HEAD.

No Android device or release verification is claimed by this source handoff.
