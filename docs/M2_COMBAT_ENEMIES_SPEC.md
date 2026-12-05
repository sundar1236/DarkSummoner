# M2-001 — Combat and Enemies Specification

- Status: **Source implementation committed; Godot verification pending Antigravity**
- Design and source implementation owner: ChatGPT (repository-accessible edits and source review).
- Godot build, editor, runtime, device and release verification owner: Antigravity (only where tools/hardware are available). Antigravity also performs implementation work only when a required local/build capability is beyond ChatGPT's available tools, or when explicitly delegated.
- Target branch: `development/godot-4.7.2-foundation`
- Base commit: `d45ae3fadb0761c8f1544cc01fa47c1a41cb3e2d` (M1-001)
- Engine: Godot `4.7.2.stable.official.ed1daf0bf`
- Renderer: Mobile / Forward Mobile
- Platform priority: Android 13+ (API 33+) first; Windows desktop remains the development verification host.
- Task boundary: one complete M2 implementation, tests, documentation and one commit. No partial commits.

## 1. Purpose

Build the first reusable, playable combat loop on top of the M1 player foundation. The player automatically attacks a valid nearby enemy while movement and dodge remain player-controlled. One greybox melee enemy approaches, telegraphs an attack, strikes, recovers, takes damage and dies. The player's dodge protected window must prevent incoming damage.

This is a systems prototype. It is not final combat balance, final weapon identity, final animations, final VFX, or campaign content.

## 2. Locked design constraints

The following are approved and must be preserved:

- The game is a 3D stylized dark-fantasy survival-action RPG with an angled top-down camera and landscape presentation.
- Basic attacks are automatic. Manual skills and dodge are separate player-controlled actions.
- Dodge remains an essential defensive action. M1's protected-window contract is the integration point for invulnerability.
- Approved damage categories are Physical, Shadow, Spirit and rare Pure. M2 may use Physical only for the neutral greybox prototype; do not add resistance/weakness systems.
- Build shared combat architecture before occupation abilities.
- Do not add occupation-specific attacks, skills, talent trees or ultimate abilities in M2.
- Keep gameplay numbers tunable and explicitly provisional until prototype/device testing. Do not describe prototype values as final balance.
- Do not add third-party art, animation, audio or code assets in this milestone.

## 3. M2 scope

### 3.1 Shared combat contracts

Implement small, typed, reusable components/resources following existing project conventions:

- A typed damage data contract (e.g. `DamagePacket`) carrying at minimum amount, approved damage type and source reference. Keep it extensible without adding unapproved mechanics.
- A health/damage receiver component with max/current health, damage application, death transition and clear signals.
- Damage application must reject invalid/non-positive damage and must not mutate health after death.
- A single, explicit damage entry point must be used by all M2 attacks. Avoid separate ad-hoc health subtraction in player/enemy scripts.
- Use collision layers/masks and groups consistently. Document the chosen layer mapping. Never let an attack hit its owner or same-team combatants.
- Keep source/target references valid and safe when an actor is freed.

### 3.2 Player combat

- Add a reusable player combat controller as a component/child, without turning `PlayerController` into a monolithic combat script.
- Automatically acquire a valid enemy target within an exported acquisition radius. Prefer the nearest target; resolve equal-distance ties deterministically. Ignore dead, invalid, out-of-range and occluded targets.
- Re-evaluate targets when the current target dies, leaves range or becomes invalid.
- Automatically execute the neutral greybox basic attack when a target is valid and the attack cooldown is ready. No attack button is required.
- Use a clearly isolated attack-delivery component/method so the prototype's temporary close-range strike can later be replaced by occupation/weapon-specific delivery without rewriting targeting or health.
- For this milestone, the neutral prototype attack may be a short-range melee strike/hitbox. Clearly label this as a greybox implementation choice, not the protagonist's final canonical weapon or attack style.
- The attack must respect range, cooldown, valid target and team checks. One attack activation must not apply damage multiple times because of overlapping physics frames.
- While stationary, the player should face the target during the attack. While the player supplies movement input, movement-facing should take priority; do not make combat targeting rotate the player against their movement input.
- Basic attacks must not interrupt or cancel dodge. No attack damage is dealt while the player is dodging.
- Provide readable signals/state for target acquired/lost, attack started/hit/missed and cooldown state as appropriate.

### 3.3 Player health and dodge integration

