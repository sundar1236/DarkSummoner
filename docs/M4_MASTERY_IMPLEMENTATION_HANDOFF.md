# M4-001B — 36-node Mastery Integration Handoff

**Branch:** `development/godot-4.7.2-foundation`  
**Latest source HEAD:** `1307807efba8b810f519a69b7216b0e35d00867f`  
**Status:** Source implementation committed; Godot verification pending; one approved-design conflict requires user direction.

## Implemented source

- `scripts/combat/mastery_combat_rules.gd`: approved global caps and pure calculations.
- `scripts/combat/health_component.gd`: additive 35% incoming mitigation, timed sources, mitigation-before-barrier ordering, replace-on-recast barriers, barrier absorption signal.
- `scripts/combat/damage_packet.gd`: periodic-damage marker so Phantom Spear ignores DoT ticks.
- `scripts/abilities/ability_controller.gd`: shared cooldown-efficiency cap and mastery energy-cost reduction with round-up.
- `scripts/combat/ability_state_runtime.gd`: Guardian ward lifecycle, Shadow Wall barrier, Binding Chains control extensions, critical helper and pulse damage.
- `scripts/occupations/occupation_ability_runtime.gd`: all 36 node effects, sequential purchase gates, per-occupation modifiers and proc routing.
- `scripts/enemies/enemy_controller.gd`: boss-resistant control, decoy targeting, timed per-target outgoing-damage reductions and dodge-counter notification.
- `scripts/combat/player_combat_controller.gd` / `scripts/player/player_controller.gd`: marked-target/basic-attack critical and damage integration, Veil Counter and temporary Veil Dash speed.

## Automated suites added

1. `tests/m4_mastery_combat_rules_tests.gd`
2. `tests/m4_soul_binder_mastery_tests.gd`
3. `tests/m4_shadow_assassin_mastery_tests.gd`
4. `tests/m4_shadow_mage_mastery_tests.gd`

All are authored but **not executed** by ChatGPT. Antigravity must run them on the exact HEAD above and report results. Then run all prior M1/M2/M3/M4 regression suites, headless import, changed-script static checks, editor startup, windowed arena smoke and focused runtime probes.

## Global rules wired

- +30% mastery damage cap per ability; additive, not compounding.
- 20% combined cooldown-efficiency cap.
- 15% mastery energy-cost-reduction cap; final costs round up.
- 35% player incoming mitigation cap across sources.
- 35% enemy outgoing mitigation cap per attacker/target pair.
- 50% total critical chance; equipment contribution max 35 percentage points.
- Shadow Wall mastery barrier max 20% max health; finite barriers replace, not stack.
- Boss control resistance; no permanent control/displacement.
- Periodic damage does not trigger Phantom Spear.

## Outstanding design clarification

**Resolved by user on 2026-12-04:** core ability systems remain functional without mastery, while enhancements explicitly assigned to nodes remain gated. Shadow Decoy deployment requires Shadow Decoy; Phantom Return requires Phantom Return; Binding Chains slow requires Grasping Field; collision-safe pull requires Abyssal Pull. Baseline Shadow Step travel, Binding Chains damage/restraint, critical/mark foundations, Guardian Manifest and Shadow Wall remain available unmastered. Underlying decoy/control/return systems must remain independently testable. The node descriptions govern these four enhancements; Section 8 now states this distinction.

## Verification boundary

No Godot import/static/editor/runtime verification has been performed on this source integration. No Android device, export or release verification is claimed.
