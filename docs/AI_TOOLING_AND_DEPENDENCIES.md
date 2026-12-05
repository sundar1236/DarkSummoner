# Dark Summoner — AI Development and Dependency Policy

**Selected strategy:** Maximum practical automation with strict verification.  
**Project branch:** development/godot-4.7.2-foundation.  
**Purpose:** Evaluate AI agents, Godot MCP tools, procedural map generators and reusable open-source systems without destabilising the project.

## 1. Responsibilities

| Tool / role | Responsibility | Verification boundary |
|---|---|---|
| ChatGPT / GPT-6 | Design authority support, architecture, repository source changes, reviews, documentation, test plans | Does not claim local Godot execution unless actually run |
| OpenAI Codex (if configured) | Agentic repository coding, multi-file implementation, review and test iteration | Must obey AGENTS.md, branch/task rules and exact base SHA |
| Antigravity | Godot editor, project import, scene operations, runtime tests, visual inspection, platform/device/export checks | Reports exact Godot version, commands, results and environment |
| Godot MCP integration | Potential bridge for AI agents to inspect scenes, run project and query editor/runtime state | Evaluate tool permissions, engine compatibility and reproducibility |
| GitHub | Single source of truth for code, design, approvals, tests and handoffs | One coherent task per commit; no unreviewed destructive edits |

ChatGPT and Antigravity do not communicate automatically. The user relays handoffs unless a future integration explicitly establishes otherwise.

## 2. Candidate integrations — evaluation only, not approved dependencies

| Candidate | Potential use | Evaluation gate |
|---|---|---|
| OREBRON/godot-mcp | Godot editor/runtime inspection and agent interaction | Confirm exact upstream commit, Godot 4.7.2 compatibility, supported commands, security/permissions, maintenance, licence and reproducibility |
| ItsYUGAMES/godot-dev | Godot-oriented agent workflow and verification helpers | Inspect scripts and licence; verify it does not conflict with current Antigravity workflow or branch discipline |
| Dragonboon/Atrium | Procedural connected rooms/dungeon blockouts | Isolated sample project first; test export/editability, deterministic seeds, room connectivity, nav/collision and Android runtime cost |
| majikayogames/SimpleDungeons | Prefab-room procedural dungeon generation | Compare against Atrium; verify current Godot version, licence, asset provenance and generated scene control |
| TokisanGames/Terrain3D | Outdoor terrain authoring/sculpting | Check Godot 4.7.2 compatibility, Android renderer/export support, memory and draw-call cost; keep optional if mobile limitations |
| RodZill4/godot-procedural3d | Modular procedural 3D scene generation | Inspect licence, code health, engine compatibility and generated-scene determinism |

Repository URLs:
- https://github.com/OREBRON/godot-mcp
- https://github.com/ItsYUGAMES/godot-dev
- https://github.com/Dragonboon/Atrium
- https://github.com/majikayogames/SimpleDungeons
- https://github.com/TokisanGames/Terrain3D
- https://github.com/RodZill4/godot-procedural3d

These are research candidates, not installed or approved dependencies. Verify upstream state at evaluation time; do not assume the current repository default branch, release or licence remains unchanged.

## 3. Map-generation strategy

Use a hybrid campaign pipeline:
- Main story routes, settlements, named landmarks, narrative staging and major boss arenas are handcrafted and reviewed.
- Procedural generators may create editable blockouts, optional dungeon layouts, side exploration rooms and encounter-room variants.
- Generated layouts must use deterministic seeds and authored constraints; story-critical navigation and quest triggers cannot depend on unvalidated randomness.
- Every generated map must pass connectivity, collision, navmesh/pathing, spawn safety, camera/readability, save/checkpoint and mobile performance checks.
- Convert accepted layouts into reproducible Godot scenes/resources. Store seed, generator version and configuration for reproducibility.
- Never let procedural generation rewrite the campaign canon or mission objective order.

## 4. Dependency admission checklist

Before adding any Git repository, plugin, asset pack or model:
1. Confirm the exact upstream repository, owner, release/tag/commit and maintenance state.
2. Read the exact licence and all bundled asset licences.
3. Confirm Godot version/API compatibility with 4.7.2.
4. Review install scripts, editor plugins, binaries, network access and permissions.
5. Test in an isolated sample project before the production branch.
6. Measure scene import, runtime, Android renderer/export, memory and frame-time impact.
7. Check project architecture overlap; do not add a second system where an existing project component already owns the responsibility.
8. Record version, source URL, licence, integration path, changes, risks, removal procedure and verification evidence.
9. Add only one bounded dependency at a time and commit it separately.
10. Keep generated code/assets attributable and reproducible.

No copied source or asset may be imported solely because an AI agent recommends it. Respect licences and attribution; do not paste large copyrighted repositories into project docs.

## 5. OpenAI model/API policy

- Use ChatGPT/Codex capabilities already available before building a custom model integration.
- API access and API billing are separate from a ChatGPT subscription.
- Do not hardcode API keys, tokens or private credentials in source, project settings, docs, prompts or commits.
- A model-generated result is a proposal until source review and Godot verification pass.
- Avoid building an in-game LLM dependency; this is a development acceleration workflow, not a game runtime requirement.
- If model/API selection is revisited, check current official OpenAI documentation rather than hardcoding a model name into the project architecture.

## 6. Automation gates

Every implementation task must include:
- exact branch and base HEAD;
- source files and expected changes;
- approved design references;
- exclusions and open decisions;
- static checks and focused tests;
- regression suites;
- Godot editor/runtime verification;
- platform-specific checks where relevant;
- rollback/removal plan for new dependencies;
- documentation updates and one coherent commit.

Automation must not bypass human approval for narrative canon, player-facing economy, asset licensing, irreversible Git operations or release credentials.
