# Dark Summoner
Fresh Godot 3D implementation workspace.

## Read first
1. docs/PROJECT_RULES.md
2. docs/DECISIONS.md
3. docs/IMPLEMENTATION_STATUS.md
4. docs/ACTIVE_TASK.md
5. docs/DEVELOPMENT_PLAN.md

The committed Markdown files are the shared source of truth for ChatGPT and Antigravity. The user relays handoffs; there is no automatic chat-to-chat communication.

## Baseline
- Godot `4.7.2.stable.official.ed1daf0bf` (editor-verified)
- Typed GDScript; fully 3D stylized dark fantasy
- Android-first; minimum Android 13/API 33; target API 36 pending export/store validation
- Landscape (`1280x720`, `canvas_items`/`expand`, `handheld/orientation=0`); Mobile renderer (`Forward Mobile`)
- Windows and iOS planned

## Branch safety
Active branch: development/godot-4.7.2-foundation. This is a clean replacement snapshot. Original main, legacy/2d-main-before-3d-migration and feature/8dir-3d-movement remain untouched. Old 2D files are not carried into this branch; history remains available on the preserved branches.

M0 foundation verified (editor/runtime on Windows; Android toolchain inspected with blockers documented). No gameplay is implemented yet.