- Add player health using the shared health/damage receiver.
- Incoming enemy attacks must call the same damage entry point as all other damage.
- Before applying damage, check the M1 `DodgeController.is_protected_window_active()` contract. Damage during the protected window is rejected completely; damage after it expires is applied normally.
- Do not infer invulnerability from dodge animation/state alone. Use the explicit protected-window API.
- Avoid negative health, duplicate death signals, and repeated damage from a single enemy attack activation.
- Player death should enter a stable dead state, stop combat/movement/attacks safely and expose a signal/state for future game-over/checkpoint work. Do not build a game-over UI, checkpoint reload or save logic in M2.

### 3.4 Reusable enemy foundation

- Create a reusable `CharacterBody3D` greybox enemy scene and typed controller/components.
- Implement one neutral melee enemy archetype for testing.
- Minimal state machine: `IDLE`, `CHASE`, `TELEGRAPH`, `ATTACK`, `RECOVERY`, `DEAD`. Add transitions only when required and document them.
- Detect the player, approach using collision-safe movement, stop at attack distance, face the player, telegraph an attack, execute one hit activation, then recover before attacking again.
- The enemy must not deal damage merely by touching/overlapping the player. Damage is applied only by the explicit attack activation.
- The attack telegraph must be visible/readable from the angled camera and provide a genuine reaction opportunity. Use primitive geometry/materials/UI only; no generated images or third-party assets.
- Enemy attacks must use a clear active window or one-shot attack event so a single attack cannot damage the player on every physics frame.
- Enemy health uses the shared damage receiver. On death, stop AI/attacks, emit death once and remove/disable collision safely. Do not add loot, XP, drops or progression.
- Keep movement, detection, attack range, wind-up, active duration, recovery and damage exported/tunable. Values are prototype defaults only.

### 3.5 Test arena and debug feedback

- Create a dedicated M2 combat test arena. Do not replace or damage the M1 foundation arena; retain it as a regression scene.
- Include player, camera, touch controls, at least one melee enemy and enough space to test target acquisition, chase, attack, dodge and multiple enemies.
- Provide a deterministic test setup or debug controls to spawn/reset a second enemy if needed; do not add a production spawn director/wave system.
- Add a compact debug overlay or extend the existing debug pattern to show player HP, current target, enemy state/HP, attack cooldown and dodge protected-window state.
- Use simple greybox meshes and readable telegraph markers. No final art polish.

## 4. Provisional tuning

All numeric values are starting points for testing, not approved final balance. Put them in exported properties/resources rather than scattering constants. Antigravity may adjust them if runtime testing shows the loop is unreadable or unreliable, and must record the reason and measured result.

Suggested initial test defaults:
- Player max health: 100.
- Enemy max health: 60.
- Player basic attack: 10 Physical damage, 0.8 s cooldown, 2.0 m effective range.
- Target acquisition radius: 8.0 m.
- Enemy detection radius: 9.0 m.
- Enemy attack range: 1.8 m.
- Enemy attack: 10 Physical damage.
- Enemy telegraph/wind-up: 0.75 s.
- Enemy active hit window: one discrete hit event, not continuous contact damage.
- Enemy recovery: 0.8 s.
- Enemy chase speed: slower than the M1 player movement speed of 5.0 m/s.

The M1 dodge prototype remains 2.5 m / 0.30 s / 2.0 s cooldown / 0.18 s protected window unless a reproducible integration defect requires a separately documented proposal. Do not rebalance M1 dodge as a shortcut to make combat pass.

## 5. Technical architecture guidance

