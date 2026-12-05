# Project Rules and Collaboration Protocol

## 1. Branches and repository safety

Active branch: `development/godot-4.7.2-foundation`. It is the clean 3D replacement snapshot. Preserve `main`, `legacy/2d-main-before-3d-migration` and `feature/8dir-3d-movement`.

- No branch creation, force-push, merge to main or legacy-branch edits unless the user explicitly changes this rule.
- Fetch latest branch HEAD before every edit; use expected-SHA protection for branch updates.
- If the branch advances, stop and reconcile; never overwrite another agent's work.
- One coherent task per commit. No unrelated cleanup mixed into implementation.

## 2. Mandatory design authority

**Redesigned game only:** The user has explicitly excluded all pre-redesign game-design data. Do not consult old GDDs, old implementation/design documents, old mission lists, characters, mechanics, progression, art direction or assets as source material for the redesigned game. Do not migrate them into the canonical Bibles. The approved redesign in current project decisions and `DECISIONS.md` is the sole authority. If an approved redesign detail is absent, record it as Open rather than borrowing a legacy answer.

Existing repository source code, tests and historical verification records are not automatically deleted: they may be inspected strictly as technical implementation history. Any code reused must be checked against the redesigned game's approved requirements. Technical history must never reintroduce old game content.

Read `docs/DOCUMENTATION_INDEX.md` first. `docs/DECISIONS.md` is the formal approval ledger. The canonical readable references are:
- `GAME_DESIGN_BIBLE.md` — product identity, protagonist, occupations, story canon and endings.
- `CAMPAIGN_CONTENT_BIBLE.md` — chapters, missions, characters, side chains, bosses, decisions, rewards and continuity.
- `SYSTEMS_DESIGN_BIBLE.md` — combat, mastery, XP, Soul Legacy, equipment and encounter rules.

Only Approved decisions authorise implementation. Proposed/Open material is not a requirement. Prototype values must be labelled. If chat and repository sources conflict, stop and ask the user which source to update.

## 3. Collaboration and ownership

Only one agent edits implementation files at a time. The owner and exact task are recorded in `ACTIVE_TASK.md`.

- ChatGPT is primary for architecture, design, source changes, tests, reviews and documentation where repository tools support the work.
- Antigravity owns Godot import/parser/editor/runtime verification, visual inspection, builds, physical-device checks and release/export verification.
- Antigravity may implement source only when local/editor capability is required or the user explicitly delegates it.
- User relays handoffs; no automatic agent-to-agent communication is assumed.
- Finish and push a coherent task and update handoff before changing implementation ownership.

## 4. Task contract

Every task records ID, owner, branch, base SHA, scope, exclusions, dependencies, acceptance criteria, tests and completion evidence. Work only on `ACTIVE_TASK.md`. Do not implement later tasks opportunistically.

## 5. Verification vocabulary

Designed = documented. Implemented = code/assets exist. Static-checked = source/config inspected. Editor-verified = opened/imported in target Godot. Runtime-verified = executed in Godot. Device-verified = tested on physical device. Release-verified = export/signing/store checks passed. Lower levels do not imply higher levels.

## 6. Assets and external dependencies

Record exact source, creator, version, licence, attribution, modifications and in-game use before importing. Prefer CC0 artwork and MIT/BSD/Apache code; CC-BY only with tracked attribution. Verify the licence shipped with the exact pack. External code/tools must pass isolated compatibility, security, Android and performance evaluation. See `ASSET_LICENSES.md` and `AI_TOOLING_AND_DEPENDENCIES.md`.

## 7. Documentation and retention

- User-approved decisions must be recorded in DECISIONS and the appropriate canonical Bible.
- Every chapter/mission approval must be migrated to CAMPAIGN_CONTENT_BIBLE before that content is implemented.
- Every implementation task updates ACTIVE_TASK, IMPLEMENTATION_STATUS and TESTING_AND_VERIFICATION.
- Do not create duplicate Markdown documents for an existing subject.
- Historical handoffs are evidence, not design authority. Retain them until all unique evidence and links are migrated and cross-checked.
- Remove proven redundant/stale Markdown only in a separate cleanup commit with a deletion inventory and link audit.

## 8. Commit and secret policy

Record exact SHA and tests. Never commit API keys, tokens, passwords, signing keys, private credentials or user secrets.
