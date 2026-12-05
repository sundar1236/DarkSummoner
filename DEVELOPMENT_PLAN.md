# Dark Summoner Development Plan

M0 Project Foundation → M1 Player/Camera/Input → M2 Combat/Enemies → M3 Occupations → M4 Progression/Equipment → M5 Missions/Save → M6 Vertical Slice → M7 Campaign Production → M8 Full Integration → M9 Polish/Release.

## Dependency rules

- Validate the asset and technical pipeline before scaling content.
- Build shared combat architecture before occupation abilities.
- Test all three occupations in a dedicated arena; Chapter 1 occurs before awakening.
- Main campaign must be completable without optional-content grinding.
- Do not finalise damage/economy values without prototype tests.
- No calendar estimate until vertical-slice throughput is known.
- Keep desktop, Android device, export and release verification as separate evidence levels.

## M6 — Ashenbrook vertical slice

The approved roadmap target is a compact, connected Chapter 1 slice in Ashenbrook containing:

- A small explorable environment and a settlement interaction.
- One main mission and one side mission.
- One Forgotten Soul discovery.
- Hollow Crawler and Gloom Hound ordinary enemy archetypes.
- Hollow Stag mini-boss encounter.
- One guaranteed reward package.
- Dialogue and environmental storytelling.
- Checkpoint, death recovery, save and reload integration.
- A separate occupation test arena for Soul Binder, Shadow Assassin and Shadow Mage.

### M6 gates

**M6-001 — Specification and readiness (active):** inspect the current repository and produce a complete implementation-ready contract. Define the player journey, mission/objective state, narrative beats, encounters, reward contract, environment/asset requirements, save/recovery interactions, acceptance tests and implementation sequence. Inventory existing reusable code and identify gaps. Record unresolved design decisions rather than guessing. No gameplay implementation is included in this gate.

**M6-002 — Vertical-slice implementation (not authorised yet):** begins only after M6-001 is reviewed and approved. Implement the approved slice as coherent, testable features with one complete process per commit. Use Godot verification after each bounded integration point.

**M6-003 — Vertical-slice acceptance (future):** verify the full player journey from entry through mission/side content, discovery, mini-boss, reward, checkpoint death recovery and save/reload; regression-test all three occupations in the separate arena; measure performance on supported hardware. Android device and release verification remain separate gates.

## M6-001 completion criteria

- Repository inventory identifies exact reusable scenes/scripts/resources and missing pieces.
- Main/side mission and Forgotten Soul discovery have explicit prerequisites, objective steps, completion/failure conditions and story/dialogue beats.
- Enemy and mini-boss encounters have distinct roles, readable telegraphs and testable behaviour; unapproved final balance values remain open.
- Reward and XP/equipment/material consequences use approved decisions only.
- Chapter 1 remains before occupation selection/awakening.
- Asset requirements include provenance/licence checks and a placeholder policy.
- Save/checkpoint/death recovery and reward idempotency have explicit test cases.
- Every implementation subtask has bounded scope, file targets, tests and acceptance evidence.
- Conflicts between repository state and approved design are escalated before implementation.

M0 is complete only when ACTIVE_TASK.md acceptance criteria pass with evidence.
