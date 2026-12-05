# M6-002A — Ashenbrook scene/checkpoint source review handoff

**Branch:** `development/godot-4.7.2-foundation`  
**Source review baseline:** `1784692ea17faf198320f824c88b72ebfa795c46`  
**Corrective source commit:** `b54a70b8c16263c73cdaa39d63360c6092605e2b`  
**Current verification target:** `b54a70b8c16263c73cdaa39d63360c6092605e2b`  
**Status:** Source correction committed; Godot verification pending.

## Source review finding

The first implementation added a scene-aware checkpoint selector:

`_initial_checkpoint_for_scene(current_scene_path)`

However, the fresh-campaign path in `_initialize_campaign()` still called `activate_checkpoint(INITIAL_CHECKPOINT_ID)` directly. That hard-coded the M2 checkpoint even when the new campaign was launched in Ashenbrook. Since the Ashenbrook scene registers only its own spawn marker, checkpoint activation would fail and the existing M6 scene test's Ashenbrook checkpoint assertions would not pass.

## Correction

Commit `b54a70b8c16263c73cdaa39d63360c6092605e2b` changes the fresh-campaign activation to use the already computed `initial_checkpoint_id`.

This preserves:
- M2 as the default startup scene and its existing `m2_arena_start` checkpoint.
- Ashenbrook's `ashenbrook_entry` checkpoint when a fresh campaign starts in `scenes/campaign/ashenbrook_slice.tscn`.
- Existing-save routing and checkpoint restoration behaviour.

No mission, NPC, enemy, reward, equipment, occupation-selection, art, or balance scope was added.

## Verification required on exact HEAD

Use Godot `4.7.2.stable.official.ed1daf0bf` and report the exact Windows environment, commands, exit codes, assertion totals, warnings/errors, and working-tree state.

1. Confirm branch and exact HEAD equal `b54a70b8c16263c73cdaa39d63360c6092605e2b`.
2. Headless editor import: `godot --headless --path . --editor --quit`.
3. Static checks:
   - `godot --headless --path . --check-only --script scripts/arenas/ashenbrook_slice.gd`
   - `godot --headless --path . --check-only --script scripts/campaign/campaign_runtime.gd`
   - `godot --headless --path . --check-only --script tests/m6_001_ashenbrook_scene_tests.gd`
4. Run `godot --headless --path . --script tests/m6_001_ashenbrook_scene_tests.gd`. The suite must confirm scene composition, stable marker identity, and a fresh Ashenbrook campaign selecting/saving `ashenbrook_entry`.
5. Run all M1–M5 regression suites:
   - M1 foundation
   - M2 combat
   - M3 occupation
   - M3-002 occupation ability
   - M4-001A progression
   - M4-001B baseline
   - M4 shared combat rules
   - M4 Soul Binder mastery
   - M4 Shadow Assassin mastery
   - M4 Shadow Mage mastery
   - M5-001 missions/save
   - M5-002 checkpoint recovery
6. Start the editor, inspect the Ashenbrook scene and M2 arena, then run both as windowed smoke scenes.
7. Confirm `user://m6_002a_ashenbrook_test.json`, `.bak`, and `.tmp` are removed. Do not commit generated `.gd.uid` sidecars or test saves unless explicitly required by the project.

## Verification boundary

ChatGPT's source review found and corrected the deterministic initial-checkpoint selection defect. This is not a Godot parser, import, editor, runtime, device, export, or release test. Do not mark M6-002A complete until Antigravity verifies this exact commit. Android device/export and release verification remain separate and are not requested by this handoff.
