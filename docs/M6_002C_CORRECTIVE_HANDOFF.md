# M6-002C — Crawler/Hound corrective source handoff and verification closeout

**Branch:** `development/godot-4.7.2-foundation`  
**Corrective implementation HEAD:** `0826572697c68e606a69a533c506dfe3935f843f`  
**Status:** **CLOSED — Static-checked, Editor-verified and Runtime-verified on Windows Desktop.**

## Findings addressed

1. `CampaignRuntime` previously connected `SceneTree.node_added` to an undeclared callback, preventing the autoload from compiling. The corrective source adds the node-added handler, connects `EnemyController.defeat_event_committed` to the mission event handler, and scans the current scene's existing `enemies` group after mission configuration. This covers enemies already present at bind time and enemies added afterward.
2. The Hound test previously called `_physics_process(0.4)` manually. That does not advance `CharacterBody3D.move_and_slide()` by 0.4 seconds because movement uses engine physics ticks. The test now awaits real `physics_frame` ticks with a bounded wait.

## Changed files in the corrective source commit

- `scripts/campaign/campaign_runtime.gd`
- `tests/m6_003_ashenbrook_enemy_tests.gd`
- `docs/M6_002C_CORRECTIVE_HANDOFF.md`

Corrective source commit: [0826572697c68e606a69a533c506dfe3935f843f](https://github.com/sundar1236/DarkSummoner/commit/0826572697c68e606a69a533c506dfe3935f843f).

## Final verification — PASS (Windows Desktop, 2026-12-05)

### Repository and environment

- Verified branch: `development/godot-4.7.2-foundation`.
- Exact tested HEAD: `0826572697c68e606a69a533c506dfe3935f843f`.
- Godot: `4.7.2.stable.official.ed1daf0bf`.
- Host: Windows Desktop; NVIDIA GeForce RTX 3050 Laptop GPU; Vulkan 1.4.341 / Forward Mobile.
- Antigravity pulled the exact commit. No source modifications or commits were made during verification.

### Import, static, editor and smoke checks

- Headless import: PASS, exit 0.
- Headless editor check: PASS, exit 0.
- Static checks: `campaign_runtime.gd`, `enemy_controller.gd`, and `m6_003_ashenbrook_enemy_tests.gd` — **3/3 PASS**, all exit 0.
- Editor startup: PASS, exit 0.
- Windowed Ashenbrook smoke (`--quit-after 180`): PASS, exit 0.

### Automated suites

All 16 suites passed: **499 passed / 0 failed**, all exit 0, with zero autoload errors.

| Suite | Passed |
|---|---:|
| `m6_003_ashenbrook_enemy_tests.gd` | 22 |
| `m6_002b_interaction_tests.gd` | 11 |
| `m6_002b_mission_event_tests.gd` | 16 |
| `m6_001_ashenbrook_scene_tests.gd` | 29 |
| `m5_001_missions_save_tests.gd` | 42 |
| `m5_002_checkpoint_recovery_tests.gd` | 26 |
| `m1_foundation_tests.gd` | 51 |
| `m2_combat_tests.gd` | 17 |
| `m3_occupation_tests.gd` | 31 |
| `m3_002_occupation_ability_tests.gd` | 70 |
| `m4_001a_progression_tests.gd` | 38 |
| `m4_001b_baseline_tests.gd` | 32 |
| `m4_mastery_combat_rules_tests.gd` | 14 |
| `m4_soul_binder_mastery_tests.gd` | 36 |
| `m4_shadow_assassin_mastery_tests.gd` | 29 |
| `m4_shadow_mage_mastery_tests.gd` | 35 |
| **Total** | **499** |

### Real-physics runtime probe

The read-only probe passed **15/15**, exit 0:

- Existing M2 `EnemyB` retained default `MELEE` behaviour and the expected prototype chase, telegraph and damage values. Real physics ticks completed TELEGRAPH → ATTACK → RECOVERY and delivered one 10-damage hit; `LungePath` remained hidden.
- An enemy already present at `CampaignRuntime._bind_current_scene()` forwarded its defeat event into `MissionManager.record_objective_event_once()`, advancing `defeat_crawler` to 1/1 and recording `m2:bind_time_enemy:01`.
- A post-bind Hollow Crawler completed telegraph, melee attack and recovery, resolving once and damaging the player.
- A post-bind Gloom Hound pursued, displayed its directional lunge path, committed its lunge and entered recovery. A lateral sidestep of +3.0m X produced a clean miss, zero damage and one `attack_resolved` signal.
- Lethal damage applied more than once to the post-bind Hound forwarded `ashenbrook:hound:post_bind:01` exactly once, advanced `defeat_hound` to 1/1 and made the mission ready to complete.

### Warnings, cleanup and working tree

- Zero parser, type, import, autoload or runtime warnings/errors across the reported checks.
- Temporary test/probe/smoke saves were removed; pre-existing profile and engine data were preserved.
- No source modifications or commits occurred during verification.
- `project.godot` showed an LF→CRLF status notice with an empty diff. Forty-two generated local `.gd.uid` sidecars and pre-existing `export/`, `screenshot_test.png`, and its `.import` file remained local/untracked.

## Acceptance and platform boundary

**M6-002C is CLOSED for Windows Desktop.** The result is Static-checked, Editor-verified and Runtime-verified on the exact tested HEAD above.

Physical Android device verification, Android export verification and release/Gradle/AAB/store verification were **not performed** and remain unverified. Do not infer those results from the Windows Desktop pass.

The Crawler/Hound scene values remain provisional greybox defaults, not approved final Chapter 1 balance. No XP, rewards, loot, authored mission, story content or economy values were added by this increment.
