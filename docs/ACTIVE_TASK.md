# Active Task and Handoff

## M0-001 — Verify and complete Godot project foundation
- Owner: Antigravity (completed)
- Branch: `development/godot-4.7.2-foundation`
- Completion commits: `e9b235536b79507800e7900ed8b7cc86e2b2565b`, follow-up verified on `ef0a06624bdd3eac30c1695408fc4cac4d1f6b36`
- Status: **Completed** — Initial foundation and explicit `window/handheld/orientation=0` follow-up verified on Godot `4.7.2.stable.official.ed1daf0bf` (Windows desktop).

## M1-001 — Player, camera, movement and input foundation
- Owner: Antigravity (completed) → Handoff to ChatGPT for M2 definition
- Design/spec owner: ChatGPT
- Branch: `development/godot-4.7.2-foundation`
- Base commit: `ef0a06624bdd3eac30c1695408fc4cac4d1f6b36`
- Status: **Complete** (Static-checked, Editor-verified, and Runtime-verified on Windows desktop `Vulkan 1.2.142 - Forward Mobile`; Android device & APK export not tested).

### Preflight gate — M0 configuration follow-up
- [x] Pull this branch and confirm `project.godot` contains `window/handheld/orientation=0`.
- [x] Run Godot 4.7.2 headless import and editor startup; confirm no parse/import errors.
- [x] Run the M0 test scene and confirm the runtime log still reports landscape and the Mobile renderer (`RendererConfig=mobile Runtime=mobile`, `Viewport=(1280.0, 720.0) Landscape=true HandheldOrientation=0`, `RenderedFrames=5`).
- [x] Append the exact command, Godot version, result and limitations to [TESTING_AND_VERIFICATION.md](TESTING_AND_VERIFICATION.md).

### Approved design constraints
- One playable protagonist; 3D `CharacterBody3D` controller with a capsule greybox until the art pipeline is proven.
- Full 360-degree movement, camera-relative: input up moves toward the camera's forward ground-plane direction; diagonal input is normalized; no grid or lane movement.
- Fixed-yaw angled top-down camera, target pitch 50–55 degrees (52.5 degrees), follow smoothing target 0.12–0.20 seconds (0.16 seconds). Keep the player readable and avoid camera clipping through test geometry.
- Initial movement speed target: 5.0 m/s. Prototype values only.
- Controls work with keyboard (WASD/Arrows + Space), gamepad (left stick + south face button), and Android touch (left virtual joystick + right dodge button, hidden on desktop by default).
- Dodge prototype: 2.5 m intended travel, 0.30 s duration, 2.0 s cooldown, 0.18 s protected-window timer (movement/cooldown/state only; no combat/damage).
- Centralized InputMap + `PlayerInputAdapter`, typed GDScript, separated input/movement/dodge/camera, primitive greybox meshes/materials only.

### Acceptance criteria
- [x] M0 preflight gate passes and is documented.
- [x] Player scene instantiates and runs in Godot 4.7.2 with no parser, resource or runtime errors.
- [x] WASD, gamepad left stick (tested via simulated `InputEventJoypadMotion`), and Android touch joystick (tested via simulated `InputEventScreenTouch`/`InputEventScreenDrag`) all produce the same normalized camera-relative movement contract.
- [x] Movement is 360-degree, diagonal speed is normalized (`5.000 m/s`), and the player cannot move through static collision geometry.
- [x] Player stops predictably on input release (`0.0000 m/s`); acceleration/deceleration are tunable exported values.
- [x] Camera maintains the target angled view (`-52.5°` pitch, `0.0°` yaw), follows smoothly (`0.16s`), and pulls closer via sphere-cast occlusion check to prevent clipping through test geometry (`TallOcclusionWall` dist `4.99m < 11.5m`).
- [x] Dodge starts only when available, moves the player collision-safely (`2.500m` unobstructed; stops at `WallNorth`), ends after `0.30s`, starts `2.0s` cooldown, and becomes available again after cooldown.
- [x] Dodge protected-window timer (`0.18s`) is exposed via `is_protected_window_active()`, `get_protected_window_remaining()`, `protected_window_started`, and `protected_window_ended`; no combat/damage system implemented.
- [x] Touch controls are visible and usable in Android/preview layout, respect safe areas, and are hidden in desktop mode by default.
- [x] Test arena (`scenes/arenas/m1_test_arena.tscn`) includes flat ground, ramp (`WestRamp` + `ElevatedPlatform`), obstacles, `TallOcclusionWall`, and boundary walls.
- [x] Static checks, editor startup, headless + windowed automated suite (`51/51` pass), and windowed scene smoke runs pass; exact commands, results, platform and limitations recorded in [TESTING_AND_VERIFICATION.md](TESTING_AND_VERIFICATION.md).
- [x] No third-party assets or licences are introduced.
- [x] One complete M1 commit prepared for push to `development/godot-4.7.2-foundation` (final commit SHA reported in user relay message).

### Implementation handoff (Antigravity fills after completion)
- Commit SHA: Reported in final handoff message after push (base `ef0a06624bdd3eac30c1695408fc4cac4d1f6b36`)
- Changed files:
  - `project.godot`
  - `scenes/player/player.tscn`, `scenes/camera/follow_camera.tscn`, `scenes/ui/touch_controls.tscn`, `scenes/ui/m1_debug_overlay.tscn`, `scenes/arenas/m1_test_arena.tscn`
  - `scripts/input/player_input_adapter.gd` (+ `.uid`), `scripts/player/dodge_controller.gd` (+ `.uid`), `scripts/player/player_controller.gd` (+ `.uid`), `scripts/camera/follow_camera.gd` (+ `.uid`), `scripts/ui/touch_controls.gd` (+ `.uid`), `scripts/ui/m1_debug_overlay.gd` (+ `.uid`), `scripts/arenas/m1_test_arena.gd` (+ `.uid`)
  - `tests/m1_foundation_tests.gd` (+ `.uid`)
  - `docs/TESTING_AND_VERIFICATION.md`, `docs/IMPLEMENTATION_STATUS.md`, `docs/ACTIVE_TASK.md`
- Godot version / host: `4.7.2.stable.official.ed1daf0bf` on Windows `10.0.26300`, `NVIDIA - GeForce GT 710`, `Vulkan 1.2.142` (`Forward Mobile`)
- Tests and exact outcomes:
  - `T-M0-006..009`: M0 orientation follow-up import, static check, editor startup, and 3D scene runtime all passed (exit `0`).
  - `T-M1-001..003`: Headless import, 9 GDScript `--check-only` checks, and `--editor --quit` passed (exit `0`).
  - `T-M1-004` & `T-M1-005`: `tests/m1_foundation_tests.gd` passed `51/51` both headless and windowed (`Vulkan 1.2.142 - Forward Mobile`).
  - `T-M1-006`: Windowed `--quit-after 30` runs passed for `m1_test_arena.tscn` (desktop + `-- --touch-ui`) and `m0_test_3d.tscn`.
- Known issues / limitations:
  - No physical Android device attached (`Device-verified` = No); Android APK/Gradle export unverified (`Release-verified` = No; Gradle JBR 25 vs JDK 17, Build Tools 36.1.0, and NDK 29.0.14206865 blockers documented in M0).
  - No physical gamepad hardware tested (gamepad verified via `InputEventJoypadMotion` injection).
