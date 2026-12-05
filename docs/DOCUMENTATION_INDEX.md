# Dark Summoner — Documentation Index

This file is the navigation hub. Start here; do not guess which old handoff is authoritative.

## Scope lock — redesigned game only

The repository documents only the redesigned Dark Summoner. Pre-redesign GDDs, implementation documents, game concepts and content are explicitly out of scope and must not be used as source material or migrated. Existing source code and old test reports may be referenced only for technical reuse/verification history, never as game-design authority. Do not preserve legacy design documents as part of the new design set.

## Read order for every agent

1. `AGENTS.md` — repository-wide agent contract.
2. `docs/PROJECT_RULES.md` — collaboration, branch and verification rules.
3. `docs/DECISIONS.md` — approved / proposed / open design decisions.
4. `docs/GAME_DESIGN_BIBLE.md` — product identity, story canon and core direction.
5. `docs/CAMPAIGN_CONTENT_BIBLE.md` — chapter/mission/character/continuity content register.
6. `docs/SYSTEMS_DESIGN_BIBLE.md` — gameplay and numerical system contracts.
7. `docs/IMPLEMENTATION_STATUS.md` — current milestone state.
8. `docs/ACTIVE_TASK.md` — the one authorised task.
9. `docs/DEVELOPMENT_PLAN.md` — dependency-ordered roadmap.
10. The relevant subsystem specification and test evidence.

## Canonical design documents

| Document | Authority / purpose |
|---|---|
| `DECISIONS.md` | Approval ledger; approved decisions remain authoritative |
| `GAME_DESIGN_BIBLE.md` | Game identity, protagonist, occupation, campaign canon, endings |
| `CAMPAIGN_CONTENT_BIBLE.md` | Chapters, missions, characters, side chains, bosses, decisions, rewards and continuity |
| `SYSTEMS_DESIGN_BIBLE.md` | Combat, mastery, XP, Soul Legacy, equipment, encounter rules |
| `M4_MASTERY_EFFECT_MATRIX.md` | Exact approved 36-node mastery effect matrix |
| `M4_PROGRESSION_EQUIPMENT_SPEC.md` | Detailed XP/equipment/progression design |
| `ASSET_LICENSES.md` | Exact asset/source/licence register |

## Production and technical documents

| Document | Purpose |
|---|---|
| `ACTIVE_TASK.md` | One active implementation/verification handoff only |
| `IMPLEMENTATION_STATUS.md` | Concise current state by milestone and verification level |
| `DEVELOPMENT_PLAN.md` | Dependency-ordered milestone plan |
| `TESTING_AND_VERIFICATION.md` | Exact Godot commands, suite outcomes and platform evidence |
| `AI_TOOLING_AND_DEPENDENCIES.md` | AI agents, procedural tools, open-source evaluation and dependency policy |
| `PROJECT_RULES.md` | Workflow and design authority rules |
| `ANTIGRAVITY_HANDOFF.md` | Antigravity operating contract; task assignment must match ACTIVE_TASK |
| `CHATGPT_HANDOFF.md` | ChatGPT operating contract |

## Milestone specifications and evidence

- `M2_COMBAT_ENEMIES_SPEC.md`
- `M3_OCCUPATIONS_ABILITIES_SPEC.md`
- `M4_001B_BASELINE_IMPLEMENTATION.md`
- `M4_MASTERY_IMPLEMENTATION_HANDOFF.md`
- `M5_MISSIONS_SAVE_SPEC.md`
- `M5_002_CHECKPOINT_RECOVERY_HANDOFF.md`
- `M6_ASHENBROOK_VERTICAL_SLICE_SPEC.md`
- `M6_002A_PERIMETER_COLLISION_HANDOFF.md`
- `M6_002B_INTERACTION_EVENT_HANDOFF.md`
- `M6_002C_CORRECTIVE_HANDOFF.md`
- `M6_002D_HOLLOW_STAG_HANDOFF.md`

Milestone handoffs are evidence/history, not independent design authorities. When a handoff's old status conflicts with later verified evidence, use the latest exact-HEAD evidence and update the summary document. Preserve historical failure/correction records unless a deliberate archive pass proves them redundant.

## Documentation maintenance rules

- Every user-approved design decision is added to `DECISIONS.md` and the appropriate canonical Bible/register.
- Every chapter approval is captured in `CAMPAIGN_CONTENT_BIBLE.md` before implementation.
- Every new gameplay system updates `SYSTEMS_DESIGN_BIBLE.md` and its technical spec.
- Every implementation task updates ACTIVE_TASK, IMPLEMENTATION_STATUS, TESTING_AND_VERIFICATION and its focused handoff as needed.
- Every dependency/asset records exact version/source/licence before import.
- Do not create a new Markdown file if an existing canonical document owns that subject.
- Do not delete or merge historical Markdown documents until all unique approvals, requirements, links, exact SHAs and verification evidence have been migrated and cross-checked.
- Keep current status documents concise; keep detailed historical evidence in focused handoffs or a clearly named archive.
