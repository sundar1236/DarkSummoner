# M5-002 — Checkpoint Death Recovery and Scene Routing

**Status:** Corrective source committed; Godot 4.7.2 verification required again.  
**Branch:** `development/godot-4.7.2-foundation`  
**Previous verification HEAD:** `60474cefd25d424bd6b3976069afa89b16fee6df`  
**Scope:** Correct scene-change binding and preserve player-owned campaign state when a scene creates a replacement player.

## Approved behaviour

- One automatic campaign save slot; no manual save/load UI.
- On death, route to the last activated checkpoint scene and authored spawn marker.
- Restore full player health and clear transient dodge state.
- Preserve active mission and in-progress objective counts in the live campaign runtime; do not reset objectives on death.
- Preserve progression XP/claim ledger, occupation selection and mastery-point/unlock ledger across player replacement during scene changes.
- On application restart, restore the latest committed autosave state before resuming at the saved checkpoint.
- Do not overwrite an existing malformed save with a new campaign automatically.

## Verification failure that triggered this correction

Antigravity verified previous HEAD `60474cefd25d424bd6b3976069afa89b16fee6df` and reported:

- `SceneTree.scene_changed` emits zero arguments, but `CampaignRuntime._on_scene_changed` expected one. The callback therefore never rebound the player after `change_scene_to_file()`.
- This prevented mission/checkpoint/player death wiring after scene transitions and caused the M5-002 integration test to hang after a null-marker dereference.
- Source verification otherwise passed headless import, six static checks, editor startup, M2 windowed smoke, M5-001 (42/42) and M1–M4 regressions (353/353); M5-002 did not pass.
- A read-only lethal-damage probe passed 11/11 after manually invoking the bind callback, but this is diagnostic evidence only and does not close M5-002.

## Corrective implementation

- `CampaignRuntime._on_scene_changed()` now takes no arguments and resolves `get_tree().current_scene` through the binding routine. The initial deferred bind also calls the zero-argument method.
- `SaveManager.configure()` snapshots the previous player's progression, occupation and mastery state before binding replacement player nodes, then restores those ledgers while autosave callbacks are suppressed.
- The M5-002 test uses null-safe checkpoint-marker lookup, performs cleanup from `_finish()` (including early exits), and checks XP, occupation selection and mastery-point preservation after cross-scene player replacement.
- Mission and checkpoint managers remain persistent autoload-owned objects; their active mission/objective and checkpoint state are not reinitialized during player rebinding.

## Required verification

Run on the exact new pushed HEAD with Godot `4.7.2.stable.official.ed1daf0bf`:

1. Headless import and static checks for every changed/new GDScript.
2. `tests/m5_002_checkpoint_recovery_tests.gd`.
3. `tests/m5_001_missions_save_tests.gd` and all M1–M4 regression suites.
4. Editor startup and windowed M2 arena smoke.
5. Runtime probe for same-scene lethal-damage recovery and cross-scene checkpoint routing.
6. Verify replacement player progression, occupation and mastery state survive scene change.
7. Verify active mission/objective progress survives both recovery paths.
8. Confirm test save, backup and temp files are removed.
9. Report exact commands, exit codes, assertion totals, warnings/errors, working-tree status and exact HEAD.

Do not mark M5-002 complete unless the dedicated integration test and required regressions pass. No Android device or release verification is claimed.


### Test lifetime-safety correction

- The replacement-player assertions snapshot expected XP, selected occupation ID and mastery points before the old scene is freed. Assertions compare against those scalar snapshots rather than dereferencing nodes from the destroyed scene.
