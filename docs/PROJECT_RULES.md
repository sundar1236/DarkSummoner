# Project Rules and Collaboration Protocol

## Branches
Active: development/godot-4.7.2-foundation, created from main at f96a9a2aac2a72144c3005fcd3effccdd7c6bc3c. It is a clean replacement tree. Preserve main, legacy/2d-main-before-3d-migration and feature/8dir-3d-movement. Never force-push or merge to main without explicit user instruction.

## One-writer rule
Only one agent edits implementation files at a time. Active owner is in ACTIVE_TASK.md. ChatGPT is the primary implementation owner when repository access and available tools support the work: inspect existing code, implement coherent changes, review source, update documentation and commit/push changes where supported. Antigravity is the build and verification agent: pull the exact commit, run Godot import/static/editor/runtime tests, build platform outputs, perform device/export checks where available, report evidence and diagnose failures. ChatGPT may then make corrective code changes; Antigravity retests. User relays results between agents; no automatic communication is assumed. Before switching implementation ownership, finish and push a coherent commit and update status/handoff. Never claim local Godot execution, build, device or release verification unless actually performed.

## Task contract
Every task records ID, owner, branch, base SHA, scope, exclusions, dependencies, acceptance criteria, tests and completion evidence. Work only on the active task.

## Design authority
DECISIONS.md is authoritative. Approved decisions are locked. Proposed/Open decisions are not implementation instructions. If chat and repository docs conflict, stop and ask the user which to update.

## Verification vocabulary
Designed = documented. Implemented = code/assets exist. Static-checked = source/config inspected. Editor-verified = opened/imported in target Godot. Runtime-verified = executed in Godot. Device-verified = tested on physical device. Release-verified = export/signing/store checks passed. Lower levels do not imply higher levels.

## Commits
One complete coherent feature per commit. No unrelated cleanup, no half-integrated chunks. Record SHA and exact tests. Never claim runtime/device verification without evidence.

## Assets
Prefer CC0 artwork and MIT/BSD/Apache code; CC-BY only with attribution tracked. Verify the exact licence shipped with each pack. No unclear/restrictive assets without approval. Record all assets in ASSET_LICENSES.md.