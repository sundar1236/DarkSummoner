# Active Task and Handoff

## Current task — M6-002D Hollow Stag corrective verification

- **Status:** OPEN — awaiting Antigravity verification of the latest corrective/documentation HEAD.
- **Owner:** Antigravity for Godot verification; ChatGPT for review and any required corrective source work.
- **Branch:** `development/godot-4.7.2-foundation`
- **Current branch HEAD to pull and verify:** `a28a53c372ab28ece3347e367158c25271c873e7`
- **Implementation source ancestry / last source change:** `7dab0b319cea40e87f3de0c4d1e5dd201b70a9c3`; the later commits are documentation-only.
- **Implementation scope:** Hollow Stag mini-boss source, telegraph orientation/locked direction, checkpoint transient cleanup and focused test physics synchronisation.
- **Do not:** add the Stag to the production Ashenbrook route, change approved story/mission/reward/economy values, or claim Android/release verification.

### Corrective commits

- `bc1b02b8242abd769f604d3e90edb2a6099d172a` — Stag transient cleanup on same-scene checkpoint recovery; non-axis-aligned telegraph orientation; locked direction during TELEGRAPH; regression tests.
- `7dab0b319cea40e87f3de0c4d1e5dd201b70a9c3` — explicit second physics-frame wait before focused area-hitbox shape queries.
- `17190a49fa6b9908b14e348d022f06f78de34dda` — verification target/documentation closeout.
- `a28a53c372ab28ece3347e367158c25271c873e7` — documentation consolidation only; no Godot source or test changes.

### Required Antigravity verification

1. Pull exact branch HEAD above; confirm clean working tree and Godot `4.7.2.stable.official.ed1daf0bf`.
2. Run headless import and editor check.
3. Run `--check-only` on:
   - `scripts/enemies/hollow_stag.gd`
   - `scripts/campaign/campaign_runtime.gd`
   - `tests/m6_004_hollow_stag_tests.gd`
   - `tests/m5_002_checkpoint_recovery_tests.gd`
4. Run all 17 suites: M6-002D plus 16 M1–M6-002C regression suites. Expected M5-002 checkpoint suite: 27/27.
5. Natural-physics probes:
   - +X/non--Z tell orientation and locked direction while target moves during TELEGRAPH.
   - Antler Rush wall collision and lateral dodge.
   - Ground Rend, Branch Sweep and Predator's Circle inside/outside hit zones.
   - Dodge protected window, recovery punish, death cleanup and exactly-once defeat forwarding.
6. Same-scene Ashenbrook checkpoint recovery:
   - Stag removed after recovery.
   - Player returns to `ashenbrook_entry` / `entry`, health restored.
   - Mission objective/event ledgers unchanged.
   - Only explicitly marked `checkpoint_transients` under active scene are cleared.
7. Inspect four telegraph shapes from angled camera in editor; record GUI framing result if available.
8. Report exact commands, suite counts, probe assertions, warnings/errors, cleanup and working-tree state.

### Verification boundary

- Windows desktop verification for earlier M6 systems is recorded in `TESTING_AND_VERIFICATION.md`.
- Corrective M6-002D verification is pending on the exact HEAD above.
- Android physical-device, Android export, release/Gradle/AAB and store verification are separate and not claimed.

## Next task after M6-002D closes

ChatGPT reviews Antigravity's exact evidence, updates the current status, then proceeds to the next approved bounded M6 task only after checking all open design gates in `M6_ASHENBROOK_VERTICAL_SLICE_SPEC.md`. Do not bypass unresolved item identity, reward, XP or campaign-content approvals.
