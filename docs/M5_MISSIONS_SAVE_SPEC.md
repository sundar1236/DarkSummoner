# M5-001 — Mission, Checkpoint and Campaign Save Foundation

**Status:** Draft specification — requires user approval before gameplay implementation.  
**Branch:** `development/godot-4.7.2-foundation`  
**Owner:** ChatGPT (design, source implementation, tests and documentation); Antigravity (Godot import, static, editor, runtime and device verification).  
**Dependencies:** M1 player/scene foundation; M2 combat/death; M3 occupation selection and mastery; M4-001A XP progression and M4-001B mastery runtime.  
**Roadmap reference:** M5 Missions/Save in `docs/DEVELOPMENT_PLAN.md`.

## 1. Goal

Create a reusable, data-driven campaign mission framework and reliable local campaign persistence. A campaign must be able to unlock, start, track and complete missions; award first-clear XP without duplication; activate checkpoints; save progress; and restore a valid campaign after application restart.

This is a systems milestone, not the Ashenbrook vertical slice. It must provide the reusable foundation that later mission/world content can consume.

## 2. Approved design rules this system must preserve

- The eight-chapter campaign and its continuity in `docs/DECISIONS.md` remain authoritative.
- Main-story progression must be completable without optional-content grinding.
- The approved main-story XP budget remains 11,155 XP (Level 24); optional XP remains 4,875 (full campaign 16,030 XP / Level 29); Level 30 remains a long-tail cap.
- A mission's first-clear XP is claimed once. Replays never grant repeatable XP.
- Mission-clear XP is escrowed until mission completion. Explicitly designated discovery XP may be awarded immediately on first discovery.
- A boss reward must not duplicate XP already included in its mandatory mission/chapter award.
- One occupation is selected once at the beginning of Chapter 2 and remains permanent for that campaign.
- Mastery points earned before occupation selection remain banked. Mastery purchases remain occupation-bound and sequential.
- Mission definitions and reward tables must not silently invent final XP allocations, currency values, item catalogues or Soul Legacy effects.

## 3. Scope

### 3.1 Mission definition and registry

Introduce typed, reusable mission data (prefer Godot Resources) with stable IDs and validated fields:

- mission ID and display/localisation key;
- chapter ID and mission category (main, side, side-chain step, exploration/discovery, or challenge);
- prerequisite mission IDs / chapter gate;
- objective definitions;
- first-clear reward definition;
- optional presentation metadata only where it does not bind the system to a specific UI.

Definitions must be validated at load/registration time. Duplicate IDs, missing prerequisites, invalid objective definitions and dependency cycles must fail clearly rather than silently unlocking content.

### 3.2 Mission lifecycle and objective progress

Use explicit states:

- `LOCKED` — prerequisites not satisfied;
- `AVAILABLE` — eligible to start;
- `ACTIVE` — currently in progress;
- `COMPLETED` — objectives completed and first-clear reward transaction committed.

The initial framework must not invent a mission-failure or abandonment penalty. A later approved design may add those states.

Objectives are data-driven and event-driven, not frame-polled. The first implementation should support generic objective contracts for:
- reach/enter an authored trigger;
- interact with an identified world object/NPC;
- defeat a specified enemy or encounter group;
- collect a specified authored item;
- discover a named memory site.

Objective progress must be idempotent where events can be emitted more than once. A mission cannot complete twice, and objective completion must be deterministic.

### 3.3 Reward transaction

- Mission XP remains escrowed until every mandatory objective is complete and the mission completion transaction succeeds.
- The transaction claims a stable first-clear source ID through `CharacterProgression.claim_xp()`; duplicate claims must not award XP again.
- If the mission is already completed, replaying it cannot reissue first-clear XP.
- Discovery rewards are separately identified, first-discovery claims and must not be confused with mission-clear XP.
- Non-XP reward payloads may be represented as validated data, but currency, equipment and Soul Legacy grants must remain disabled until their respective runtime systems and approved reward values exist.
- A reward must be committed atomically from the mission system's perspective: the mission must not become permanently completed while its XP claim is lost, or grant XP while its completion record is lost.

### 3.4 Checkpoints

Provide reusable checkpoint definitions/activation with stable checkpoint IDs and scene/spawn references. A checkpoint activation must update the campaign's last valid recovery point and request a save.

The checkpoint system must not assume a particular world scene or hardcode Ashenbrook. It must validate scene and spawn references before using them.

### 3.5 Campaign persistence

Provide a versioned, validated save schema. The save must contain only stable data—not live Node references, Object instances, Resource instances or transient physics state.

Minimum campaign data to persist:
- schema version and campaign/save identity;
- mission lifecycle states and objective progress;
- first-clear and discovery reward claim IDs;
- current chapter / progression gate state;
- XP total, level and claimed XP source ledger;
- occupation-selection-unlocked state and selected occupation ID;
- mastery unspent/spent points and purchased node IDs;
- last activated checkpoint ID, scene reference and authored spawn identifier;
- any player transform fields explicitly approved for checkpoint restoration.

Use Godot's `user://` storage. Save writes must be validated and protected against partial writes (temporary file then replace/rename). Loading must reject unsupported future schema versions and malformed or inconsistent data without crashing or silently granting rewards. Provide a safe new-campaign path when no valid save exists.

### 3.6 Save triggers

