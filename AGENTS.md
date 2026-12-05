# Agent Instructions — Dark Summoner

## Mandatory read order

Read `docs/DOCUMENTATION_INDEX.md`, then `docs/PROJECT_RULES.md`, `docs/DECISIONS.md`, `docs/GAME_DESIGN_BIBLE.md`, `docs/CAMPAIGN_CONTENT_BIBLE.md`, `docs/SYSTEMS_DESIGN_BIBLE.md`, `docs/IMPLEMENTATION_STATUS.md`, `docs/ACTIVE_TASK.md` and `docs/DEVELOPMENT_PLAN.md`. Read the relevant technical spec and handoff before touching its system.

## Branch and write safety

- Work only on `development/godot-4.7.2-foundation`.
- Never create a branch, force-push, merge to `main`, or edit `main`, `legacy/2d-main-before-3d-migration` or `feature/8dir-3d-movement`.
- Fetch latest branch HEAD before every repository edit. Use exact expected SHA when updating the branch ref.
- One implementation owner at a time. The owner and task are recorded in `docs/ACTIVE_TASK.md`.
- Work only within the active task's scope. No unrelated cleanup or half-integrated changes.
- One complete coherent feature/process per commit; update documentation and report exact commit SHA.
- Do not overwrite remote work if branch HEAD has moved; inspect and reconcile.

## Design authority

- **The redesigned Dark Summoner is the only game-design source of truth.** Do not import, merge, quote as requirements, or revive any pre-redesign game concept, GDD, mission, character, system, balance value, asset plan or progression model. The user explicitly does not want past-game design data carried forward.
- Use only redesign decisions explicitly approved in the current project conversations and recorded in `docs/DECISIONS.md` and the three canonical Bibles. If a redesign detail is missing, mark it Open and ask; do not fill it from legacy documents.
- Existing repository code and verification history may be inspected only to understand reusable technical implementation. They are not authority for redesigned game content. Reuse code only after checking it against the redesign.

- `docs/DECISIONS.md` is the approval ledger. Only Approved items authorise implementation.
- Canonical readable design lives in the Game Design, Campaign Content and Systems Design Bibles.
- A chat message, AI output, prototype value or old draft does not silently supersede an approved decision.
- Preserve all chapter continuity, character fates, mission order, rewards and system caps. If a conflict or missing approval exists, stop and record it rather than guessing.
- Do not restore old 2D code/assets as implementation.

## AI and dependency policy

- Maximum practical AI automation is selected, subject to strict verification.
- Evaluate external repositories/plugins in an isolated sample project first.
- Record exact upstream URL, version/commit, licence, compatibility, security/permissions, Android impact, modifications and removal path before integrating.
- No API keys, credentials, signing keys or secrets in source or docs.
- No third-party asset/source import without exact licence verification and an entry in `docs/ASSET_LICENSES.md`.

## Verification vocabulary

Designed = documented. Implemented = source/assets exist. Static-checked = source/config inspected. Editor-verified = imported/opened in target Godot. Runtime-verified = executed in Godot. Device-verified = tested on physical device. Release-verified = export/signing/store checks passed. Lower levels do not imply higher levels.

Never claim Godot execution, editor/runtime, device or release verification unless actual evidence is supplied.

## Documentation and cleanup

- Update the canonical Bible/register when design is approved or changed.
- Update ACTIVE_TASK, IMPLEMENTATION_STATUS and TESTING_AND_VERIFICATION for each implementation/verification task.
- Prefer updating an existing canonical document over creating another Markdown file.
- Do not delete or merge Markdown documents until all unique decisions, requirements, cross-links, exact SHAs and verification evidence have been migrated and reviewed. Remove only proven redundant/stale docs in a separate documented cleanup commit.
- Keep historical failure/correction evidence recoverable.

## Collaboration

- ChatGPT: architecture, design, repository implementation/review, tests and documentation where tools permit.
- Antigravity: local Godot editor/import/runtime, visual inspection, Android device/export and release verification.
- User relays handoffs; do not assume automatic communication.
- Never commit secrets or signing keys.