- Next recommended task: **M2-001 — Combat / Enemies** (shared combat architecture, targeting/auto-basic-attack loop, damage/hitboxes integrating M1's `DodgeController` protected window, and greybox target/enemy test in `m1_test_arena` or dedicated combat arena per `docs/DEVELOPMENT_PLAN.md`).


---

## M2-001 — Combat and Enemies
- Owner: ChatGPT (source implementation, code review, repository commits and documentation) → Antigravity (Godot build/runtime/device/export verification) → ChatGPT (verification review and corrective source changes if required).
- Design/spec owner: ChatGPT.
- Branch: `development/godot-4.7.2-foundation`.
- Base commit: `d45ae3fadb0761c8f1544cc01fa47c1a41cb3e2d` (M1-001).
- Status: **Designed — ready for implementation; no M2 code has been implemented or verified yet.**
- Full task contract: [M2_COMBAT_ENEMIES_SPEC.md](M2_COMBAT_ENEMIES_SPEC.md).
- Scope: shared typed damage/health contract; automatic nearest-valid-target basic attack; player health and M1 dodge protected-window integration; one reusable greybox melee enemy with readable telegraph and minimal AI state machine; dedicated M2 arena/debug overlay; automated combat and M1 regression tests.
- Exclusions: occupations/skills, progression/equipment/loot, status/resistance/critical systems, bosses/ranged enemies/waves, missions/save/checkpoints/game-over UI, final art/audio/VFX and third-party assets.
- Required workflow: ChatGPT inspects the current source and required project docs, implements one complete coherent milestone using repository tools, updates documentation and commits/pushes to this existing branch. Antigravity then pulls the exact implementation commit and performs Godot 4.7.2 headless/static/editor/windowed tests and available builds/device/export checks, reporting exact evidence. ChatGPT reviews results and makes corrective source commits if needed; Antigravity retests. Do not create branches, force-push or merge to main.
- Next recommended milestone after M2: **M3 — Occupations and Abilities**, only after M2 passes review.

### Workflow
Read `AGENTS.md`, `docs/PROJECT_RULES.md`, `docs/DECISIONS.md`, `docs/IMPLEMENTATION_STATUS.md`, this file and `docs/DEVELOPMENT_PLAN.md` before editing. ChatGPT is the primary source implementation owner when repository tools support the change. Antigravity owns Godot build/runtime/device/export verification and handles only work that requires capabilities beyond ChatGPT's available tools or is explicitly delegated. Do not create a branch, force-push, merge to `main`, or modify preserved legacy branches.


## M2-001 — Combat and Enemies
- Owner: ChatGPT (source implementation) → Antigravity (Godot verification)
- Branch: `development/godot-4.7.2-foundation`
- Base: `d5d73325b6a750dbe9f27f63df3489c0084cb5de`
- Status: **Desktop & Android debug-APK device verification complete on `696f80e43866a58924612eb65983adb7526f1bb6`; ready for ChatGPT review (Android export config follow-up or M3 transition).**
- Scope delivered: shared typed DamagePacket/HealthComponent; player health and death handling; nearest-valid-enemy targeting with range/line-of-sight filtering; automatic close-range greybox attacks; reusable melee enemy with IDLE/CHASE/TELEGRAPH/ATTACK/RECOVERY/DEAD states; one-shot attack activation; dodge protected-window integration; dedicated two-enemy M2 arena and debug overlay; health and scene-composition tests.
- M1 regression arena remains present at `scenes/arenas/m1_test_arena.tscn`; M2 is the configured startup scene for this development milestone.
- Antigravity verification report (Godot `4.7.2.stable.official.ed1daf0bf`):
  - On `696f80e43866a58924612eb65983adb7526f1bb6`: M2 static check PASS (`exit 0`); M2 automated suite PASS (`17/17`, `exit 0`, including both death-counter assertions); M1 regression PASS (`51/51`, `exit 0`).
  - Previously on `1a448ba217748ee596496dbc6534ffb8460f2424`: headless import PASS, 16/16 script static checks PASS, editor startup PASS, windowed M2 arena PASS (`900` frames), and external read-only combat probe PASS (`17/17`).
  - Physical Android device verification (temporary local `import_etc2_astc=true` + prebuilt debug `export_presets.cfg`, reverted afterward): exported `DarkSummoner-m2-debug.apk` (`28.3 MB`, `apksigner` debug-signed), installed and launched on `vivo I2202` (`13976209980009S`, Android `14` / API `34`, `Qualcomm Adreno 650`, `Vulkan 1.1.128 - Forward Mobile`), verified `2400x1080` landscape framing, touch joystick + dodge UI inside safe areas, live auto-combat HUD, and HOME suspend/resume survival (`50th=2ms`, `99th=6ms` GPU frame time).
- Known issues / findings for ChatGPT:
  - Android export from clean repo fails until `textures/vram_compression/import_etc2_astc=true` is persisted under `[rendering]` in `project.godot` and `export_presets.cfg` (plus a placeholder app icon) is added.
  - `tests/m2_combat_tests.gd` covers health contract & scene composition (`17/17`); full combat timing/physics assertions from the external probe can optionally be merged into `tests/m2_combat_tests.gd`.
  - Release/Gradle APK+AAB signing remains unverified (`Release-verified` = No; M0 Gradle toolchain mismatches unchanged).
- Handoff: Documentation updated with M2 re-verification and physical device evidence; ready for ChatGPT review and next milestone (**M3 — Occupations and Abilities** or optional M2 export-config polish).


## M2 Android export configuration follow-up (2026-12-04)

- **Reviewed device evidence:** Antigravity confirmed the prebuilt debug APK was installed and run on the physical `vivo I2202`, Android 14 / API 34. This is **Device-verified** for the reported debug build and smoke-test scope; it does not establish a clean-repository export or release verification.
- **Source change:** Persisted `textures/vram_compression/import_etc2_astc=true` under `[rendering]` in `project.godot` to satisfy the Android ETC2/ASTC import prerequisite found during the device test.
- **Deliberately not added:** `export_presets.cfg` and a placeholder app icon. The reported temporary preset was reverted and its settings have not been independently reviewed as a reusable, repository-safe preset. No secrets or signing credentials are committed.
- **Release status:** **Not release-verified.** Gradle AAB/release signing and store checks remain blocked by JDK 17 vs Studio JBR 25, missing Build Tools `36.1.0`, missing NDK `29.0.14206865`, and the absence of a release keystore.
- **Re-verification completed on:** `bc6605579cc57578383ea0e7f96daeaa0a6c48a1`. Antigravity confirmed exact branch HEAD, clean working tree, persisted setting, headless import PASS (exit 0), and Android debug export PASS (exit 0) using a temporary local `export_presets.cfg` that was deleted after export.
- **Device re-verification:** Exported `DarkSummoner-bc66055-debug.apk` (28,340,624 bytes; debug-signed; v2/v3 signatures verified) installed and launched on `vivo I2202` / Android 14 API 34. App remained alive; landscape fullscreen and Adreno 650 / Vulkan Forward Mobile reported; zero runtime errors/crashes reported.
- **Remaining:** Release AAB, Gradle toolchain, release signing and store validation remain unverified. Do not label this release verification.


## M3-001 — Occupation Selection and Ability Runtime Foundation
- Owner: ChatGPT (source implementation, review, tests and docs); Antigravity (Godot import, parser, editor, runtime and device verification).
- Branch: `development/godot-4.7.2-foundation`
- Base SHA: `0eaf1122ee97eac0c2138e9b8b060319fc81cc4e`
- Scope: implement the approved three-occupation definitions and mastery-branch labels; enforce Chapter 2-gated, one-time occupation selection per campaign; add a reusable four-slot ability loadout/activation contract with per-slot cooldown and configurable energy; add automated tests and update handoff/status docs.
- Exclusions: no final occupation skill names/effects, damage/balance values, energy generation rules, mastery node effects/progression, skill-point awards, UI selection flow, touch ability buttons, respec, save persistence or campaign chapter progression. These require separate approved designs or M4/M5 systems.
- Acceptance: three valid occupation definitions; each exposes its approved three mastery branches; selection is unavailable until explicitly unlocked, succeeds once and cannot be switched in a campaign; loadout rejects invalid/duplicate slots atomically; ability activation respects actor death, dodge, per-slot cooldown and configured energy; no ability effect is invented or applied by the shared controller.
- Verification requested: headless import, static checks for all new scripts, M1/M2 regression suites, M3 test suite, editor startup and M2 arena smoke test. Physical Android test is not required for this framework-only change; no device verification claim until tested.
- Task status: source implemented; Antigravity verification pending.


### M3-001 verification result — PASS (2026-12-04)
- Verified HEAD: f0c1ee468ca1bee5272927f2d4285d3c4a601c3e on development/godot-4.7.2-foundation; Antigravity fast-forward pulled from origin.
- Godot 4.7.2.stable.official.ed1daf0bf; Windows 10.0.26300; NVIDIA GeForce GT 710; Vulkan 1.2.142 / Forward Mobile.
- Headless import: PASS, exit 0; all four new global classes registered.
- Static checks: PASS, all five M3 scripts exit 0; no parser warnings/errors.
- M1 suite: PASS, 51/51; M2 suite: PASS, 17/17; M3 suite: PASS, 31/31; all exit 0.
- Editor startup: PASS, exit 0, zero warnings/errors.
- Windowed M2 arena smoke run: PASS, exit 0, zero runtime warnings/errors.
- External read-only combat/movement/dodge probe: PASS, 17/17; movement, nearest-target auto-attacks, enemy state/telegraph/attack/recovery, dodge protected-window rejection, target switching, and player/enemy death confirmed.
- Antigravity reports no source edits and no commits. project.godot only showed LF→CRLF status notice with empty git diff; five generated M3 .gd.uid sidecars were untracked local outputs (plus seven existing M2 sidecars), not committed.
- Classification: M3-001 is Static-checked, Editor-verified and Runtime-verified on Windows desktop. Not Android Device-verified or Release-verified for M3.
- Next: M3-001 complete. Proceed to M3-002 design approval for occupation-specific ability kits; do not invent unapproved effects or progression values.


## M3-002 — Occupation ability kits and mastery ledger
- Owner: ChatGPT source implementation; Antigravity verification.
- Branch: development/godot-4.7.2-foundation.
- Status: Source implementation committed; Godot verification pending.
- Implemented: three occupation-specific four-slot loadouts; provisional cooldown/energy/damage/range metadata; ultimate energy gain on successful basic hits; greybox single/line/area damage and Shadow Step collision-ray movement; sequential mastery ledger for all 36 approved nodes.
- New runtime: scripts/occupations/occupation_ability_runtime.gd, attached to the player scene.
- New tests: tests/m3_002_occupation_ability_tests.gd.
- Not implemented: full spirit AI, real guard/barrier absorption, enemy control AI, decoys/counters, mastery stat modifiers, UI, persistence, animation/VFX/SFX and final balance.
- Antigravity must run import, --check-only on changed scripts, M1/M2/M3-001/M3-002 suites, editor startup, M2 smoke test and occupation-specific read-only behaviour probes. Do not modify source during verification.


## M3-002 corrective source handoff (2026-12-04)

- Antigravity's first verification found a GDScript parser error in `scripts/occupations/occupation_ability_runtime.gd`: the occupation kit dictionaries used unquoted keys with colon syntax.
- ChatGPT corrected all kit dictionary keys to quoted String keys on the existing branch. No branch was created and no force-push was used.
- Hardened `tests/m3_002_occupation_ability_tests.gd`: if the runtime node is missing, the runner records a failure, frees the player and calls `_finish()` rather than crashing on a nil reference and hanging.
- Added test assertions for empty initial energy, 8 energy per successful basic-hit signal (six hits = 48), and successful occupation damage delivery to an enemy `HealthComponent` for all three occupation kits.
- Latest source commits: `d74e1ac6adc6fdb0952afcfea4e08c64a91c5ebb` (dictionary syntax fix), followed by `0bf6c79e5eaceabdb8070ea981fdaae44455b96e` (test hardening and coverage).
- **Status: corrective source changes pushed; Godot verification pending.** Do not mark M3-002 complete until Antigravity passes static checks, the M3-002 suite, the M3/M2/M1 regression suites, editor startup and arena smoke test.
- Shadow Step collision behaviour still requires a dedicated runtime physics probe; the first corrective test extension covers energy and damage delivery but does not claim to verify collision blocking.


### Follow-up correction
- A source review of the first dictionary-key patch found that the `id` field label had been dropped from each dictionary literal. Corrected all 12 entries to use explicit `"id":` keys in commit `91b0d436b0d36dda3a7f6043f729ec999be39ee1`.
- **Latest corrective source SHA:** `91b0d436b0d36dda3a7f6043f729ec999be39ee1`. This supersedes the earlier syntax-fix commit for retesting. Godot verification remains pending.


## M3-002 corrective verification round 2 (2026-12-04)

- Antigravity verified target HEAD `730870d7d09411e007ff4a0264959c21a6e8875b` on Godot `4.7.2.stable.official.ed1daf0bf`, Windows 10.0.26300, NVIDIA GeForce GT 710, Vulkan 1.2.142 / Forward Mobile.
- Import and all three requested `--check-only` checks passed with exit 0 and no parser/type warnings.
- M3-002 suite failed: 67 passed / 3 failed (exit 1). All three failures were synthetic test fixture setup: the child HealthComponent was unnamed, while runtime lookup expects the child name `HealthComponent`.
- Regression suites passed: M3-001 31/31, M2 17/17, M1 51/51. Editor startup, windowed M2 arena smoke, external M1/M2 behaviour probe 17/17 and Shadow Step wall/cooldown/energy probe 12/12 all passed.
- Shadow Step probe found a minor vertical hop on wall collision because the ray hit point's Y coordinate was copied to the actor destination. Corrected by preserving the actor's existing Y coordinate after horizontal collision adjustment.
- Source corrections pushed: `1934d8ce0e5f29bde63f52aa087b355c721f8941` names the synthetic test child `HealthComponent`; `b0dab17a686b574f0b3a9fb466c4f85de8533d6c` preserves player height during Shadow Step wall collision.
- Latest source revision: `b0dab17a686b574f0b3a9fb466c4f85de8533d6c`. **M3-002 remains open pending rerun of the M3-002 suite and regression/editor smoke checks on this exact revision.**
- Godot generated 14 local `.gd.uid` sidecars during the reported verification. They were not source changes and must not be committed as part of this correction.


## M3-002 verification closeout — 2026-12-04

- **Status: COMPLETE for the current desktop prototype scope.** Antigravity verified branch `development/godot-4.7.2-foundation` at `cf9ee235a63212b5716ac27a633de01eefa695a1`; this revision includes source fixes `1934d8ce0e5f29bde63f52aa087b355c721f8941` (named synthetic HealthComponent fixture) and `b0dab17a686b574f0b3a9fb466c4f85de8533d6c` (preserve Shadow Step actor height on wall collision).
- Environment: Godot `4.7.2.stable.official.ed1daf0bf`; Windows `10.0.26300`; NVIDIA GeForce GT 710; Vulkan 1.2.142 / Forward Mobile.
- Headless import: PASS, exit 0. Static checks for `occupation_ability_runtime.gd` and `m3_002_occupation_ability_tests.gd`: PASS, exit 0, zero warnings/errors. The earlier `ability_definition.gd` static check also passed in the same verification sequence.
- Automated suites: M3-002 **70/70**, M3-001 **31/31**, M2 **17/17**, M1 **51/51**; all zero failures and exit 0.
- Shadow Step read-only wall probe: **13/13**, exit 0. Confirmed zero-energy rejection; three successful basic hits generate 24 energy; activation spends 18 and leaves 6; movement stops before the wall; vertical position remains unchanged (`y=0.000)); 7-second cooldown blocks immediate reactivation even after energy is replenished; Marked Prey deals 20 damage to the real greybox enemy (60 → 40).
- Editor startup: PASS, exit 0, zero warnings/errors. Windowed M2 arena smoke: PASS, exit 0, zero warnings/errors. External M1/M2 behaviour regression probe: **17/17**, exit 0.
- Working tree: Antigravity reports zero source modifications and nothing committed during verification. `git diff` is empty; `project.godot` only showed an LF→CRLF status notice. Fourteen generated untracked `.gd.uid` sidecars remain local and are not part of the source change; do not commit them without separate review.
- **Verification classification:** M3-002 is Static-checked, Editor-verified and Runtime-verified on Windows desktop. Android debug export/device verification was not rerun for M3-002; **M3-002 Device-verified = No**. Gradle AAB/release signing/store validation remains **Release-verified = No**.
- Scope boundary remains: spirit AI, functional guard/barrier absorption, enemy control AI, decoys/counters, mastery stat modifiers, UI/touch ability controls, persistence, final balance, animation/VFX/SFX and Android/release verification are not included in this milestone.
- Next: M3-002 is closed. Continue only with the next task defined by the development plan or the user's explicit direction; do not treat prototype ability values as final balance.


---

## M4-001 — Progression and Equipment Design Audit
- Owner: ChatGPT (design/spec/docs); user (approval); Antigravity (later verification).
- Branch: `development/godot-4.7.2-foundation`.
- Status: **Complete — Draft 0.2 approved by the user on 2026-12-04.**
- Spec: [M4_PROGRESSION_EQUIPMENT_SPEC.md](M4_PROGRESSION_EQUIPMENT_SPEC.md).
- Approval includes XP thresholds and chapter/optional XP budgets; mastery-point progression/respec rules; Soul Legacy proposal; four equipment slots; inventory, rarity and upgrade proposal; Ashen Marks/Echo Dust; guaranteed story equipment path and anti-grinding guardrails.
- Remaining detailed design work: 36 individual mastery-node effects, final item catalogue/base stats, exact vendor prices and complete currency/material campaign totals.

## M4-001B — Occupation Mastery Effect Design and Runtime
- Owner: ChatGPT (source implementation, tests, review and docs); Antigravity (Godot import/static/editor/runtime/device verification).
- Branch: `development/godot-4.7.2-foundation`.
- Design document: [M4_MASTERY_EFFECT_MATRIX.md](M4_MASTERY_EFFECT_MATRIX.md).
- Status: **36-node design approved; baseline ability-state source slice committed and awaiting Godot verification. Mastery modifiers remain disabled pending baseline verification.**
- Approved scope: all 36 node values/triggers, additive effect rules, 35% player incoming-damage-reduction cap, separate 35% enemy outgoing-damage-reduction cap, 50% total combat critical-chance cap (equipment contribution capped at 35%), 20% cooldown-efficiency cap, 15% mastery energy-cost reduction cap, finite non-stacking barriers/wards, and boss-control limits.
- Locked structure: three branches × four sequential nodes per occupation; costs 1/2/2/4; 9 per branch; 27 for the full occupation tree. M4-001A provides one point per level (23 at Level 24; 28 at Level 29).
- Implementation rule: baseline abilities remain functional without mastery. No mastery node is a campaign gate, no cross-occupation purchases, and all occupations remain viable.
- Baseline source slice: AbilityStateRuntime, finite HealthComponent barriers, EnemyController mark/root/slow/pull hooks, damageable ShadowDecoy targeting, Guardian Manifest pulse, Shadow Wall barrier, Binding Chains damage/restraint, Marked Prey state, critical-chance caps and Shadow Step return-window/collision-safe return hooks. Decoy/return/slow/pull enhancements remain gated by their corresponding purchased mastery nodes; hooks are available independently.
- Following slice: integrate all 36 mastery effects against those tested baseline hooks, including deterministic stat aggregation and node-trigger limits. Do not partially enable nodes whose prerequisite behaviour is missing.
- Verification: Antigravity runs Godot 4.7.2 import/static/editor/runtime tests on the exact commit. ChatGPT does not claim local Godot verification.

## M4-001A — XP and Level-Up Contract
- Owner: ChatGPT (implementation/source/tests/docs); Antigravity (Godot verification).
- Branch: `development/godot-4.7.2-foundation`.
- Base: `05035efa641dacf0c224acee206b30c3697c9f4e` (approved M4 design/task documentation).
- Implementation commit: `d0380f6df96aa2e54be7b53b6713e0373912a728`.
- Status: **Complete — implementation accepted and Antigravity verification passed (2026-12-04).**
- Scope delivered: approved Level 1→30 XP thresholds; cumulative XP and overflow; Level 30 cap; unique first-clear XP claims; one mastery point per level gained integrated with the existing `OccupationAbilityRuntime` ledger.
- Exclusions remain: mission-specific XP allocation, save persistence (M5), UI, mastery-node effects, Soul Legacy runtime, equipment/inventory and economy runtime.
- Acceptance: 11,155 XP → Level 24; 16,030 XP → Level 29; 1,200 additional XP → Level 30; overflow/point awards/cap/duplicate claim protection and existing M3 mastery behavior all verified.
- Verification: headless import, three changed-script static checks, M4 suite (38/38), M3-002 (70/70), M3-001 (31/31), M2 (17/17), M1 (51/51), editor startup and windowed M2 arena smoke all passed on the exact implementation commit. Android device and release export remain unverified.


## M4-001B baseline verification closeout and warning cleanup

Antigravity verified exact HEAD 982c331c7284c3cfb8938fb3b0ab2550e7c6b4e7 on Godot 4.7.2. Headless import, seven static checks, editor startup and M2 arena smoke passed. Test suites: M4-001B 32/32, M4-001A 38/38, M3-002 70/70, M3-001 31/31, M2 17/17, M1 51/51 (239 total, zero failures). Read-only runtime probe 24/24. The only log issue was a non-fatal out-of-tree transform access in the M4-001B test fixture; corrected to assign local position before add_child. Production source is unchanged by this warning cleanup. See docs/TESTING_AND_VERIFICATION.md and docs/M4_001B_BASELINE_IMPLEMENTATION.md.


### M4-001B baseline verification closeout — 2026-12-04

- Final clean rerun verified by Antigravity on exact HEAD `18f309f54b713500f916fac622d463945fcad3a9`, branch `development/godot-4.7.2-foundation`.
- Command: `Godot_v4.7.2-stable_win64_console.exe --headless --path "F:\\test\\DarkSummoner" --script "res://tests/m4_001b_baseline_tests.gd"`.
- Result: `[M4-001B baseline] passed=32 failed=0`; exit code 0; zero warnings/errors. The SceneTree transform warning was resolved by assigning local `position` before adding the enemy to the tree.
- Antigravity made zero source edits. The baseline is formally closed for its tested Windows desktop scope. Android device and release verification are not implied.
- Next active task: complete M4-001B 36-node mastery integration, including all missing unmastered baseline prerequisites, all 36 gated modifiers/procs, automated coverage and documentation. The approved matrix and cross-system interpretations in `docs/M4_MASTERY_EFFECT_MATRIX.md` and `docs/DECISIONS.md` are authoritative.


## M4-001B — 36-node Mastery Integration
- Owner: ChatGPT (source implementation, code review, automated test authoring and documentation); Antigravity (Godot 4.7.2 import/static/editor/runtime verification).
- Branch: `development/godot-4.7.2-foundation`.
- Base SHA: `dede514efc790656a75b2984da7c556b6ee2093b`.
- Status: **All 36 node effects are committed in source; awaiting one design clarification and Godot verification.**
- Scope: implement all 36 approved nodes for the selected occupation only; preserve sequential 1/2/2/4 costs and the 27-point tree; wire node-gated damage, range, radius, cooldown, energy, critical, healing, mitigation, finite ward/barrier, proc, control and decoy effects; add automated tests and update handoff/status docs.
- Mandatory global caps: +30% mastery damage per ability; 20% combined cooldown efficiency; 15% mastery energy-cost reduction with round-up; 35% player incoming mitigation; 35% enemy outgoing reduction per attacker/target; 50% total critical chance with equipment contribution capped at 35%; Shadow Wall mastery barrier at most 20% max health.
- Exclusions: no UI, save persistence, final balance pass, art/VFX/SFX, Android device or release claims.
- Dependencies: M4-001A progression and M4-001B baseline are closed; use the approved matrix and DECISIONS.md as authority. No branch creation, force-push, legacy edits or main merge.
- Acceptance: all 36 node effects work only when purchased; baseline ability functionality remains available without mastery; no cross-occupation effects; per-target/per-cast proc limits and boss resistance are tested; M1/M2/M3/M4 regression suites pass; exact Godot verification is recorded by Antigravity.
- Design conflict resolved by user on 2026-12-04: core ability systems remain baseline; Shadow Decoy deployment, Phantom Return, Grasping Field slow and Abyssal Pull are mastery-gated enhancements. Matrix and handoff updated. Current subtask: final source review and Antigravity verification.


### M4 Soul Binder source integration — in progress

- Shared combat rules and all 12 Soul Binder node effects are committed. See `docs/M4_MASTERY_IMPLEMENTATION_HANDOFF.md` for source files, tests, global caps and verification instructions.


### Soul Binder mastery test handoff — 2026-12-04

- New suite: `tests/m4_soul_binder_mastery_tests.gd`.
- Covers all 12 Soul Binder purchases, sequential 27-point cost, Spirit Call/Wraith Strike/ultimate modifiers, Focused Command cost rounding, Soul Link, Resonant Bond, Guardian duration/ward, Shared Resolve + Soul Intercept, Resonance Burst, Ancestral Chorus energy return and timed expiry.
- Godot verification pending; do not claim runtime correctness until Antigravity runs the suite.


### Shadow Assassin mastery source and test handoff — 2026-12-04

- Source wiring added for Shadow Step travel/return, Veil Dash, Unseen Passage, Marked Prey bonuses, Twin Execution/Final Severance damage, Weakness Exploit critical chance, Shadow Decoy, Veil Counter, Silent Field and Nightfall.
- New suite: `tests/m4_shadow_assassin_mastery_tests.gd`.
- Source committed; Godot verification is pending.


### Shadow Mage mastery source and test handoff — 2026-12-04

- Source wiring added for Shadow Bolt damage/range, Umbral Lance pierce, Void Burst splash, Eclipse Nova, Shadow Wall strength/duration, Phantom Spear retaliation and Binding Chains slow/pull/Null Zone/Abyssal Dominion.
- New suite: `tests/m4_shadow_mage_mastery_tests.gd`.
- Source committed; Godot verification is pending. Run this suite and all regressions against the latest handoff HEAD.


### M4-001B verification correction handoff — 2026-12-04

- First full mastery verification on source SHA `1307807efba8b810f519a69b7216b0e35d00867f`: import and nine production static checks passed; Soul Binder 36/36 passed; shared rules 12/14, Shadow Assassin 28/29, and Shadow Mage parse failed due to test-only defects. All six existing regression suites passed (239 assertions total); editor startup, M2 arena smoke and focused read-only probes passed.
- ChatGPT committed test-only corrections:
  - `2c0a65a8841a96bb3db709952ece30d7ed6e5b3b` — corrected shared mitigation test HP expectations.
  - `85b0f3fee9c2197b9e68388c211bd1fb24ce90da` — use a fresh living enemy for the Nightfall test.
  - `a151525379a56ddd042064ff62a976daf3352b3a` — fix Mage GDScript statement line breaks and initialize damage-test enemies to 100 HP.
- No gameplay source, scene fixture, or approved mastery design values were modified.
- **Current status: corrective test commits pushed; M4-001B remains OPEN pending Antigravity rerun.** Run all four mastery suites plus all regressions, import/static checks, editor startup, windowed arena smoke and focused runtime probes on the latest branch HEAD. Record exact counts and distinguish static/runtime evidence. Do not close M4-001B until all four new mastery suites pass.
- Full evidence and correction details: [M4_MASTERY_IMPLEMENTATION_HANDOFF.md](M4_MASTERY_IMPLEMENTATION_HANDOFF.md).
- Android device and release verification remain unclaimed.


---

## M4-001B full mastery integration — CLOSED (2026-12-04)

- **Branch:** `development/godot-4.7.2-foundation`.
- **Exact verified HEAD:** `80021003c853321fdb3a9caa89a69d23a05230d9`.
- **Status:** **PASS — Static-checked, Editor-verified and Runtime-verified on Windows desktop.**
- Godot: `4.7.2.stable.official.ed1daf0bf`; Windows 10.0.26300; NVIDIA GeForce GT 710; Vulkan 1.2.142 / Forward Mobile.
- Headless import PASS; static checks 13/13 PASS with zero parser/type warnings.
- Mastery suites: shared rules 14/14, Soul Binder 36/36, Shadow Assassin 29/29, Shadow Mage 35/35 = **114/114**.
- Regression suites: M4-001B baseline 32/32, M4-001A 38/38, M3-002 70/70, M3 occupations 31/31, M2 17/17, M1 51/51 = **239/239**.
- Combined automated assertions: **353 passed / 0 failed**. Editor startup and windowed M2 arena smoke passed. Focused mastery runtime probe passed **69/69**. Zero warnings/errors reported.
- Antigravity reports no source modifications or verification commits; tracked diff empty. 24 generated local `.gd.uid` sidecars remain uncommitted.
- Approved matrix and resolved baseline/gating rules are preserved. Full evidence: [M4_MASTERY_IMPLEMENTATION_HANDOFF.md](M4_MASTERY_IMPLEMENTATION_HANDOFF.md).
- **Verification boundary:** Android physical-device and Android/release export verification were not performed for this mastery integration; Device-verified and Release-verified remain No.
- **Next task:** proceed to the next milestone in `docs/DEVELOPMENT_PLAN.md` after reviewing its scope and dependencies. Do not infer Android or release acceptance from this desktop closeout.


---

## M5-001 — Mission, Checkpoint and Campaign Save Foundation

- **Status:** Draft specification created; awaiting user approval of five player-facing save/death decisions before gameplay implementation.
- **Spec:** [M5_MISSIONS_SAVE_SPEC.md](M5_MISSIONS_SAVE_SPEC.md).
- **Branch:** `development/godot-4.7.2-foundation`.
- **Base after spec commit:** `b2a04402b3ac01a84652e7d15b2c8feb4cd77104`.
- **Scope:** data-driven mission definitions and prerequisite validation; mission/objective lifecycle; first-clear XP reward transaction and discovery claims; reusable checkpoint activation; versioned local campaign save/load with atomic writes and deterministic restore; focused automated tests.
- **Dependencies:** M1–M4 current prototype foundations. Preserve approved eight-chapter continuity, 11,155 mandatory XP / 4,875 optional XP budgets, no-repeat first-clear rewards, XP escrow until mission completion, permanent one-time occupation choice and mastery ledger rules.
- **Exclusions:** mission/journal/results UI, authored full campaign mission catalogue, Ashenbrook vertical slice, equipment/economy/Soul Legacy runtime grants, cloud sync, online services and release claims.
- **Approval gate:** one vs multiple save slots; active-mission resume behaviour; checkpoint health restoration; death/objective reset policy; autosave-only vs manual save. See Section 8 of the spec. No gameplay source changes until these are resolved.
- **Owner after approval:** ChatGPT source implementation/tests/docs; Antigravity Godot verification on exact pushed commit.


## M5-001 approval and source handoff — 2026-12-04

- **Player-facing decisions approved:** one automatic campaign slot; active mission resumes at last activated checkpoint with progress from the latest save; full health on checkpoint recovery; death preserves in-progress objectives; autosave only with no manual save/load UI.
- **Source commit:** `a1a8ad5118cd0b25801c9befd599c1601a31f4bf`.
- **Implemented source:** typed mission/objective/checkpoint definitions; registry validation and prerequisite-cycle checks; event-driven objective tracking; first-clear and discovery XP claim integration; checkpoint identity and spawn-marker resolution; versioned JSON save, temporary replacement and backup recovery; progression/occupation/mastery persistence contracts; focused M5 test suite.
- **Status:** source committed; Godot import/static/editor/runtime verification pending Antigravity.
- **Integration boundary:** world-level death/scene-transition and full-health restoration still require player/world orchestration. Checkpoint scene/spawn identity and marker transform resolution are available to that integration. Do not mark the full M5 acceptance gate complete until these behaviours are wired and verified.


### M5-001 source corrective closeout — 2026-12-04

- Initial source commit: `a1a8ad5118cd0b25801c9befd599c1601a31f4bf`.
- Corrective commit `39beb06206a6127b1c3fe047238055566919b5db`: snapshot and restore mastery points together with XP when a mission/discovery reward save transaction fails; require a registered checkpoint spawn marker before activation; attempt the backup save when the primary file is invalid.
- Corrective commit `11b30df2c7f631ccac0adccfc139b3c05dd6baa2`: wire the mission reward transaction to the player's mastery runtime for complete rollback.
- **Latest source HEAD:** `11b30df2c7f631ccac0adccfc139b3c05dd6baa2`.
- Godot verification remains pending. Antigravity must test the exact latest HEAD, not an earlier commit.


### Final source review corrections before verification — 2026-12-04

- `7a000030ea140503f33df4de8047808ffa9d5887`: removed a duplicate local checkpoint definition binding found during read-back review.
- `69a9b462da7c7034fdaf11ef244e3fcaef0cf2f5`: suppress occupation/mastery autosave callbacks while a campaign restore is in progress, preventing a partially restored state from being written.
- **Latest verification target:** `69a9b462da7c7034fdaf11ef244e3fcaef0cf2f5`.
- All M5 implementation and verification status remains pending Godot 4.7.2 testing by Antigravity.


### Latest M5 verification target — 2026-12-04

- **Exact source HEAD:** `7d7a4a534c2795c299840c86bf0a2230716b50ba`.
- Added explicit active-mission and objective-progress access for restore verification, rejected inconsistent mission states against prerequisite completion, and formatted restore orchestration as a grouped expression.
- Antigravity must verify this exact HEAD, including active mission resume and saved objective counts. No Godot verification is claimed yet.



## M5-002 — Checkpoint death recovery and scene routing — CLOSED

- **Status:** Complete for Windows Desktop verification.
- **Verified branch / exact HEAD:** development/godot-4.7.2-foundation / 6f6bce5e46686dce6c440204bdf67dac99d54a5d.
- **Corrective implementation:** capture player-owned campaign state from the outgoing player's tree_exiting signal, restore the snapshot onto the replacement player during scene binding, and clear the pending snapshot only after successful restoration.
- **Antigravity verification:** Godot 4.7.2.stable.official.ed1daf0bf, Windows desktop, Vulkan Forward Mobile, NVIDIA GeForce RTX 3050 Laptop GPU.
- **Import/static/editor:** headless import PASS (exit 0); seven GDScript static checks PASS (7/7, exit 0); editor startup PASS (exit 0); windowed M2 arena smoke PASS (exit 0).
- **Automated tests:** all 12 suites PASS, **421 passed / 0 failed**. M5-002 26; M5-001 42; M1 51; M2 17; M3-001 31; M3-002 70; M4-001A 38; M4-001B 32; shared M4 combat rules 14; Soul Binder 36; Shadow Assassin 29; Shadow Mage 35.
- **Focused runtime probe:** **44/44 PASS**. Confirmed pre-free snapshot timing, XP/claim ledger, occupation and mastery transfer, successful pending-snapshot clearing, failed-restore retention, no intermediate autosaves, same-scene and cross-scene lethal-damage recovery, full health, checkpoint placement, dodge reset and mission-objective retention.
- **Warnings/errors:** no unintended parser, type or runtime warnings/errors. One expected push_error was emitted by the synthetic invalid-payload test to verify failed-restoration retention.
- **Local verification artifacts:** generated .gd.uid sidecars, pre-existing local exports/screenshots and an empty-diff line-ending notice were reported; no source modifications or commits were made during verification. The smoke-generated campaign save was removed.
- **Classification:** Static-checked, Editor-verified and Runtime-verified on Windows Desktop.
- **Not verified:** Android device, Android export and release/Gradle/store readiness. These remain separate gates.
- **Evidence:** M5-002 verification handoff and testing record.

## M6-001 — Ashenbrook Vertical Slice Specification and Readiness

- **Owner:** ChatGPT — repository/source inspection, design specification and documentation; Antigravity — Godot inspection/probes only where editor/runtime evidence is required.
- **Branch:** development/godot-4.7.2-foundation.
- **Base SHA:** 6f6bce5e46686dce6c440204bdf67dac99d54a5d.
- **Status:** Active — specification and readiness audit only. No M6 gameplay implementation is authorised by this task.
- **Objective:** turn the roadmap's Ashenbrook vertical-slice outline into one complete, testable, implementation-ready contract grounded in the current repository and approved design decisions.
- **Required scope:**
  1. Audit current scenes, scripts, resources, mission/save/checkpoint systems, onboarding, equipment/progression and test fixtures. Record reusable systems and missing pieces.
  2. Define the slice boundary, player entry point, connected explorable route, settlement interaction, return path and checkpoint/save/reload loop.
  3. Specify one main mission, one side mission and one Forgotten Soul discovery, including prerequisites, objective steps, completion/failure conditions, dialogue beats and continuity checks.
  4. Define Hollow Crawler and Gloom Hound combat roles, readable telegraphs, encounter placement and tuning inputs; define the Hollow Stag mini-boss encounter and its distinct mechanics without inventing unapproved final balance values.
  5. Define one guaranteed reward package and its XP/equipment/material consequences using only approved progression/economy rules; identify any unresolved reward values explicitly.
  6. Define the separate occupation test arena and test coverage for Soul Binder, Shadow Assassin and Shadow Mage without making occupation selection available during Chapter 1.
  7. Specify environment/prop/NPC/enemy asset requirements, provenance/licence checks, performance budgets to be measured, and placeholder policy.
  8. Map acceptance tests across mission flow, objective persistence, death recovery, checkpoint routing, save/reload, reward idempotency, combat, and all three occupation test paths.
- **Dependencies / design constraints:** preserve the approved eight-chapter continuity and Chapter 1 Ashenbrook setting; Chapter 1 precedes occupation awakening/selection; main-story progression must not depend on optional grinding; reuse the verified M1–M5 foundations; no unapproved final damage, economy, Soul Legacy, identity, story or monetisation decisions.
- **Explicit exclusions:** no gameplay source changes, new scenes, art imports, asset purchases, final audio/VFX, platform export work or balance changes during M6-001. No Android/release verification claim.
- **Acceptance criteria:**
  - Repository inventory identifies exact reusable files and gaps.
  - A complete M6 vertical-slice specification exists with a clear player journey, mission/objective state model, dialogue/story beats, encounter designs, reward contract, asset list and implementation sequence.
  - Every value is either linked to an approved decision, marked prototype-only, or listed as an open decision; no silent invention.
  - All cross-system dependencies and contradictions are resolved or explicitly escalated before implementation.
  - Each implementation task has bounded scope, file targets, automated tests, runtime probes and acceptance evidence.
  - Documentation is internally consistent and committed as one coherent documentation change.
- **Next task after acceptance:** M6-002 — implement the approved Ashenbrook vertical slice in small, independently verifiable coherent commits. Do not start M6-002 until M6-001 is reviewed and approved.


### M6-001 specification audit update — 2026-12-05

- Specification draft: [M6_ASHENBROOK_VERTICAL_SLICE_SPEC.md](M6_ASHENBROOK_VERTICAL_SLICE_SPEC.md).
- Initial draft commit: `1c8334ecf5dfff3c1f13b7d098265d8c16724ef0`; target/design-baseline reconciliation: `442a0e9bf0c3c98cff5eab6f824a8b7154f149ad`.
- Repository audit completed for player/combat/enemy, mission, checkpoint/save, progression/occupation, test arenas, touch UI, equipment design authority and asset register.
- Key gaps recorded: no Ashenbrook scene or authored mission registry; no interaction/dialogue/journal UI; no Crawler/Hound/Stag authored behaviours; no item database/inventory runtime; CampaignRuntime has an M2-only initial checkpoint; MissionManager has one active mission and no event-ID dedupe.
- The draft defines a connected route, candidate main/side mission and Forgotten Soul discovery, enemy/boss contracts, reward constraints, separate occupation test arena, persistence requirements, tests and bounded M6-002 sequence.
- **Status remains Active — draft ready for user review.** M6-002 is not authorised. Mission titles/dialogue, XP allocations, guaranteed item identity/stats and minimum-tier Android device remain open for approval. Carried-forward targets: 10–15 minute slice, 90–110 minute full Chapter 1, 30 FPS minimum / 60 FPS recommended. Hollow Stag design baseline: Antler Rush, Ground Rend, Branch Sweep and Predator’s Circle; numerical tuning remains open.
- No gameplay source, scene or asset was changed. No Godot import/editor/runtime/device/release verification was performed for M6-001.


### M6-001 Chapter 1 campaign-document reconciliation — 2026-12-05

- Reconciled the Ashenbrook slice against the earlier approved Chapter 1 campaign notes and added the recovered baseline to `docs/DECISIONS.md` and `docs/M6_ASHENBROOK_VERTICAL_SLICE_SPEC.md`.
- Locked Chapter 1 main-mission order: The Unfinished Battle; A Place to Call Home; The Missing; Beyond the Watch; Voices Beneath Stone; The Records That Changed; The Abandoned Outpost; No Way Back; The Hunter.
- Corrected mission identity: The Unfinished Battle is main mission 1; The Missing is main mission 3 and the M6 slice's main mission. The slice begins after missions 1 and 2 have completed.
- Carried forward approved settlement Direction B: Ashenbrook survives the Hunter's capture event but is changed. Daren is the blacksmith/equipment contact; his personal thread concerns a missing family member and the workshop/settlement's survival.
- Recovered the Forgotten Soul exchange and memory imagery (lantern, covered carriage, escorted people, metal-container symbol). The Names Beneath remains a working discovery label pending confirmation in the authored entry.
- Recovered the qualitative Chapter 1 equipment/reward path: settlement starter weapon/equipment; wilderness meaningful upgrade; shrine memory crafting material; abandoned outpost rare upgrade material and experimental-equipment clue; optional Memory Keeper unique accessory or special crafting component; Hunter finale is story capture, not ordinary boss loot.
- Remaining blockers: exact Daren side-story title/objective/dialogue; final Forgotten Soul discovery title and XP; settlement contact/dialogue; per-mission allocation of Chapter 1's 850 XP and optional pool allocations; first equipment item identity/rarity/stats; minimal inventory/equipment persistence contract.
- **Status remains M6-001 draft pending user approval.** No M6-002 gameplay implementation is authorised. No Godot import/editor/runtime/device/release verification was performed for this documentation reconciliation.


## M6-002A — Ashenbrook scene and checkpoint foundation

- **Owner:** ChatGPT — source implementation, review, documentation and commit; Antigravity — Godot import/static/editor/runtime verification.
- **Branch:** `development/godot-4.7.2-foundation`.
- **Base SHA:** `b0a12f6cda0d90994ae04a578c64b2e04a4b5240`.
- **Status:** Source implementation committed; Godot verification pending.
- **Latest exact source HEAD to verify:** `1784692ea17faf198320f824c88b72ebfa795c46`.
- **Implementation commits:** `a4b2c283162b18ffc0a124b87be4dc05ecbe9fe7` (scene/checkpoint foundation), `1784692ea17faf198320f824c88b72ebfa795c46` (scene-boundary and test hardening).
- **Authorisation:** User instructed to start M6 work on 2026-12-05. This authorises the bounded M6-002A scene/checkpoint foundation only; it does not approve unresolved story, dialogue, XP, item or balance decisions and does not mark M6-001 fully approved.
- **Scope:** Add a single connected Ashenbrook greybox scene with the reusable player/camera/input/touch composition, entry checkpoint marker, basic settlement/woodland route geometry and collision bounds. Extend CampaignRuntime to register both the existing M2 checkpoint and Ashenbrook's stable entry checkpoint, selecting the correct initial checkpoint for a new campaign launched in either scene.
- **Exclusions:** No NPCs, dialogue, interaction/mission registry, enemies, boss, reward/item runtime, occupation selection, final art, Android export or balance tuning. Do not change the project main scene; M2 remains the default regression/startup scene.
- **Files:** `scenes/campaign/ashenbrook_slice.tscn`, `scripts/arenas/ashenbrook_slice.gd`, `scripts/campaign/campaign_runtime.gd`, `tests/m6_001_ashenbrook_scene_tests.gd`, this handoff and implementation/testing status.
- **Acceptance:** Scene resource loads and instantiates; required player/camera/input/touch nodes are wired; connected greybox ground/trail and boundary collision exist; stable Ashenbrook entry marker is registered; a new campaign launched in Ashenbrook activates and saves the Ashenbrook checkpoint; existing M2 checkpoint identity and scene remain intact; focused scene/checkpoint tests pass.
- **Verification required:** Godot 4.7.2 headless import; `--check-only` on changed/new GDScript; new M6 scene suite; all M1–M5 regression suites; editor startup and windowed Ashenbrook smoke; confirm M2 arena remains usable; clean test saves and report exact outputs.
- **Source commit:** `a4b2c283162b18ffc0a124b87be4dc05ecbe9fe7`; follow-up scene/test hardening commit recorded below. No Godot import, static, editor, runtime, device or release verification is claimed.

- **Source hardening follow-up:** corrected scene resource load-step accounting and side-boundary collider dimensions; made the focused test reset the isolated campaign bootstrap so it does not depend on autoload/main-scene ordering.


## M6-002A — Ashenbrook scene/checkpoint and perimeter collision — CLOSED (2026-12-05)

- **Verified branch / exact HEAD:** `development/godot-4.7.2-foundation` / `d4979c80a143a13cb801670b1eb148253aa141eb`.
- Source correction: `6888bbf541548e691a80dc75a8618d478a83a681`; regression assertions: `8bef97e7e83704a9cb5307c3184794713382d912`.
- Godot `4.7.2.stable.official.ed1daf0bf`, Windows Desktop, Vulkan 1.4.341 / Forward Mobile, NVIDIA GeForce RTX 3050 Laptop GPU.
- Headless import, headless editor check, three static checks, editor startup and windowed Ashenbrook smoke all PASS (exit 0).
- Automated suites: 13/13 PASS, **450/450 assertions** (M6-002A 29; M1–M5 421).
- East-perimeter physics probe: **12/12 PASS**; sampled raycasts confirmed BoundaryEast at X=23.50m from Z=-65.9m through +9.9m, covering the complete route boundary Z=-66m to +10m.
- Zero parser/type/import/runtime warnings or errors. Save/test/probe artifacts cleaned. No source edits or commits during verification; 36 generated `.gd.uid` sidecars and pre-existing export/screenshot artifacts remain local/uncommitted. `project.godot` had an empty-diff LF→CRLF notice.
- Classification: **Static-checked, Editor-verified and Runtime-verified on Windows Desktop**. Android device, Android export and release verification are not claimed.
- Detailed evidence: [M6_002A_PERIMETER_COLLISION_HANDOFF.md](M6_002A_PERIMETER_COLLISION_HANDOFF.md).

### Next task gate — M6-002B

The next implementation unit in `M6_ASHENBROOK_VERTICAL_SLICE_SPEC.md` is M6-002B (reusable interaction, dialogue presentation and mission-event bridge). The M6-001 specification remains marked draft pending user acceptance. Its unresolved content decisions remain open, including Daren's exact side-story, the main-mission settlement speaker/dialogue, XP allocations, equipment identity/stats and inventory persistence. M6-002B may implement reusable infrastructure only after the user accepts the specification boundary; it must not invent or author those unresolved content decisions.


## M6-002B — Interaction and mission-event bridge

- **Owner:** ChatGPT — source implementation, review, tests, documentation and commits; Antigravity — Godot import/static/editor/runtime verification.
- **Branch:** `development/godot-4.7.2-foundation`.
- **Approved baseline:** User approved M6-001 as the implementation baseline on 2026-12-05. This authorises the bounded M6-002 sequence only; unresolved content decisions remain blocked.
- **Status:** Increment 1 verified PASS on Windows Desktop; remaining interaction/UI increments are next.
- **Base SHA:** `1bdfaea0919698ab92df12c52d2e104cfcb58f2d`.
- **Delivered in first increment:** Stable mission-event ID deduplication, persistent event ledger in mission state, save-failure rollback, backward-compatible restoration for existing mission saves, and focused tests.
- **Source commit:** `6b59a045834c7f98061907aa00482d26e27536ba`; repository-tree preservation correction: `7af6538d2d1be3873a84e370020ab852cb3c8bf8`.
- **Still in M6-002B:** Player proximity interaction detector/input contract, touch interaction control, reusable dialogue presentation component, and runtime wiring from interaction signals into the mission event bridge. Dialogue strings and authored NPC/mission resources remain blocked until approved content is recovered.
- **Explicitly blocked:** Daren's exact side-story title/objectives/dialogue; main-mission settlement speaker and final dialogue; XP allocations; guaranteed equipment identity/stats; inventory/equipment persistence contract; discovery title/XP; final Android minimum-tier hardware and performance budgets.
- **Files in first increment:** `scripts/missions/mission_manager.gd`, `tests/m6_002b_mission_event_tests.gd`, `docs/M6_002B_INTERACTION_EVENT_HANDOFF.md`, `docs/ACTIVE_TASK.md`.
- **Verification:** Antigravity must run Godot 4.7.2 import, static checks, focused M6-002B test, M1–M6-002A regression suites, editor startup and windowed Ashenbrook smoke. No Godot/device/release verification is claimed by ChatGPT.


## Increment 1 verification — PASS (Windows Desktop, 2026-12-05)

- Verified branch/HEAD: `development/godot-4.7.2-foundation` / `0f9f214239ff25726bc464892f8aa4f062ffd276`.
- Godot `4.7.2.stable.official.ed1daf0bf`; Windows Desktop; Vulkan 1.4.341 / Forward Mobile; NVIDIA GeForce RTX 3050 Laptop GPU.
- Headless import, both M6-002B static checks, editor startup and all 14 automated suites passed (exit 0).
- Automated total: **466 passed / 0 failed**. M6-002B focused suite: 16/16.
- Legacy schema-v1 save compatibility and failed-autosave rollback probe: **12 passed / 0 failed**.
- Zero parser, type, import or runtime warnings/errors.
- No source modifications or commits during verification. Local generated `.gd.uid` files and pre-existing export/screenshot artifacts remain untracked; `project.godot` has an empty-diff LF→CRLF status notice.
- Classification: Increment 1 is Static-checked, Editor-verified and Runtime-verified on Windows Desktop. Android device verification and release verification were not performed.
- Full M6-002B remains open for proximity interaction, touch/keyboard/gamepad input, reusable dialogue presentation and runtime event wiring.


## M6-002B — Increment 2: proximity interaction, shared input and dialogue presentation

- **Owner:** ChatGPT source implementation/tests/docs; Antigravity Godot verification.
- **Branch:** `development/godot-4.7.2-foundation`.
- **Base HEAD:** `721bd09018de1d05943eeafa1baa50d399409548`.
- **Scope delivered:** reusable stable-ID `Interactable` component; player proximity/facing selector; keyboard/gamepad/touch interaction input; touch-screen INTERACT control; reusable dialogue/prompt presenter; Ashenbrook scene wiring; CampaignRuntime bridge to `MissionManager.record_objective_event_once`; focused interaction tests.
- **Content boundary:** no NPC identities, dialogue strings, mission resources, XP, item stats or blocked side-story content were invented. Dialogue presentation accepts authored line arrays; current Ashenbrook scene intentionally has no authored interactable NPCs until content decisions are resolved.
- **Changed files:** `scripts/interactions/interactable.gd`, `scripts/interactions/player_interaction_controller.gd`, `scripts/input/player_input_adapter.gd`, `scripts/ui/touch_controls.gd`, `scripts/ui/dialogue_presenter.gd`, `scenes/ui/dialogue_presenter.tscn`, `scenes/player/player.tscn`, `scenes/campaign/ashenbrook_slice.tscn`, `scripts/campaign/campaign_runtime.gd`, `tests/m6_002b_interaction_tests.gd`.
- **Acceptance:** stable IDs required for activation; nearest target within tunable range and facing tolerance; E / gamepad X / touch share one edge-triggered action; dialogue can advance/close via shared input or presenter button; successful activation emits stable event metadata and CampaignRuntime submits it through the persistent idempotent mission-event API; no content or reward assumptions are added.
- **Status:** source prepared and committed; Godot import/static/editor/runtime verification pending Antigravity. No Godot verification is claimed by ChatGPT.
- **Required verification:** Godot 4.7.2 headless import; `--check-only` on all changed/new GDScript; focused `tests/m6_002b_interaction_tests.gd` and existing `tests/m6_002b_mission_event_tests.gd`; all M1–M6-002A regressions; editor startup; Ashenbrook windowed smoke; inspect touch interaction button placement in desktop preview and Android landscape safe area. Report exact HEAD, assertions, warnings/errors and working-tree state.
- **Known limitation:** source-level review only until Antigravity runs Godot. The UI and interaction systems are reusable infrastructure; actual NPC placement/dialogue remains a later content task.

- **Latest exact source HEAD:** `b9d6fd33ac409dc13fb7d3a93e1b76114e85e00c` (main Increment 2 implementation: `e1b9915eccb02def7fef8fc3f27cd6b3bc82aa25`; touch-layout/stable-ID correction: `b9d6fd33ac409dc13fb7d3a93e1b76114e85e00c`).


## M6-002B Increment 2 — VERIFIED PASS (Windows Desktop, 2026-12-05)

- Verified branch/HEAD: development/godot-4.7.2-foundation / e5619ad9250e52afc211152a70cd1c97ed5efac5.
- Environment: Godot 4.7.2.stable.official.ed1daf0bf; Windows Desktop; Vulkan 1.4.341 / Forward Mobile; NVIDIA GeForce RTX 3050 Laptop GPU.
- Headless import, headless editor check, all 7 static checks, editor startup, desktop and --touch-ui Ashenbrook windowed smoke runs all PASS (exit 0).
- Automated regression: 15/15 suites, 477 passed / 0 failed. Focused M6-002B interaction and mission-event suites: 11/11 and 16/16.
- Landscape runtime probe: 17/17 PASS. Verified INTERACT placement at 1280x720 without overlap; keyboard E, gamepad X and touch each trigger once per press; dialogue advances and closes; stable mission events commit once and duplicate events remain idempotent.
- Zero parser/type/import/runtime warnings or errors.
- No source edits or commits during verification. project.godot had an empty-diff LF-to-CRLF notice; 41 generated .gd.uid sidecars and pre-existing export/screenshot artifacts remain local/untracked. Test/probe/smoke save files were cleaned.
- Classification: Static-checked, Editor-verified and Runtime-verified on Windows Desktop. Android physical-device, Android export and release verification are not claimed.
- Non-blocking polish notes: hardware Input.is_action_just_pressed is frame-wide (currently one interaction-controller consumer); prompt text displays [E] independent of active input device. Track for later UI polish; no increment reopening required.


## M6-002C — Hollow Crawler and Gloom Hound encounter variants

- Owner: ChatGPT source/tests/docs; Antigravity Godot verification.
- Base HEAD: e5619ad9250e52afc211152a70cd1c97ed5efac5.
- Scope: EnemyController gains an opt-in committed-lunge attack style while preserving default melee behaviour; add distinct Hollow Crawler and Gloom Hound inherited greybox scenes; add directional Hound runway telegraph; add stable one-shot defeat-event signal and CampaignRuntime forwarding to MissionManager.
- Balance boundary: scene values are provisional greybox test defaults only, not approved final Chapter 1 health/damage/speed/cooldown values. No reward, XP, drops, authored mission, or story content is added.
- Acceptance: Crawler remains a single close-range melee attacker; Hound has faster pursuit and one committed telegraphed lunge; each attack resolves once; both recover; defeat disables the enemy and emits at most one stable DEFEAT_ENEMY event when authored IDs are present; CampaignRuntime forwards defeat events through persistent event deduplication.
- Verification required: Godot 4.7.2 import, static checks on all changed/new GDScript, focused tests/m6_003_ashenbrook_enemy_tests.gd, all M1–M6-002B suites, editor startup, Ashenbrook smoke, and runtime probe for Hound lunge collision/dodge counterplay and stable defeat event. Report warnings/errors and working-tree cleanup.


## M6-002D — Hollow Stag mini-boss source implementation (2026-12-05)

- **Base HEAD:** `e6467c0b11c567f2e2be8e028b889b7747816ace`.
- **Scope:** add an inherited Hollow Stag greybox scene and dedicated controller for the approved four-move deterministic pattern: Antler Rush, Ground Rend, Branch Sweep and Predator's Circle.
- **Implementation:** INTRO/IDLE → TELEGRAPH → ATTACK → RECOVERY → REPOSITION loop; one active shape/mesh telegraph at a time; collision-aware CharacterBody3D rush movement; distinct box/sphere attack queries; dodge protected-window handling and existing shared outgoing-damage reduction rules; exactly-once defeat event via inherited EnemyController/CampaignRuntime bridge.
- **Balance boundary:** 240 health, 12 damage, 2.8 chase speed, 0.9-second telegraph and 1.1-second recovery are provisional greybox test defaults only. Hitbox dimensions, sequence, cooldown/recovery and damage require Godot playtesting. No immunity values, phase thresholds, rewards, XP, loot or mission content were added.
- **Files:** `scripts/enemies/hollow_stag.gd`, `scenes/enemies/hollow_stag.tscn`, `tests/m6_004_hollow_stag_tests.gd`, and the M6-002D handoff/status/testing docs.
- **Verification required:** Godot 4.7.2 headless import/editor check; `--check-only` on the new controller and focused suite; run the focused M6-002D suite and every existing M1–M6-002C suite; editor startup; Ashenbrook smoke; runtime probes for charge collision, lateral dodge, each move's distinct telegraph/hit zone, one hit per move, recovery punish window, exactly-once defeat forwarding, and checkpoint recovery while an encounter instance is active.
- **Checkpoint boundary:** the Stag is not inserted into the production Ashenbrook route because the approved specification does not yet locate/author the encounter placement. Test checkpoint recovery by spawning the Stag into the active Ashenbrook scene, dying during its encounter, confirming checkpoint reload, and confirming the transient encounter instance is cleared. Do not claim this probe passed until Antigravity runs it.
- **Status:** source committed; Godot verification pending Antigravity. No Android device/export/release verification is claimed.


### M6-002D corrective implementation — Antigravity failures addressed (2026-12-05)

- **Corrective base HEAD:** `8ae17db60c39b28a9a92841ecab39f6e53021d94`.
- Focused suite now waits two physics frames after assigning physics-body transforms before running shape queries. Directional tell coverage includes a +X orientation and target movement during TELEGRAPH.
- Telegraph meshes are top-level Node3D children with global yaw derived from the locked attack direction. TELEGRAPH no longer rotates the Stag toward a moving target after the warning has been positioned.
- Hollow Stag is explicitly grouped as `checkpoint_transients`. Same-scene checkpoint recovery removes only marked transient nodes under the active scene before applying the checkpoint transform.
- M5-002 checkpoint suite now includes a same-scene transient-node cleanup assertion (expected 27 assertions).
- **Status:** corrective source committed; M6-002D remains OPEN pending Antigravity rerun of all 17 suites, M5-002 checkpoint regression and natural-physics runtime probe.