The implementation should centralise save requests and persist at safe state boundaries, not every frame. Candidate triggers:
- checkpoint activation;
- successful mission completion/reward commit;
- discovery reward claim;
- occupation selection;
- mastery node purchase;
- explicit return-to-menu / quit flow when that flow is later wired.

Autosave cadence and whether manual save slots exist are open product decisions (see Section 8).

## 4. Architecture boundaries

Expected components (names may be refined during implementation, responsibilities must remain separate):

- `MissionDefinition`: immutable authored mission data.
- `MissionObjectiveDefinition`: objective type and target identifiers.
- `MissionManager`: registry, unlock evaluation, active mission and lifecycle transitions.
- `MissionProgress`: serialisable per-campaign mission/objective state.
- `CheckpointDefinition` / `CheckpointManager`: authored checkpoint registration and activation.
- `CampaignSaveData`: versioned serialisable data contract.
- `SaveManager`: validation, encode/decode, atomic disk write and restore orchestration.

Existing runtime components should expose explicit save/restore APIs rather than allowing `SaveManager` to mutate private fields directly. At minimum, this applies to `CharacterProgression`, `OccupationController` and `OccupationAbilityRuntime`.

Restore ordering must be deterministic:
1. validate and decode save data;
2. initialise campaign and player scene;
3. restore progression and occupation selection;
4. restore mastery points/nodes after the occupation is established;
5. restore mission/objective state and reward ledgers;
6. resolve and place the player at the validated checkpoint;
7. resume gameplay only after all required state has been restored.

The same save must not be applied twice to the same live campaign instance.

## 5. Acceptance criteria

1. Mission definitions load and validate; duplicate IDs, missing prerequisites and dependency cycles are rejected with actionable errors.
2. Prerequisite chains unlock in the correct order and cannot be bypassed by starting a locked mission.
3. All supported objective types progress from explicit events; repeated events do not over-count or complete an objective twice.
4. A mission can transition to completed only once; a second completion/replay cannot grant duplicate XP.
5. Mission XP is not awarded before completion; successful completion claims its stable XP source once through `CharacterProgression`.
6. Discovery XP is separately claimable once and does not require mission completion.
7. A checkpoint activation stores a valid checkpoint identity and requests persistence; invalid checkpoint references are rejected.
8. Save/load round-trip preserves mission states, objective counts, reward claim IDs, XP/level/claimed-source ledger, occupation selection and mastery ledger.
9. Loading restores the checkpoint and all progression state in the documented deterministic order.
10. A malformed, truncated or unsupported-version save does not crash, corrupt the live campaign or issue rewards; a new-campaign recovery path remains available.
11. Writes are atomic from the application's perspective; an interrupted write must not replace the last valid save with a partial file.
12. Automated tests cover mission lifecycle, prerequisites, objective idempotency, duplicate reward protection, checkpoint validation, save round-trip, corrupt data and version handling.
13. Existing M1/M2/M3/M4 regression suites continue to pass.
14. Documentation records exact Godot commands, commit SHA, test counts, warnings/errors and verification boundaries. No Android/release claim without separate evidence.

## 6. Exclusions

- No mission UI, journal, map UI, results screen, dialogue UI or cutscene system.
- No authoring of all eight chapters' mission catalogue or new story content.
- No Ashenbrook environment / vertical-slice production; that belongs to the later vertical-slice milestone.
- No new combat, enemy AI, boss, occupation ability or mastery effects.
- No equipment/inventory, vendor economy, Ashen Marks, Echo Dust or Soul Legacy runtime grants.
- No cloud saves, accounts, multiplayer, online services or cross-device synchronisation.
- No Android/release verification claim from desktop tests.

## 7. Test strategy

Create focused headless suites for mission definitions/registry, lifecycle/objectives, reward transaction, checkpoint validation and save/load. Use temporary test save paths injected into `SaveManager`; tests must not overwrite a developer's real `user://` campaign. Add a single integration test that:
1. starts a new campaign;
2. unlocks and starts a fixture mission;
3. advances objectives with duplicate events;
4. activates a fixture checkpoint;
5. completes the mission and claims XP;
6. serialises and reloads the campaign into a fresh test instance;
7. verifies mission state, checkpoint, XP and reward ledger;
8. attempts duplicate completion and confirms no extra XP.

Run all existing M1–M4 regression suites after the new tests.

## 8. Decisions requiring user approval before implementation

These choices affect player-facing behaviour and must not be silently assumed:

1. **Save slots:** recommended default is one automatic campaign save slot. Do you want one slot or multiple campaign slots?
2. **Resume point:** recommended default is resume at the last activated checkpoint, preserving completed objectives and mission progress saved at the latest safe save boundary. Should an active mission resume exactly where it was, or restart from its last checkpoint?
3. **Checkpoint recovery health:** should checkpoint respawn restore full health, restore the saved health value, or use another rule?
4. **Death and mission state:** should death return to the last checkpoint while preserving objective progress, or reset the current mission's in-progress objectives?
5. **Manual save:** recommended default is autosave only, with no manual save/load UI in this milestone. Confirm whether that is acceptable.

Until these are approved, the architecture and acceptance criteria may be reviewed, but gameplay implementation must not begin.

## 9. Handoff

After approval, implement this as one coherent M5-001 source milestone on `development/godot-4.7.2-foundation`. ChatGPT remains the sole source writer for the task; Antigravity performs verification only after the exact source commit is pushed. Do not create branches, force-push, merge to `main`, or modify preserved legacy branches.
