# M6-002D — Hollow Stag mini-boss source handoff

**Branch:** `development/godot-4.7.2-foundation`  
**Base HEAD:** `e6467c0b11c567f2e2be8e028b889b7747816ace`  
**Status:** Source implementation committed; Godot verification pending Antigravity.

## Approved encounter contract

The implementation follows the approved Hollow Stag contract in `docs/M6_ASHENBROOK_VERTICAL_SLICE_SPEC.md`:

- Territorial woodland victim altered by the wider events; not the Chapter 1 major boss or an intelligent mastermind.
- Deterministic first-pass pattern set: Antler Rush, Ground Rend, Branch Sweep and Predator's Circle.
- Each move has a distinct primitive telegraph and a separate shape-query hit zone. Only the active tell is shown.
- State flow: INTRO → IDLE → TELEGRAPH → ATTACK → RECOVERY → REPOSITION → IDLE.
- Lateral movement/dodge is the intended counterplay; recovery gives a punish window. The encounter does not require a specific occupation.
- Boss flag reuses the shared boss-control treatment. No new control immunity values were introduced.

## Source files

- `scripts/enemies/hollow_stag.gd`
- `scenes/enemies/hollow_stag.tscn`
- `tests/m6_004_hollow_stag_tests.gd`

The inherited scene reuses the shared enemy health component, collision body, defeat signal and CampaignRuntime forwarding. The controller creates four ground-plane telegraphs at runtime and cycles through the four approved moves in a fixed order. Antler Rush uses CharacterBody3D movement and `move_and_slide()`; its damage corridor is bounded by the actual travelled distance, so a wall-blocked charge cannot apply damage beyond the blocked path. The other moves use distinct box/sphere shape queries. Losing the target cancels the tell rather than leaving a stale warning visible. Damage respects the existing dodge protected window and enemy outgoing-damage reduction cap.

## Provisional tuning only

The initial greybox defaults are 240 health, 12 attack damage, 2.8 chase speed, 0.9-second telegraph, 1.1-second recovery, 12.0 rush speed and 0.48-second rush duration. The move hitbox dimensions are also provisional. These values are test scaffolding, not approved final balance. Do not tune them as final until the encounter is played and the user approves the resulting balance.

No phase thresholds, additional attacks, boss-control immunity, XP, loot, equipment, reward transaction, mission resource, authored dialogue or campaign placement were added. The scene has stable defeat metadata `ashenbrook:hollow_stag:01` / `hollow_stag`, ready for the existing idempotent event bridge when used in a mission fixture.

## Verification requested

Follow the exact commands and runtime checklist in `docs/TESTING_AND_VERIFICATION.md` under M6-002D. In addition to the focused suite and all M1–M6-002C regressions, inspect the tell readability and test collision/dodge behaviour in the actual Godot runtime.

Checkpoint integration is not represented as a production encounter placement: the approved spec does not yet identify where the Stag belongs in Ashenbrook. For the checkpoint probe, spawn the Stag dynamically during the Ashenbrook scene, die while it is telegraphing/attacking, and confirm the existing checkpoint reload returns the player to `ashenbrook_entry` / `entry` and clears the transient Stag instance. Report the probe separately from the automated test count.

**Verification boundary:** ChatGPT has not run Godot. Do not mark this milestone verified until Antigravity reports the exact tested HEAD, Godot import/static/editor results, focused and regression suite totals, runtime probes, warnings/errors and cleanup. Android physical-device, export and release verification are also not claimed.
