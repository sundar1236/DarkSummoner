# M4-001B Baseline Ability-State Implementation

**Status:** Source implementation committed; desktop Godot verification passed at 982c331c7284c3cfb8938fb3b0ab2550e7c6b4e7. Test-fixture warning cleanup committed separately; rerun the M4-001B suite on that follow-up HEAD.  
**Branch:** development/godot-4.7.2-foundation

## Delivered in this slice

- AbilityStateRuntime wired into the player scene.
- Guardian Manifest active window and Spirit pulse.
- Shadow Wall finite barrier, consumed before health and replaced on recast.
- Binding Chains baseline Shadow damage and root.
- Marked Prey target mark state and expiry.
- Enemy hooks for root, slow, mark and collision-aware pull; boss control strength/duration is reduced.
- Damageable ShadowDecoy with expiry and enemy target priority.
- Shadow Step origin/destination tracking and timed collision-safe return primitive; return is gated by Phantom Return.
- Critical chance calculation with 35% equipment contribution cap and 50% total cap; basic-attack pipeline calls the calculator (current inputs are zero pending equipment/base-stat systems).
- Automated baseline test suite: tests/m4_001b_baseline_tests.gd.

## Prototype-only values

Guardian Manifest: 3s duration, 8 Spirit damage, 3m pulse radius. Shadow Wall: 10% max-health barrier for 4s. Binding Chains: 10 Shadow damage, 3m radius, 1s root (boss root duration halved). Marked Prey: 5s mark. Shadow Step: 2s return window. These are implementation defaults for testability, not final balance approval.

## Mastery gates

Shadow Decoy spawn requires Veil Techniques node 1. Shadow Step return requires Shadow Movement node 3. Slow and pull hooks exist but are not activated by baseline Binding Chains. No mastery damage, cooldown or energy modifiers are active.

## Antigravity verification record

Run Godot 4.7.2 headless import; --check-only for AbilityStateRuntime, ShadowDecoy, HealthComponent, EnemyController, OccupationAbilityRuntime, PlayerCombatController and the new test; run M4 baseline, M4-001A, M3-002, M3-001, M2 and M1 suites; start editor; run M2 arena smoke; probe barrier absorption/recast/expiry, Guardian pulse, Binding root, mark expiry, decoy prioritisation/expiry, boss control resistance and Shadow Step return collision. Antigravity report: headless import and seven static checks passed; M4-001B 32/32, M4-001A 38/38, M3-002 70/70, M3-001 31/31, M2 17/17, M1 51/51 (239 total); read-only runtime probe 24/24; editor startup and M2 arena smoke passed. One non-fatal SceneTree warning came from setting enemy.global_position before add_child in the test fixture. A test-only correction changes this to enemy.position before add_child; rerun M4-001B suite after that correction. Android device/export and release verification are not claimed.


## Follow-up correction — boss taunt immunity

Commit bdd8ec679f48991e76aed82656d96d1907ddd98b ensures boss enemies ignore decoy targets. The baseline test now checks ordinary-enemy decoy priority and boss immunity. This correction has not yet been Godot-verified.
undefined