# Dark Summoner — Development Plan

## Production approach

Use maximum practical AI automation with strict quality gates. ChatGPT handles design/architecture, source implementation and documentation where repository tools permit. Antigravity handles Godot editor/import/runtime, visual, device and export verification. The user relays handoffs and develops Godot design/editor skills while the real project is built.

Do not promise a calendar date from code-generation speed alone. Throughput depends on asset creation, Godot integration, campaign content, playtesting, mobile performance and release readiness. The 12–18 month target is an aggressive planning hypothesis to revisit after a stable polished vertical slice, not a guaranteed schedule.

## Dependency-ordered milestones

M0 Foundation → M1 Player/Camera/Input → M2 Combat/Enemies → M3 Occupations/Abilities → M4 Progression/Equipment → M5 Missions/Save → M6 Ashenbrook Vertical Slice → M7 Campaign Production → M8 Full Integration/Content Complete → M9 Polish/Release.

## Current priority

Close M6-002D Hollow Stag corrective verification first. Do not begin the next bounded task until Antigravity reports exact evidence and ChatGPT reviews it. Then resolve M6 open design gates before reward/equipment or additional campaign content is implemented.

## M6 — Ashenbrook vertical slice

Target slice: 10–15 minutes; full Chapter 1 target: 90–110 minutes (design targets, not measured playtime).

M6-002 bounded tasks:
A. Ashenbrook scene/checkpoint/perimeter — closed.
B. Interaction/dialogue/mission-event bridge — closed.
C. Hollow Crawler/Gloom Hound variants — closed.
D. Hollow Stag mini-boss — corrective verification pending.
E. Guaranteed reward/minimal equipment persistence — requires item identity/stats and inventory contract approval.
F. Forgotten Soul discovery/journal feedback — after narrative/reward approval.
G. Separate occupation test arena — test-only fixtures; no campaign selection leakage.
H. Full slice integration/regression closeout.

M6-003 acceptance: full player journey through main/side content, discovery, mini-boss, reward, checkpoint death recovery and save/reload; all three occupations tested independently in a separate arena; performance measured on approved target Android hardware. Desktop, Android device, export and release evidence remain distinct.

## M7 — Campaign production

After vertical slice quality is accepted:
- Implement remaining Chapter 1 content and chapters 2–8 from the approved Campaign Content Bible.
- Use data-driven mission/encounter/region templates without flattening unique story beats.
- Reuse validated enemy roles, boss state-machine patterns, modular environment pieces, dialogue and reward systems.
- Every chapter receives narrative continuity review, mission/reward pacing audit, boss/encounter acceptance and save/reload regression.
- Do not author unapproved item catalogues, Soul Legacy effects or economy totals.

## M8 — Full integration and content complete

- Complete occupation ability presentation, UI, animations/VFX/SFX and all progression flows.
- Verify campaign decisions, conditional character returns, ending availability and chapter continuity.
- Complete equipment, inventory, crafting/material/vendor and journal systems only to approved design.
- Run full-campaign save migration, checkpoint, reward idempotency and regression tests.
- Complete localisation/accessibility and controller/touch consistency decisions where approved.

## M9 — Polish and release

- Visual quality, animation, audio, UI and readability pass.
- Balance across all occupations, bosses, enemy combinations, equipment tiers and player levels.
- Profile frame time, draw calls, memory, load times, thermal/battery impact on named minimum-tier Android device.
- Android export, signing, AAB, store listing, privacy/compliance and release candidate checks.
- Windows/iOS platform checks as separately scoped.
- No release claim until release verification evidence is recorded.

## AI tooling and procedural generation

See `AI_TOOLING_AND_DEPENDENCIES.md`. Evaluate Godot MCP and procedural generation in isolated sample projects before production integration. Main story routes and boss arenas remain handcrafted; procedural tools may accelerate optional dungeons, blockouts and encounter-room variants. Generated layouts must be deterministic, editable, connected, collision/navigation-safe and mobile-profiled.

## Godot learning alongside production

The user is learning Godot from a beginner level (currently knows export and running debug code). Pair real project tasks with short practical lessons:
- Editor/scene tree/Inspector/Node3D/CharacterBody3D/Area3D.
- Transforms, collision, signals, groups and resources.
- 3D level layout, camera, lighting, materials, navigation and terrain.
- GDScript fundamentals, state machines, combat and save flow.
- AnimationTree, skeletal animation, particles, UI and profiling.
- Android debugging/export and release workflow.

Aim for 30–45 minutes of practical learning on development days when feasible. Do not block the project on completing a separate tutorial curriculum; teach concepts when they appear in the actual feature.

## Quality and dependency rules

- Validate asset/technical pipeline before scaling content.
- Shared combat architecture before occupation abilities.
- Test all three occupations independently; Chapter 1 occurs before awakening.
- Main campaign must be completable without optional-content grinding.
- Prototype values are not final balance.
- One coherent feature/process per commit, exact HEAD and evidence.
- Third-party code/assets require exact licence/version and isolated compatibility/security/performance checks.
- Keep Windows, Android device, Android export and release verification separate.
