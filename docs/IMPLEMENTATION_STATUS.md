# Implementation Status
Updated: 2026-12-04

## Current state
M2-001 — Combat and Enemies is complete for its current prototype scope, including Android debug-device smoke verification. M3-001 and M3-002 are complete for their current Windows desktop prototype scopes; M3-002 passed 70/70 tests, M3-001 31/31, M2 17/17, M1 51/51, the Shadow Step wall-height probe 13/13, editor/arena smoke checks and the external M1/M2 probe 17/17. M3-002 Android device verification and release/Gradle AAB verification remain incomplete. M4-001 — Progression and Equipment Design Audit has started; no M4 gameplay implementation is approved or committed.

## Current state
M0–M3 foundations are complete for their documented prototype scopes. M4-001A XP progression and M4-001B occupation mastery are implemented and desktop-verified as recorded below. M5-001 mission/checkpoint/save source is committed on the active branch; Godot verification and world-level death/respawn integration remain pending.

## Verification vocabulary
Designed; Implemented; Static-checked; Editor-verified; Runtime-verified; Device-verified; Release-verified. See [PROJECT_RULES.md](PROJECT_RULES.md). Never promote a test to a higher verification level without evidence.

## Completed
### M0-001 — Project foundation (including explicit orientation follow-up)
- Initial completion commit: [`e9b235536b79`](https://github.com/sundar1236/DarkSummoner/commit/e9b235536b79507800e7900ed8b7cc86e2b2565b); follow-up commit [`ef0a06624bdd`](https://github.com/sundar1236/DarkSummoner/commit/ef0a06624bdd3eac30c1695408fc4cac4d1f6b36).
- Godot `4.7.2.stable.official.ed1daf0bf` headless import, static check, editor startup, and `scenes/m0_test_3d.tscn` runtime verification all passed with `window/handheld/orientation=0` explicitly persisted under `[display]` and `renderer/rendering_method="mobile"`.
- Android SDK/JDK/NDK/build-tools and templates inspected; blockers recorded in [TESTING_AND_VERIFICATION.md](TESTING_AND_VERIFICATION.md).

### M1-001 — Player, camera, movement and input foundation
- **project.godot:** Added InputMap actions (`move_left`, `move_right`, `move_up`, `move_down`, `dodge` for WASD/Arrows/Space and Gamepad Left Stick/South Button), 3D physics layers (`Environment`, `Player`), and `run/main_scene="res://scenes/arenas/m1_test_arena.tscn"`.
- **Input adapter (`scripts/input/player_input_adapter.gd`):** Centralized normalized vector & edge-triggered dodge input across keyboard, gamepad, and virtual touch controls (`SOURCE_KEYBOARD`, `SOURCE_GAMEPAD`, `SOURCE_TOUCH`, `SOURCE_NONE`).
- **Dodge state machine (`scripts/player/dodge_controller.gd`):** Isolated `READY`/`DODGING`/`COOLDOWN` state machine with `2.5m` travel, `0.30s` duration, `2.0s` cooldown, and `0.18s` protected-window timer and signals (no combat/damage system).
- **Player controller (`scripts/player/player_controller.gd`, `scenes/player/player.tscn`):** Reusable `CharacterBody3D` greybox capsule controller with full 360-degree camera-relative movement (`5.0 m/s`), acceleration/deceleration, gravity/slope handling, facing rotation, and collision-safe dodge.
- **Follow camera (`scripts/camera/follow_camera.gd`, `scenes/camera/follow_camera.tscn`):** Fixed-yaw (`0°`) angled top-down camera (`52.5°` pitch, `0.16s` exponential smoothing) with sphere-cast anti-clipping occlusion pull-in.
- **Touch UI & Debug HUD (`scripts/ui/touch_controls.gd`, `scenes/ui/touch_controls.tscn`, `scripts/ui/m1_debug_overlay.gd`, `scenes/ui/m1_debug_overlay.tscn`):** Safe-area-aware landscape virtual joystick + dodge button (visible on Android / preview mode, hidden on desktop by default) and toggleable debug readout (`F3`, `F2` for desktop touch preview).
- **Greybox arena & tests (`scenes/arenas/m1_test_arena.tscn`, `scripts/arenas/m1_test_arena.gd`, `tests/m1_foundation_tests.gd`):** Flat floor, perimeter walls, obstacles, `TallOcclusionWall`, `WestRamp` + `ElevatedPlatform`, and 51 automated assertions passing both headless and windowed (`Vulkan 1.2.142 - Forward Mobile`).

## Not verified / known blockers
- A repository-pulled Android debug export has now passed after persisting `textures/vram_compression/import_etc2_astc=true`, using a temporary local `export_presets.cfg` that was deleted after export. A committed export preset is not required for the recorded successful workflow.
- Gradle APK/AAB release export, release-keystore signing, and target API 36 store validation remain unverified (`Release-verified` = No).
- Local Gradle toolchain blockers reported by Antigravity: Android Studio JBR 25.0.3 vs required Java 17; Build Tools `36.1.0` and NDK `29.0.14206865` are not installed.
- Physical gamepad hardware has not been tested directly (verified via simulated `InputEventJoypadMotion` events).
- Windows/iOS export templates and builds remain unverified.
- M3-001 and M3-002 are complete for their current Windows desktop prototype scopes. M4-001A XP/level progression is implemented and Godot-verified; M4 mastery effects, Soul Legacy runtime, equipment/economy runtime and M5 missions/save remain outstanding.

## Current milestone state
M2-001 — Combat and Enemies is complete for the current prototype scope, including Android debug export and physical-device smoke verification. M3-001 and M3-002 are complete for their current Windows desktop prototype scopes; M3-002 Android device and release verification remain unverified.

## Ownership
- ChatGPT: primary source implementation, source review, architecture decisions, repository documentation and commits/pushes where supported.
- Antigravity: Godot 4.7.2 import/static/editor/runtime verification, desktop/mobile builds, physical-device and release/export checks where available. Antigravity may implement only tasks requiring its local capabilities or when explicitly delegated.
- ChatGPT reviews Antigravity's evidence, applies source corrections where possible and sends it for retesting.

M2-001 source implementation and desktop/device verification evidence are recorded below. The ETC2/ASTC setting and repository-revision debug export retest are complete; Gradle AAB/release signing and store verification remain pending. See ACTIVE_TASK.md and TESTING_AND_VERIFICATION.md.


## M2-001 — Combat and Enemies (source implementation)
- Shared DamagePacket and HealthComponent contracts are implemented.
- Player scene now includes 100 HP and an automatic combat component; player death stops movement and disables further combat.
- Target acquisition selects the nearest living enemy in range with environment line-of-sight filtering and deterministic name tie-break; the temporary basic strike deals 10 Physical damage within 2.0 m at a provisional 0.8 s cooldown.
- Greybox melee enemy uses 60 HP, 3.2 m/s chase, 9.0 m detection, 1.8 m attack range, 0.75 s telegraph, one discrete 10-damage strike and 0.8 s recovery. Enemy telegraph is a visible primitive ring.
- Enemy/player groups and collision layers: layer 1 Environment, layer 2 Player, layer 4 Enemy; enemy mask 3 (Environment + Player), player mask remains Environment only.
- Added a dedicated M2 arena with two enemies, touch controls and combat debug HUD; M1 arena remains available for regression. M2 arena is configured as startup scene.
- Added M2 health-contract and scene-composition tests. Antigravity's external read-only combat behaviour probe also passed 17/17 assertions; see TESTING_AND_VERIFICATION.md.
- No third-party assets, final art, occupation abilities, loot or progression were added.
- **Verification status:** M2 automated suite PASS (`17/17`), M1 regression PASS (`51/51`), external combat behaviour probe PASS (`17/17`), Windows editor/runtime checks PASS, and Android device verification PASS on physical `vivo I2202` (Android 14 / API 34). Latest Android export re-verification is recorded against `bc6605579cc57578383ea0e7f96daeaa0a6c48a1`: headless import PASS (exit 0), debug export PASS (exit 0), APK install/launch PASS, zero runtime errors/crashes reported. Release/Gradle AAB and store verification remain pending.


## M2 Android export configuration follow-up (2026-12-04)
- Persisted `textures/vram_compression/import_etc2_astc=true` under `[rendering]` in `project.godot` based on Antigravity's observed clean-repository Android export blocker.
- **Device-verified:** Antigravity reports the prebuilt debug APK ran on a physical `vivo I2202`, Android 14 / API 34. This verification applies to the reported APK and tested runtime behaviours only; the APK was exported using temporary local settings that were reverted after testing.
- **Pending:** Repeat headless import and clean-repository Android debug export after pulling this source change. A local export preset may still be required; no preset or signing material is committed.
- **Release-verified: No.** Gradle AAB/release signing and store validation remain blocked by JDK 17 vs Studio JBR 25, missing Android Build Tools `36.1.0`, missing NDK `29.0.14206865`, and no release keystore.
- Placeholder app icon deferred; no production branding asset has been approved for this purpose.


## M3-001 — Occupation Selection and Ability Runtime Foundation
- Added three data resources for Soul Binder, Shadow Assassin and Shadow Mage, each with the three approved mastery branch labels.
- Added `OccupationController`: selection is explicitly unlocked by the Chapter 2 flow, can be made once, and cannot be switched during the campaign. Save persistence and chapter progression are not part of this task.
- Added `AbilityDefinition` and `AbilityController`: four slots (three active and one ultimate), atomic loadout validation, per-slot cooldowns, configurable energy capacity/current energy, and activation request signal. The controller does not invent or apply occupation-specific effects.
- Wired both controllers into the reusable Player scene without changing M2 auto-basic-attacks or dodge behaviour.
- Added `tests/m3_occupation_tests.gd` for occupation availability/locking, mastery branch structure, loadout validation, cooldown, energy, dodge and death gating.
- **Status:** Implemented, source-reviewed, Static-checked, Editor-verified and Runtime-verified on Windows desktop. Antigravity confirmed headless import, all five M3 static checks, M1 51/51, M2 17/17, M3 31/31, editor startup, windowed M2 arena smoke run and external M2 behaviour probe 17/17; all commands exited 0 with no parser/runtime warnings or errors. No M3 Android device or release verification is claimed.
- **Design boundary:** Individual skill names/effects, exclusive innate talent final names, mastery node effects, energy generation, balance, and touch ability UI remain unapproved/open. Implement only after their designs are approved.


### M3-001 verification closeout (2026-12-04)
- Verified exact commit: f0c1ee468ca1bee5272927f2d4285d3c4a601c3e on development/godot-4.7.2-foundation.
- Godot 4.7.2.stable.official.ed1daf0bf, Windows 10.0.26300, NVIDIA GeForce GT 710, Vulkan 1.2.142 / Forward Mobile.
- Headless import PASS (exit 0); five M3 script static checks PASS (all exit 0, no parser warnings/errors); editor startup PASS (exit 0); windowed M2 arena smoke PASS (exit 0).
- Automated suites: M1 51 passed / 0 failed; M2 17 passed / 0 failed; M3 31 passed / 0 failed. All exit 0.
- External read-only M2 behaviour probe: 17 passed / 0 failed, exit 0. Confirmed movement, nearest-target automatic attacks, enemy telegraph/state progression, dodge protected-window damage rejection, target switching and death handling.
- Antigravity reports no source changes and no commits. Local generated .gd.uid sidecars are not committed; project.godot CRLF notice had empty diff.
- M3-001 status: Complete — Static-checked, Editor-verified, Runtime-verified (Windows desktop). Android Device-verified = No for M3; Release-verified = No.
- Next design task: M3-002 occupation-specific ability kits. Skill effects, mastery effects, energy-generation rules and final balance still require approval.


## M3-002 — Occupation kits and mastery ledger
- Implemented: three occupation-specific four-slot loadouts; provisional ability cooldown/energy/damage/range data; +8 provisional ultimate energy on successful automatic basic hits; single/line/area damage delivery through HealthComponent; collision-ray-limited Shadow Step; sequential 36-node mastery ledger with 1/2/2/4 costs.
- Static/editor/runtime verification: pending Antigravity. No Godot pass is claimed by ChatGPT.
- Not implemented: full spirit summons/AI, real guard/barrier absorption, enemy restraint/slow/interrupt AI, decoys/counters, vulnerability/debuff/critical logic, mastery stat modifiers, touch UI, save persistence, campaign UI, final tuning, art/VFX/SFX, Android M3-002 device test or release validation.
- Prototype values: 100 ultimate energy; +8 per successful basic hit. See M3_OCCUPATIONS_ABILITIES_SPEC.md for per-ability values.


## M3-002 corrective source status (2026-12-04)

- Initial Antigravity verification failed because `occupation_ability_runtime.gd` did not parse; M3-002 runtime behaviours were therefore not verified. M1 (51/51), M2 (17/17) and M3-001 (31/31) assertions passed but emitted the runtime parse error when loading the player scene, so they are regression-suite evidence only, not a clean integration pass.
- Corrected the three occupation kit dictionaries to use quoted String keys.
- Hardened the M3-002 test runner against a missing `OccupationAbilityRuntime` node so the test reports failure and exits instead of hanging.
- Expanded M3-002 assertions to check initial zero energy, energy gain from successful basic-hit signals, and occupation ability damage reaching enemy health.
- Source commits: `d74e1ac6adc6fdb0952afcfea4e08c64a91c5ebb`, `0bf6c79e5eaceabdb8070ea981fdaae44455b96e`.
- **Verification status remains pending** until Antigravity reruns the corrected revision. Shadow Step collision is still a required manual physics probe; guard/barrier/control abilities remain extension hooks, not complete gameplay effects.


### Follow-up correction
- Review of the initial patch caught a malformed `id` dictionary entry after key quoting. All 12 kit entries now explicitly use `"id":` in commit `91b0d436b0d36dda3a7f6043f729ec999be39ee1`.
- Latest source revision for Antigravity retest: `91b0d436b0d36dda3a7f6043f729ec999be39ee1`. No Godot verification is claimed.


## M3-002 verification round 2 and fixes (2026-12-04)

- Antigravity verified commit `730870d7d09411e007ff4a0264959c21a6e8875b`. Import and all three static checks passed with zero parser/type warnings.
- M3-002 automated suite: 67 passed / 3 failed. The three failures shared one fixture defect: the synthetic HealthComponent child was not named, but the runtime resolves it by the node name `HealthComponent`.
- M3-001 31/31, M2 17/17, M1 51/51, external M1/M2 probe 17/17 and Shadow Step collision/cooldown/energy probe 12/12 passed. Editor startup and M2 arena smoke also exited 0 with no parser/runtime errors.
- Fixed the test fixture child name in `1934d8ce0e5f29bde63f52aa087b355c721f8941`.
- Fixed Shadow Step wall-hit destination to retain the actor's current vertical coordinate in `b0dab17a686b574f0b3a9fb466c4f85de8533d6c`.
- **Status: source corrected; M3-002 acceptance pending retest on latest revision.** Do not mark complete based on the prior 67/3 run.


### M3-002 verification closeout (2026-12-04)
- **Complete for desktop prototype scope** on verified HEAD `cf9ee235a63212b5716ac27a633de01eefa695a1` (before documentation-only closeout commits). Source fixes included: test fixture HealthComponent naming and Shadow Step Y preservation.
- Godot 4.7.2.stable.official.ed1daf0bf / Windows 10.0.26300 / GeForce GT 710 / Vulkan 1.2.142 Forward Mobile.
- Headless import and M3-002 static checks: PASS, exit 0, zero warnings/errors.
- Suites: M3-002 70/70, M3-001 31/31, M2 17/17, M1 51/51; all zero failures, exit 0.
- Shadow Step wall/height/energy/cooldown and real-enemy damage probe: 13/13, exit 0; player Y preserved at 0.000 and movement stopped before wall.
- Editor startup and windowed M2 arena smoke: PASS, exit 0, zero warnings/errors. External M1/M2 behaviour probe: 17/17, exit 0.
- Antigravity made no source modifications and committed nothing during verification. Fourteen generated local `.gd.uid` sidecars remain untracked and are not part of the source change.
- **Classification:** Static-checked, Editor-verified, Runtime-verified (Windows desktop). M3-002 Android Device-verified = No; Release-verified = No. Android export/device and Gradle AAB/release signing were not rerun for this milestone.
- Still outside scope: full summons/AI, real barrier/guard effects, enemy control AI, decoys/counters, mastery stat modifiers, touch UI, persistence, final balance and final presentation assets.


## M4-001 — Progression and Equipment Design Audit
- **Status: Complete — Draft 0.2 approved by user on 2026-12-04.** See [M4_PROGRESSION_EQUIPMENT_SPEC.md](M4_PROGRESSION_EQUIPMENT_SPEC.md).
- Approved: full XP threshold curve; exact Level 24/29 milestone arithmetic; chapter and optional XP budgets; one skill point per level-up; mastery point progression/respec rules; Soul Legacy proposal; Weapon/Armour/Focus/Relic slots; inventory/rarity/upgrade proposal; Ashen Marks/Echo Dust; guaranteed story equipment path and anti-grinding guardrails.
- Remaining detailed design work: 36 mastery-node effects, final item catalogue/base stats, exact vendor prices and full campaign currency/material totals.

## M4-001B — Occupation Mastery Effects
- **Status: Approved design; baseline ability-state source implemented in d6ca5587e372defce8d681e5f682ca7e6a878701 with boss-taunt correction bdd8ec679f48991e76aed82656d96d1907ddd98b; Godot verification pending. Mastery modifiers are not yet implemented.**
- Approved matrix: `docs/M4_MASTERY_EFFECT_MATRIX.md` (36 nodes across all three occupations and nine branches).
- Approved global rules: +30% mastery damage cap per ability; 20% total cooldown-efficiency cap; 15% mastery energy-cost reduction cap; 35% combined player incoming-damage-reduction cap; separate 35% enemy outgoing-damage-reduction cap; 50% total combat critical chance with equipment contribution capped at 35%; finite non-stacking ward/barrier pools; boss-control resistance.
- Baseline source slice: AbilityStateRuntime; finite barriers; Guardian pulse; Binding Chains damage/root; mark state; decoy lifecycle/target priority; critical chance caps; Shadow Step return-window and collision-safe return primitive. Decoy/return/slow/pull activation remains gated by its corresponding mastery node. See docs/M4_001B_BASELINE_IMPLEMENTATION.md.
- Implementation is sequenced as a complete baseline-behaviour slice followed by complete mastery-effect integration. No node effects are currently implemented or enabled. Godot verification remains pending.

## M4-001A — XP and Level-Up Contract
## M4-001A — XP and Level-Up Contract
- **Status: Complete — implementation and Windows desktop Godot verification accepted (2026-12-04).**
- Implementation commit: `d0380f6df96aa2e54be7b53b6713e0373912a728`.
- Added `scripts/progression/character_progression.gd` with the approved 29 XP thresholds, cumulative Level 1–30 progression, unique first-clear source claims, overflow handling and Level 30 cap; attached `CharacterProgression` to the player scene.
- Connected each level gained to `OccupationAbilityRuntime.grant_skill_points()`. Points earned before Chapter 2 occupation selection are preserved.
- Added `tests/m4_001a_progression_tests.gd`; Antigravity reports 38 passed / 0 failed.
- Verification: headless import and all three changed-script static checks passed; M3-002 70/70, M3-001 31/31, M2 17/17 and M1 51/51 regression suites passed; editor startup and windowed M2 arena smoke passed. Exact evidence is recorded in `TESTING_AND_VERIFICATION.md`.
- Scope exclusions remain: mission-specific allocation, persistence (M5), UI, mastery-node effects, Soul Legacy runtime, equipment/inventory and economy runtime.
- Platform boundary: Windows desktop static/editor/runtime verified. Android device/export and release verification were not rerun for M4-001A.


### M4-001B baseline verification status

**Desktop verification passed** at 982c331c7284c3cfb8938fb3b0ab2550e7c6b4e7: headless import; seven static checks; six suites (239/239); runtime probe (24/24); editor startup; M2 arena smoke. One non-fatal test fixture transform warning is being removed with a test-only correction. Android and release verification are not claimed.


### M4-001B baseline ability-state closeout — 2026-12-04

- **Baseline status: Complete for the verified Windows desktop prototype scope.** Final exact-HEAD rerun on `18f309f54b713500f916fac622d463945fcad3a9`: M4-001B suite 32/32, exit 0, zero warnings/errors. No Antigravity source edits.
- The previously reported SceneTree transform warning is resolved in the committed test fixture by setting local position before `add_child()`.
- This closeout does not claim mastery modifiers implemented, Android device verification or release verification.
- **Next:** M4-001B full 36-node mastery integration. Remaining baseline gaps identified during source audit must be completed before enabling mastery bonuses: Guardian Manifest ward lifecycle; baseline Binding Chains slow/pull/control expiry; marked-target damage and critical integration; collision-safe post-step/return and decoy effects. Then implement and test all approved node effects and global caps.


### M4-001B mastery integration — in progress

- M4-001B unmastered ability-state baseline is formally closed on `18f309f54b713500f916fac622d463945fcad3a9` (32/32, exit 0, zero warnings/errors). Documentation closeout is committed in `dede514efc790656a75b2984da7c556b6ee2093b`.
- Shared combat-rule foundation and all 36 occupation node effects are implemented in source across the commits listed in `docs/M4_MASTERY_IMPLEMENTATION_HANDOFF.md`.
- Targeted suites now exist for shared combat rules and each occupation. No Godot import, static, editor, runtime, device or release verification has yet been run on this integration.
- A design-authority conflict remains: approved matrix Section 8 says Shadow Decoy, Phantom Return and Binding Chains slow/pull are baseline behaviours, while their node descriptions make them mastery effects. Resolve this before declaring the feature complete.


### M4 Soul Binder mastery integration — in progress

- Superseded by the source implementation summary below; Godot verification is pending.


### M4 Soul Binder mastery source — implemented, verification pending

- Soul Binder node effect wiring is implemented in source for all 12 nodes. This includes ability modifiers, heal/empowerment procs, Guardian Manifest ward/mitigation lifecycle, cost reduction, Resonance Burst and ultimate energy return.
- New targeted suite: `tests/m4_soul_binder_mastery_tests.gd`. It has not yet been executed in Godot.
- This does not close M4-001B: one design clarification and Antigravity verification remain outstanding.


### M4 Shadow Assassin mastery source — implemented, verification pending

- All 12 Shadow Assassin node effects are now wired in source alongside the completed Soul Binder node effects. Basic attacks consume Veil Counter and apply marked-target damage/critical modifiers; enemy attacks respect decoy field and Dread mitigation.
- New targeted suite: `tests/m4_shadow_assassin_mastery_tests.gd`. No Godot execution has been performed.
- Shadow Mage source implementation is committed; full regression verification remains outstanding.


### M4 Shadow Mage mastery source — implemented, verification pending

- All 12 Shadow Mage node effects are wired in source alongside Soul Binder and Shadow Assassin. This includes the ranged spell pierce/splash effects, barrier and retaliation effects, and Binding Chains control enhancements.
- New targeted suite: `tests/m4_shadow_mage_mastery_tests.gd`. It has not been run in Godot.
- All 36 nodes are now represented in source; this remains **unverified** and is not a milestone closeout. Full regression, editor/runtime and behaviour-probe evidence are still required.


### M4-001B full mastery integration — CLOSED (2026-12-04)

- Exact verified branch/HEAD: `development/godot-4.7.2-foundation` / `80021003c853321fdb3a9caa89a69d23a05230d9`.
- Godot 4.7.2.stable.official.ed1daf0bf on Windows 10.0.26300; NVIDIA GeForce GT 710; Vulkan 1.2.142 / Forward Mobile.
- Headless import PASS; static checks 13/13; zero parser/type warnings.
- Mastery suites 114/114; regression suites 239/239; combined 353/353 assertions passed.
- Editor startup and windowed M2 arena smoke PASS; focused mastery runtime probe 69/69 PASS; zero warnings/errors.
- Classification: **Static-checked, Editor-verified, Runtime-verified (Windows desktop)**.
- Android physical-device and release/export verification are not claimed for M4-001B. Generated local `.gd.uid` files remain uncommitted.
- Full verification evidence: `docs/M4_MASTERY_IMPLEMENTATION_HANDOFF.md`.


## M5-001 — Mission, Checkpoint and Campaign Save Foundation (design pending approval)

- M4-001B full occupation mastery integration is closed for its Windows desktop verification scope: 353/353 automated assertions and a 69/69 focused runtime probe passed on the exact reported verification HEAD. Android device and release/export verification remain unclaimed.
- The next roadmap milestone is M5 — Missions/Save. Draft task contract: [M5_MISSIONS_SAVE_SPEC.md](M5_MISSIONS_SAVE_SPEC.md).
- The draft defines mission registry/lifecycle, event-driven objectives, first-clear XP transactions, checkpoint activation and versioned local save/load with atomic writes.
- **No M5 gameplay source has been changed.** Five player-facing decisions remain open: save slot count, active-mission resume policy, checkpoint health restoration, death/objective reset behaviour, and manual-save availability. Implementation begins only after user approval.


## M5-001 source handoff — 2026-12-04

- Source commit: `a1a8ad5118cd0b25801c9befd599c1601a31f4bf`.
- New scripts: `mission_objective_definition.gd`, `mission_definition.gd`, `mission_manager.gd`, `checkpoint_definition.gd`, `checkpoint_manager.gd`, `save_manager.gd`.
- Updated persistence contracts: `character_progression.gd`, `occupation_controller.gd`, `occupation_ability_runtime.gd`.
- Test suite: `tests/m5_001_missions_save_tests.gd`.
- User-approved defaults: single autosave slot; checkpoint resume; full health on recovery; preserve objectives after death; autosave only.
- **Verification status:** source committed; Godot 4.7.2 import, parser/static checks, M5 and M1–M4 suites, editor startup and runtime smoke are pending Antigravity. Android/device and release verification are not claimed.
- **Integration not yet complete:** the future world/player layer must invoke the stored checkpoint spawn transform, restore full health and route death to checkpoint while retaining saved objective state.


### M5-001 source corrective notes

- Latest source HEAD: `11b30df2c7f631ccac0adccfc139b3c05dd6baa2`.
- Reward rollback now restores both progression XP/claim ledger and mastery points. Checkpoint activation requires a registered spawn marker. Save loading retries the backup when the primary save is malformed or fails payload validation.
- Godot verification remains pending; no static/editor/runtime/device/release status is inferred.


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

- **Verified HEAD:** 6f6bce5e46686dce6c440204bdf67dac99d54a5d on development/godot-4.7.2-foundation.
- Windows Desktop verification: headless import, 7/7 static checks, editor startup and windowed M2 smoke all passed (exit 0).
- Twelve automated suites passed **421/421**; focused read-only runtime probe passed **44/44**.
- Runtime acceptance includes same-scene and cross-scene lethal damage recovery, full health/checkpoint transform/dodge reset, active mission objective retention, XP and claim-ledger persistence, selected occupation, mastery points/unlocked nodes, pre-free snapshot timing, autosave suppression, and pending snapshot success/failure semantics.
- Classification: Static-checked, Editor-verified and Runtime-verified on Windows Desktop.
- Android device, Android export and release verification were not performed. Do not infer them from desktop success.
- Verification produced no source changes or commits. Local generated UID sidecars and the empty-diff line-ending notice were not committed; disposable save files were cleaned.

## M6-001 — Ashenbrook Vertical Slice Specification and Readiness

- **Status:** Active; documentation/design audit only.
- **Base:** 6f6bce5e46686dce6c440204bdf67dac99d54a5.
- **Goal:** inspect the current repository and produce an implementation-ready Ashenbrook vertical-slice specification before gameplay implementation.
- **Deliverables:** repository inventory; player journey/environment boundary; main mission, side mission and Forgotten Soul discovery; Hollow Crawler/Gloom Hound encounters and Hollow Stag mini-boss; reward contract; separate three-occupation test arena; asset/licence list; persistence/recovery and regression test plan; unresolved decisions register; implementation sequence.
- **Guardrails:** Chapter 1 precedes occupation selection; preserve campaign continuity; main-story viability without optional grinding; use approved values only; explicitly flag repository/design conflicts. No M6 gameplay code or Android/release verification in this task.
- **M6-002 implementation must wait** for review and approval of the M6-001 specification.


## M6-001 — Ashenbrook vertical-slice specification audit (2026-12-05)

- **Status:** Draft specification committed; user review/approval pending. No M6-002 implementation authorised.
- **Specification:** [M6_ASHENBROOK_VERTICAL_SLICE_SPEC.md](M6_ASHENBROOK_VERTICAL_SLICE_SPEC.md), commit `1c8334ecf5dfff3c1f13b7d098265d8c16724ef0`; reconciled in `442a0e9bf0c3c98cff5eab6f824a8b7154f149ad`.
- **Handoff:** `docs/ACTIVE_TASK.md`, updated in commit `48ce16fc9f4024f32fe5600ef301907b0ab10e60`.
- Repository audit found reusable M1–M5 foundations for player movement/combat, health, occupations, progression, mission state, checkpoint recovery and autosave. No Ashenbrook environment, authored mission registry, interaction/dialogue/journal UI, dedicated Crawler/Hound/Stag content, or production inventory/equipment runtime was found in the active branch.
- Integration risks: M2-only initial checkpoint; mission registry is empty; one active mission at a time; objective events lack stable event-ID deduplication; save validation depends on the registered mission definition set.
- The specification follows the approved four-slot equipment design. It carries forward the 10–15 minute slice / 90–110 minute Chapter 1 duration targets, 30 FPS minimum / 60 FPS recommended Android target, and four-move Hollow Stag baseline (Antler Rush, Ground Rend, Branch Sweep, Predator’s Circle). Item identity/stats, XP allocation, mission title reconciliation, exact dialogue and minimum-tier Android device remain open.
- No gameplay source, scene or asset changes. No Godot import, static/editor/runtime, Android device, export or release verification was performed for M6-001.


## M6-001 — Chapter 1 campaign-document reconciliation (2026-12-05)

- Reconciled the Ashenbrook vertical-slice draft with the earlier approved Chapter 1 campaign baseline and recorded it in `docs/DECISIONS.md`.
- Approved main-mission sequence: The Unfinished Battle; A Place to Call Home; The Missing; Beyond the Watch; Voices Beneath Stone; The Records That Changed; The Abandoned Outpost; No Way Back; The Hunter.
- The Unfinished Battle is main mission 1. The Missing is main mission 3 and the M6 slice focus; the slice entry state follows completion of missions 1 and 2.
- Settlement outcome: Direction B — Ashenbrook survives the Hunter's capture event but is changed. Daren is the blacksmith/equipment contact; his established personal thread concerns a missing family member and the workshop/settlement's survival.
- Restored Forgotten Soul dialogue and associated fragmented memory imagery in the M6 spec. The Names Beneath remains a working title pending exact source confirmation.
- Added the qualitative Chapter 1 reward progression without inventing item stats or per-mission XP values.
- Open: exact Daren optional side-story title/objectives/dialogue; final discovery title/XP; exact settlement contact/dialogue; per-mission XP allocation; first equipment identity/rarity/stats; inventory/equipment persistence scope.
- **M6-001 remains draft / pending user approval. M6-002 is not authorised.** This is a documentation-only reconciliation; no gameplay code, scenes or assets changed, and no Godot verification is claimed.


## M6-002A — Ashenbrook scene and checkpoint foundation (2026-12-05)

- **Authorised scope:** User explicitly requested that M6 work start. Work is bounded to the first implementation unit, M6-002A; open design decisions remain unapproved and untouched.
- Added `scenes/campaign/ashenbrook_slice.tscn`: connected primitive greybox ground/trail, settlement plaza/building placeholders, woodland trunk obstacles, route boundaries, player, camera, input adapter, touch controls and stable entry spawn marker.
- Added `scripts/arenas/ashenbrook_slice.gd` to wire player/camera/input/touch dependencies consistently with existing M2 composition.
- Extended `CampaignRuntimeController` to register the existing M2 checkpoint and the Ashenbrook entry checkpoint together, choosing the correct initial checkpoint based on the first scene of a new campaign. Existing M2 default scene is unchanged.
- Added `tests/m6_001_ashenbrook_scene_tests.gd` for scene loading/composition, ground/boundary structure, stable marker identity and initial checkpoint activation.
- **Not included:** mission/NPC/interaction content, enemies, Hollow Stag, rewards/equipment, side mission, Forgotten Soul UI, occupation arena, final assets or tuning.
- **Source commits:** `a4b2c283162b18ffc0a124b87be4dc05ecbe9fe7`, `1784692ea17faf198320f824c88b72ebfa795c46` (latest exact HEAD).
- **Source status:** implemented and committed; Godot verification is pending Antigravity. No Godot import, static/editor/runtime, Android device/export or release verification is claimed.


## M6-002A Ashenbrook scene/checkpoint and perimeter collision — CLOSED (2026-12-05)

- Verified branch/HEAD: `development/godot-4.7.2-foundation` / `d4979c80a143a13cb801670b1eb148253aa141eb`.
- Godot `4.7.2.stable.official.ed1daf0bf`, Windows Desktop, Vulkan 1.4.341 / Forward Mobile, NVIDIA GeForce RTX 3050 Laptop GPU.
- Headless import, headless editor check, three static checks, editor startup and windowed Ashenbrook smoke all passed (exit 0).
- All 13 automated suites passed: **450/450 assertions** (M6-002A 29/29 plus M1–M5 regression 421/421).
- East-perimeter physics probe passed **12/12**; all sampled rays hit BoundaryEast at X=23.50m across the full route Z range -66m to +10m.
- Zero parser/type/import/runtime warnings/errors. Test/probe/smoke saves cleaned. No source changes or commits during verification; 36 generated `.gd.uid` sidecars and pre-existing export/screenshot artifacts remain local/uncommitted. `project.godot` had an empty-diff LF→CRLF notice.
- Classification: Static-checked, Editor-verified and Runtime-verified on Windows Desktop. Android device/export and release verification were not performed.
- Evidence: `docs/M6_002A_PERIMETER_COLLISION_HANDOFF.md`.
- M6-001's full vertical-slice specification remains draft pending user acceptance. M6-002B is the next planned unit, but authored side-story/dialogue/XP/equipment content remains blocked by the specification's open decisions.


## M6-002B Interaction and mission-event bridge — Increment 1 VERIFIED (2026-12-05)

- Verified branch/HEAD: `development/godot-4.7.2-foundation` / `0f9f214239ff25726bc464892f8aa4f062ffd276`.
- Godot 4.7.2 Windows Desktop; headless import, two static checks, editor startup and 14 automated suites passed.
- **466/466 automated assertions passed**; M6-002B focused suite 16/16.
- Legacy schema-v1 save compatibility and autosave-failure rollback probe: **12/12 passed**.
- Zero parser/type/import/runtime warnings or errors.
- Classification: Static-checked, Editor-verified and Runtime-verified on Windows Desktop. Android device and release verification not performed.
- Full M6-002B remains open for player proximity interaction, input, reusable dialogue presentation and mission-event runtime wiring.
- Evidence: `docs/M6_002B_INTERACTION_EVENT_HANDOFF.md`.


## M6-002B — Increment 2 source implementation (2026-12-05)

- Added stable-ID `Interactable` nodes and a player interaction controller that selects the nearest target within tunable range/facing tolerance.
- Added shared `interact` input action: keyboard E, gamepad X, and a safe-area-positioned touch INTERACT button all queue the same edge-triggered adapter action.
- Added a reusable dialogue presenter with prompt, line-by-line progression and close behaviour. It accepts content but contains no authored story text.
- Wired the reusable player scene and Ashenbrook scene; CampaignRuntime forwards committed interactions to the persistent idempotent MissionManager event API.
- Added focused interaction input/component tests. No NPCs, mission resources, dialogue strings, XP or equipment values were invented.
- **Source status:** implemented in source; Godot static/import/editor/runtime verification pending Antigravity. Android device and release verification not performed.

- **Latest M6-002B Increment 2 source HEAD:** `b9d6fd33ac409dc13fb7d3a93e1b76114e85e00c` (implementation `e1b9915eccb02def7fef8fc3f27cd6b3bc82aa25` plus source-review correction). Antigravity verification remains pending.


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


## M6-002C — Crawler/Hound source implementation (2026-12-05)

- Added an opt-in lunge attack style to EnemyController while preserving default melee behaviour.
- Added inherited Hollow Crawler and Gloom Hound greybox variants; the Hound has a directional runway telegraph and committed lunge/recovery cycle.
- Added optional stable defeat-event metadata and CampaignRuntime forwarding into the persistent MissionManager event API, including enemies added after scene startup.
- Added focused M6-002C encounter tests. Scene tuning values are provisional greybox defaults only; final combat balance remains open.
- Source implementation status: committed; Godot verification pending Antigravity.


## M6-002D corrective implementation — verification pending (2026-12-05)

Antigravity reported three failures at `8ae17db60c39b28a9a92841ecab39f6e53021d94`: three focused area-hitbox assertions caused by one-physics-frame transform synchronization, non-axis-aligned telegraph double rotation/parent drift, and a dynamically spawned Stag surviving same-scene checkpoint recovery.

Corrective source changes:
- Focused test waits two physics frames after moving physics bodies; coverage now includes a +X tell direction and a target moving during TELEGRAPH.
- Telegraph meshes are top-level Node3D children with global yaw; TELEGRAPH no longer rotates the parent toward a moving target.
- Hollow Stag joins `checkpoint_transients`; same-scene checkpoint recovery clears only explicitly marked transient nodes beneath the active scene before applying the checkpoint transform.
- M5-002 checkpoint suite includes an explicit transient cleanup assertion.

**Status: OPEN pending Antigravity verification.** No Godot verification is claimed for the corrective change. Android device/export/release verification not performed.


### M6-002D corrective source commit — `bc1b02b8242abd769f604d3e90edb2a6099d172a`

- Fixes the focused suite's physics transform synchronization, non-axis-aligned tell orientation/parent drift, and same-scene checkpoint transient cleanup.
- Added a same-scene transient cleanup assertion to M5-002 checkpoint recovery tests.
- Focused-test synchronization follow-up: `7dab0b319cea40e87f3de0c4d1e5dd201b70a9c3`, which explicitly awaits both required physics frames before its shape queries.
- Awaiting Antigravity verification; no Godot verification is claimed.