Follow the existing project structure and inspect all current scenes/scripts before editing. Suggested responsibility boundaries (names may adapt to the repo's conventions):

- `DamagePacket`: typed damage payload.
- `HealthComponent`: health, damage validation/application, death.
- `PlayerCombatController`: target acquisition, auto-attack cadence and attack orchestration.
- `EnemyController`: enemy state machine, movement, facing and attack timing.
- `EnemyAttack` or an equivalent reusable attack activation: one-shot hit detection and team filtering.
- `M2CombatArena`: test composition and deterministic debug setup.
- `M2CombatTests`: automated logic/integration tests.

Do not create a global combat singleton or add an unnecessary framework. Prefer local component references/signals and typed APIs. Use `DamagePacket`/health receiver as the shared boundary. Keep collision queries filtered and deterministic. If using Area3D, explicitly test monitoring/monitorable, collision masks, owner exclusion and duplicate body-enter events. If using direct space-state queries, test masks, exclusions and query timing.

## 6. Explicit exclusions

Do not implement any of the following in M2:

- Soul Binder, Shadow Assassin or Shadow Mage abilities/skills.
- Occupation selection, mastery trees, passive talents or ultimate energy.
- Status effects, elemental resistance, armour, critical hits, stagger trees, poise, buffs/debuffs or damage-over-time.
- Bosses, elite variants, ranged enemies, enemy factions, wave/spawn director or campaign encounters.
- Loot, equipment, inventory, XP, levels, currency or rewards.
- Missions, dialogue, save/load, checkpoint recovery or game-over UI.
- Final character art, final attack animation, final VFX, final SFX or licensed asset imports.
- Android export/signing/toolchain remediation unless it is a small, necessary M2 blocker; report those separately rather than expanding scope.

## 7. Acceptance criteria

M2 is complete only when all applicable criteria pass and evidence is recorded:

1. Existing M1 movement, camera, touch input and dodge tests remain passing.
2. M1 arena remains loadable and unchanged in behaviour.
3. New M2 arena imports and runs without parser/resource/runtime errors.
4. Targeting acquires the nearest valid enemy, ignores invalid/dead/out-of-range/occluded targets and switches safely when a target is removed.
5. Auto basic attacks occur only with a valid target and ready cooldown; no manual attack input is required.
6. One attack activation causes at most one damage application to the intended enemy; owner/team filtering works.
7. Enemy moves through collision safely, transitions through the documented states and attacks only after a visible telegraph.
8. One enemy attack activation can damage the player at most once.
9. Dodge protected-window damage is fully rejected; damage outside the window is applied. Include boundary/timing tests around the protected-window end.
10. Player and enemy health cannot underflow; death signals fire once; dead actors stop attacking.
11. Multiple enemies do not cause target flicker, duplicate damage, stale references or invalid freed-node access.
12. Desktop keyboard/gamepad/touch-input simulation continues to work; Android touch layout remains intact.
13. Automated tests cover damage validation, health/death, target selection, attack cooldown/one-hit behaviour, enemy state transitions, telegraph timing, dodge protection and regression.
14. Run headless import, typed script checks, editor startup, headless automated tests and windowed runtime tests using Godot 4.7.2 / Forward Mobile. Record exact commands and outputs.
15. Update `docs/ACTIVE_TASK.md`, `docs/IMPLEMENTATION_STATUS.md` and `docs/TESTING_AND_VERIFICATION.md` with actual results, limitations and commit SHA.
16. Commit the complete M2 task once and push it to `development/godot-4.7.2-foundation`. No branch creation, force push or merge to main.

## 8. Required test coverage

At minimum, automate tests for:

- Positive, zero, negative and invalid damage packets.
- Health clamping and idempotent death.
- Target nearest-selection, equal-distance deterministic tie, dead/invalid/out-of-range/occluded filtering and target-loss reassignment.
- Auto-attack cooldown and exactly-once hit delivery.
- No attacks while dodging or after player death.
- Enemy IDLE → CHASE → TELEGRAPH → ATTACK → RECOVERY loop and interruption by death.
- Telegraph precedes hit activation by the configured wind-up.
- Enemy attack exactly-once semantics.
- Dodge protected-window damage rejection, after-window damage acceptance and timing boundary.
- Two enemies present without duplicate damage or target-reference errors.
- M1 regression suite and M1 arena startup.

## 9. Completion report format

Antigravity must report:
- Exact branch and base/created commit SHA.
- Changed files and short responsibility summary.
- Godot version, OS, renderer and exact commands.
- Each test ID, pass/fail and assertion count.
- Runtime observations for auto-targeting, telegraph readability, dodge timing and multi-enemy behaviour.
- Any deviations from this specification and why.
- Known limitations, especially Android device verification and APK/Gradle export.
- Explicit verification level for each feature; do not claim device/release verification without evidence.

## 10. Handoff

ChatGPT is the primary source implementation owner. It must inspect the actual current project source and approved docs before writing code, then make one complete coherent implementation commit on the existing branch when repository tools support it. It must clearly label source-level review separately from Godot verification. ChatGPT must not claim Godot editor/runtime/build/device verification unless a tool actually performed it.

After ChatGPT's implementation commit is pushed, Antigravity must pull that exact branch, reread `AGENTS.md`, `docs/PROJECT_RULES.md`, `docs/DECISIONS.md`, `docs/IMPLEMENTATION_STATUS.md`, `docs/ACTIVE_TASK.md`, `docs/DEVELOPMENT_PLAN.md` and this document. Confirm the working tree is clean and branch/head matches the base SHA before editing. If the branch has moved, stop and report the new head; do not overwrite remote work.

Run the required Godot 4.7.2 import, static, editor, automated, headless and windowed runtime checks; build output where supported; and perform Android/device/export verification only where the required hardware/toolchain exists. Report exact evidence and failures to the user. ChatGPT will review the pushed implementation and verification report, make source corrections if needed, and request a retest. Antigravity should only become the source-code implementer for a specific task if a required local/build capability is beyond ChatGPT's tools or the user explicitly delegates it.
