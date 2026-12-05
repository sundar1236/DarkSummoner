# Dark Summoner

A fully 3D, stylised dark-fantasy survival-action RPG built with Godot 4.7.2. Android-first, landscape, with Windows and iOS planned.

## Design scope

This repository is being developed for the **redesigned Dark Summoner only**. Pre-redesign game concepts and documents are excluded from the design baseline and must not be migrated into the new game. Existing technical code may be reused only after it passes a redesign compatibility review.

## Start here

1. [Documentation Index](docs/DOCUMENTATION_INDEX.md)
2. [Agent Instructions](AGENTS.md)
3. [Project Rules](docs/PROJECT_RULES.md)
4. [Approved Decisions](docs/DECISIONS.md)
5. [Game Design Bible](docs/GAME_DESIGN_BIBLE.md)
6. [Campaign Content Bible](docs/CAMPAIGN_CONTENT_BIBLE.md)
7. [Systems Design Bible](docs/SYSTEMS_DESIGN_BIBLE.md)
8. [Implementation Status](docs/IMPLEMENTATION_STATUS.md)
9. [Active Task](docs/ACTIVE_TASK.md)
10. [Development Plan](docs/DEVELOPMENT_PLAN.md)

The committed Markdown files are the shared source of truth for ChatGPT, Antigravity and any future coding agent. The user relays handoffs; no automatic chat-to-chat communication is assumed.

## Current technical baseline

- Godot `4.7.2.stable.official.ed1daf0bf`
- Typed GDScript; fully 3D
- Android-first; minimum Android 13/API 33; target API 36 pending export/store validation
- Landscape (1280×720 reference, responsive landscape)
- Mobile renderer / Forward Mobile
- Windows and iOS planned

## Branch safety

Active branch: `development/godot-4.7.2-foundation`. This is the clean replacement snapshot. Do not create branches, force-push, merge to `main`, or modify preserved legacy branches unless the user explicitly changes this rule. One coherent task per commit.

## Project state

The project has a verified player/combat/occupation/progression/mission/save foundation and an Ashenbrook vertical-slice implementation in progress. See `docs/IMPLEMENTATION_STATUS.md` for exact milestone and platform verification boundaries. Hollow Stag corrective changes are awaiting Antigravity verification on the exact HEAD recorded in `docs/ACTIVE_TASK.md`.
