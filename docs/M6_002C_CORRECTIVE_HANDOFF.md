# M6-002C — Crawler/Hound corrective source handoff

**Branch:** `development/godot-4.7.2-foundation`  
**Base HEAD:** `cdc5468c3e4014b15cd673ab63501f43cb0d6d66`  
**Status:** Corrective source committed; Godot verification pending Antigravity.

## Findings addressed

1. `CampaignRuntimeController` connected `SceneTree.node_added` to a missing callback, preventing the autoload from compiling. The callback now recognizes `EnemyController` nodes and connects their `defeat_event_committed` signal to the mission event handler. The current scene's existing `enemies` group is also scanned after mission configuration, so enemies already present at bind time are covered.
2. The Hound test manually called `_physics_process(0.4)`. That does not advance `CharacterBody3D.move_and_slide()` by 0.4 seconds because movement uses engine physics ticks. The test now awaits real `physics_frame` ticks, with a bounded 60-tick wait for recovery.

## Changed files

- `scripts/campaign/campaign_runtime.gd`
- `tests/m6_003_ashenbrook_enemy_tests.gd`
- `docs/M6_002C_CORRECTIVE_HANDOFF.md`

## Required verification

Run on the exact committed HEAD with Godot 4.7.2:

- Headless import and headless editor check.
- `--check-only` for `scripts/campaign/campaign_runtime.gd`, `scripts/enemies/enemy_controller.gd`, and `tests/m6_003_ashenbrook_enemy_tests.gd`.
- All 16 automated suites: M6-002C plus the 15 M1–M6-002B regression suites.
- Editor startup and Ashenbrook windowed smoke.
- Runtime probe confirming Crawler telegraph/melee/once/recovery; Hound pursuit, telegraph, committed lunge, lateral dodge/miss and recovery; exactly-once defeat signal; and CampaignRuntime forwarding into `MissionManager.record_objective_event_once`.
- Specifically test both enemies already in the current scene at bind time and enemies spawned after CampaignRuntime has bound the scene.
- Confirm no parser/type/import/runtime warnings or errors and clean test/probe save files.

## Acceptance boundary

Do not close M6-002C until Antigravity reports all checks and all 16 suites passing on the exact HEAD. Windows Desktop verification does not imply Android device, Android export or release verification; those remain separate and unverified.
