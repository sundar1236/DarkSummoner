# M5-002 — Checkpoint Death Recovery and Scene Routing

**Status:** Corrective source committed; Godot 4.7.2 verification required again. M5 remains OPEN.  
**Branch:** `development/godot-4.7.2-foundation`  
**Previous verification HEAD:** `ea5b2c22283149549d2d23183025b76cb4d5c55a`

## Approved behaviour

- One automatic campaign save slot; no manual save/load UI.
- Resume the active mission at the last activated checkpoint.
- Restore full health and clear transient dodge state.
- Preserve active mission/objective progress through death.
- Preserve progression XP/claim ledger, occupation selection and mastery ledger when a scene replaces the player.
- Do not overwrite invalid existing campaign saves automatically.

## Verification history

### First failure — scene_changed callback signature

On `60474cefd25d424bd6b3976069afa89b16fee6df`, Godot reported that `SceneTree.scene_changed` emits zero arguments while the callback expected one. This prevented player rebinding and checkpoint registration.

### Second failure — state transfer timing

On `ea5b2c22283149549d2d23183025b76cb4d5c55a`, the callback fix worked and the integration suite passed 23/26. The three failures were replacement-player XP, selected occupation and mastery points. Godot frees the outgoing scene's nodes before emitting `scene_changed`, so exporting state from old player nodes during `SaveManager.configure()` is too late.

## Current corrective implementation

- `CampaignRuntime` listens to the active player's `tree_exiting` signal. This runs while the outgoing player and its campaign components are still available.
- `SaveManager.capture_player_state_for_transition()` snapshots progression, occupation and mastery state before the scene is freed.
- When the replacement player binds on `scene_changed`, `SaveManager.configure()` restores the pending snapshot onto its new components while autosave callbacks are suppressed, then clears the pending transfer.
- Persistent mission and checkpoint managers remain owned by the autoload and retain active mission/objective and checkpoint state.
- The zero-argument `scene_changed` callback and null-safe test finalizer remain in place.

## Required verification on the exact pushed HEAD

1. Confirm branch and exact HEAD.
2. Godot 4.7.2 headless import.
3. Static checks for every changed/new GDScript.
4. Run `tests/m5_002_checkpoint_recovery_tests.gd`, `tests/m5_001_missions_save_tests.gd`, and all M1–M4 regression suites.
5. Editor startup and windowed M2 arena smoke.
6. Runtime checks:
   - Same-scene lethal damage restores checkpoint transform, full health and dodge state.
   - Cross-scene lethal damage routes to the saved checkpoint and restores full health.
   - XP/claim ledger, selected occupation and mastery points transfer to replacement player.
   - Active mission and objective count survive both recovery paths.
   - Snapshot is taken before outgoing player is freed; no invalid-instance access.
   - No duplicate/partial autosaves or stale references.
7. Confirm disposable save, backup and temp files are cleaned.
8. Report exact commands, exit codes, assertions, warnings/errors and working-tree state.

Do not close M5-002 unless its dedicated integration suite and regressions pass. Android device and release verification are not claimed.
