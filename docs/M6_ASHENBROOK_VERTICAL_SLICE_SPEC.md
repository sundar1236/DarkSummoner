# M6-001 — Ashenbrook Vertical Slice Specification

**Status:** Draft ready for user review; not approved for M6-002 implementation.  
**Branch:** `development/godot-4.7.2-foundation`  
**Specification base:** `5c06c51b48c150eec5874024d2b26eceaebd3850`  
**Design authority:** `docs/DECISIONS.md`, approved campaign design, `docs/DEVELOPMENT_PLAN.md`.  
**Scope:** Design/readiness only. No gameplay code, scenes, assets or balance changes are authorised by M6-001.

## 1. Purpose and slice boundary

M6 is a compact, connected, playable Chapter 1 slice in Ashenbrook. It proves that the existing M1–M5 foundations can support authored exploration, settlement interaction, mission progression, optional content, a mini-boss, a guaranteed reward and persistent checkpoint recovery.

This is a **slice of Chapter 1**, not the complete Chapter 1 campaign. It must not contain the Hunter capture finale, Chapter 2 awakening, occupation selection or occupation-specific campaign abilities.

### Included

- One compact Ashenbrook frontier-settlement hub and its connected woodland outskirts.
- One main mission, one sequentially available side mission and one optional Forgotten Soul discovery.
- Hollow Crawler and Gloom Hound ordinary enemy encounters.
- Hollow Stag mini-boss in a distinct clearing.
- One guaranteed, deterministic equipment reward; no random drop dependency.
- Essential NPC interaction, dialogue, objective feedback and a minimal journal/objective view.
- One authored checkpoint, autosave, death recovery, application restart and save/reload.
- A separate test-only arena for independently testing all three occupations.

### Excluded

- The complete Chapter 1 mission catalogue and its Hunter finale.
- Chain Executioner, optional Memory Keeper encounter and other later Chapter 1 encounters.
- Chapter 2, predecessor awakening scene, occupation choice or occupation-specific campaign abilities.
- Other chapters, large open-world traversal, procedural generation, multiplayer, cloud saves, monetisation and online services.
- Final art, final animation, final audio, voice acting, final VFX and licensed asset imports before provenance review.
- Final combat/equipment balance values where no approved value exists.
- Android release signing, store validation or claims of device/release verification.

### Provisional session target

The vertical-slice playthrough target is **10–15 minutes**. The full Chapter 1 production target is **90–110 minutes**. Measure actual completion time during M6-003; report the slice and full-chapter targets separately.

## 2. Canon and narrative constraints

The slice must preserve these established facts:

- Chapter 1 is **The Life Before Darkness**, set in Ashenbrook.
- The protagonist is unnamed in this design, is pre-awakening, and has the shared innate talent **Communion with Forgotten Souls**. This is not the Soul Binder occupation.
- The protagonist's central motivation is freedom. The hidden organisation has erased identity/memory and experimented to suppress/control unusual potential. Do not reveal the organisation's complete hierarchy or founders here.
- Eira investigates independently after Chapter 1. She may appear in Ashenbrook as an investigator, but must not become a permanent companion or solve the investigation for the player. Her deeper relationship with the protagonist remains undefined.

### Approved Chapter 1 campaign baseline

The approved main-mission sequence is:

1. **The Unfinished Battle**
2. **A Place to Call Home**
3. **The Missing**
4. **Beyond the Watch**
5. **Voices Beneath Stone**
6. **The Records That Changed**
7. **The Abandoned Outpost**
8. **No Way Back**
9. **The Hunter**

The Ashenbrook slice's main mission is **The Missing**, Chapter 1 main mission 3. The slice begins after the first two main missions have established the settlement and the protagonist's connection to it; do not present The Missing as the opening mission of the full chapter. **The Unfinished Battle is main mission 1**, not Daren's optional side mission.

The approved settlement outcome is **Direction B**: Ashenbrook survives the Hunter's capture event, but the settlement is changed by it. Do not destroy the settlement or treat its people as entirely lost.

Daren is Ashenbrook's **blacksmith and equipment contact**. His established personal thread concerns a missing family member, while his workshop and the settlement's ability to endure are important to the local story. Do not replace this with an invented recovered-weapon quest or relabel The Unfinished Battle as a side mission.

The full Chapter 1 reward progression is documented qualitatively: basic weapon/starter equipment from the settlement; the first meaningful equipment upgrade in the wilderness; a memory-related crafting material at a shrine; a rare upgrade material and experimental-equipment clue at the abandoned outpost; and a unique accessory or special crafting component from the optional Memory Keeper encounter. The Hunter finale is a story capture event, not an ordinary boss-loot payout. Exact item identities, stats, rarity and mission-level reward values remain open.

- Daren, Mira, Garran, Orven and Tovin are established supporting-character names in the Chapter 1 draft. Do not assign unapproved biographies, fates or relationship labels.
- Forgotten Souls communicate through memories, impressions and clues. They do not become a permanent combat party.
- The predecessor is not a permanent companion/master and must not fight for the protagonist or solve the slice's problems.
- The Stillness must not be identified as an established entity before Chapter 8. Do not add its name, motives or direct dialogue to Ashenbrook.
- The Hunter remains an independent elite operative and the Chapter 1 major boss, not the Hollow Stag. The Hunter's capture sequence belongs to the full Chapter 1 finale, outside this slice.
- No occupation is selected, unlocked or secretly inferred during this slice. Chapter 2 remains the explicit selection point.

The Forgotten Soul dialogue and memory imagery recovered from the earlier Chapter 1 draft are recorded in Section 6. Preserve that wording and imagery; do not expand the encounter into an explanation of the organisation or the late-game entity.

## 3. Player journey and environment contract

### Route

1. **Ashenbrook settlement edge / entry:** load the player at the authored settlement checkpoint. Establish a compact hub with readable paths, a small number of interactable NPCs and a clear route into the woodland.
2. **Settlement investigation:** speak with the main-mission contact and Eira. Inspect authored clues related to the disappearances and altered/missing names. The player can leave and return without losing objective progress.
3. **Woodland approach:** follow physical evidence from the settlement into a bounded forest route. Introduce the Hollow Crawler in a controlled encounter.
4. **Optional branch:** a short side path contains the Forgotten Soul discovery. The player can return to the main route without a one-way lock. Discovery state and its one-time claim persist.
5. **Deeper woodland:** a Gloom Hound encounter tests a different pressure pattern and the player's dodge/positioning.
6. **Hollow Stag clearing:** a readable arena with space for approach, telegraph recognition, collision-safe movement and recovery. Defeating the Stag completes the main mission's combat gate.
7. **Return to settlement:** a connected return route leads to the settlement. The main mission resolves with evidence that the disappearances are organised, without resolving the entire Chapter 1 conspiracy. The side mission becomes available from the hub and can be completed as a separate activity.

No fast travel is required. The route should use clear landmarks and natural visual framing rather than relying only on a minimap.

### Environment zones

| Zone | Required content | Functional purpose |
|---|---|---|
| Settlement edge | Entry checkpoint, hub landmarks, NPC interaction points | Orientation, mission start, safe return |
| Settlement lane | Main-mission contact, Eira, one side-mission contact | Dialogue and interaction tests |
| Woodland threshold | Path boundary, first combat space, clue props | Transition from safe hub to combat |
| Forest trail | Cover/obstacles, Hollow Crawler encounter | Movement, collision and basic combat |
| Forgotten Soul alcove | Distinct discoverable marker/prop, safe interaction radius | Optional discovery and one-time reward claim |
| Deep-wood clearing | Gloom Hound encounter and approach route | Enemy variety and dodge test |
| Stag arena | Bounded combat space, boss spawn and clear telegraph sightlines | Mini-boss mechanics and recovery |
| Return path | Readable route back to hub | Mission resolution and side activity |

The level is one connected scene for the first implementation unless Godot profiling or scene-size constraints demonstrate a concrete need to split it. If it is split, transitions must preserve the same player/campaign state contract verified by M5-002.

### World interaction requirements

- A single consistent interaction input is used by keyboard/gamepad and touch UI.
- Interactable objects expose stable IDs and explicit interaction signals; mission logic must not depend on display text.
- The player receives a nearby interaction prompt, a dialogue panel for authored conversations and an objective update when the action succeeds.
- Interaction range, facing tolerance and UI safe-area placement are tunable. Exact distances are prototype parameters, not final design values.
- Dialogue choices must not secretly change occupation, remove endings or contradict approved campaign decisions.
- A completed one-time interaction remains completed after death and application restart.

## 4. Main mission — “The Missing” (Chapter 1 main mission 3)

**Category:** Main.  
**Availability:** Available at the beginning of the M6 slice segment, after Chapter 1 main missions 1 and 2 are complete.  
**Purpose:** Introduce Ashenbrook, the disappearances, Eira's independent investigation, first hostile woodland contact and the Hollow Stag mini-boss.

The title and its position as Chapter 1 main mission 3 follow the approved nine-mission Chapter 1 sequence above.

### Objective sequence

1. **Speak with the settlement contact.** Establish that people have gone missing and that the settlement's accounts of them are incomplete. The precise speaker-to-objective mapping and final dialogue still require reconciliation with the authored mission script; do not invent a new settlement contact.
2. **Meet Eira and inspect the records/clues.** Eira shares evidence she found independently. She does not join the player as a follower. The player identifies a physical lead toward the woodland.
3. **Investigate the woodland trail.** Reach the authored trail trigger and defeat the Hollow Crawler blocking the route.
4. **Follow the deeper trace.** Reach the next evidence marker and defeat the Gloom Hound. The encounter should be avoidable only if the final mission design explicitly allows a bypass; the initial test contract assumes the enemy must be defeated.
5. **Reach the Stag clearing.** Trigger the Hollow Stag encounter only after the prior main objectives are complete.
6. **Defeat the Hollow Stag.** The Stag is a mini-boss/territorial corrupted victim, not a major campaign boss. Its defeat opens the return route or allows the player to leave the clearing.
7. **Report back.** Return to the settlement and speak to the mission contact. Resolve this slice's disappearance lead as evidence of deliberate removal/erasure, not a complete rescue or conspiracy reveal.

### Completion and failure

- The mission completes only after the Hollow Stag is defeated and the player reports back.
- Death is not mission failure. The player respawns at the latest activated checkpoint and retains completed objectives.
- Leaving the area, closing the game or changing scenes must not reset accepted mission progress.
- No timed failure, permanent NPC death or irreversible dialogue branch is included in the first slice.
- The player cannot complete the mission by repeatedly triggering the same enemy death/interact event.

### Dialogue beats

- Settlement contact: concern about disappearances and inconsistent records; avoid exposition dumps.
- Eira: independent evidence, a clear reason for her own investigation, and a respectful boundary that she is not a companion.
- Forgotten Soul: brief fragmented memory/clue, potentially using “Don't let them take the names”; no full explanation.
- Return conversation: confirms the evidence is serious and unresolved. Do not identify the Stillness or disclose the Hunter's full role.

The Forgotten Soul dialogue is preserved in Section 6. The settlement contact's exact mission dialogue and speaker-to-objective mapping remain open until copied from the authored Chapter 1 script; do not fabricate missing lines.

## 5. Daren optional side-story — title and objective sequence pending source reconciliation

**Category:** Optional side content.  
**Availability:** After the player has access to the Ashenbrook settlement hub.  
**Established character facts:** Daren is the settlement blacksmith and equipment contact. His personal thread concerns a missing family member; the workshop and the settlement's ability to endure are important to his story.

**Important correction:** **The Unfinished Battle is Chapter 1 main mission 1. It must never be used as the title or implementation identity for Daren's optional side mission.**

The earlier approved Chapter 1 notes establish Daren's role and the missing-family/workshop thread, but the exact optional side-mission title, objective steps, location, dialogue and reward have not yet been recovered in the active campaign Markdown. Keep this as a blocked content dependency rather than inventing a weapon-recovery objective.

Implementation must wait until the precise authored side-story entry is located or the user approves a replacement. The mission remains optional and cannot gate Chapter 1 main-story completion. It must use a stable reward ID and one-time claim. Its XP must come from the approved campaign optional side-mission/chain pool of 2,400 XP; this slice's allocation remains open.

## 6. Forgotten Soul discovery — candidate: “The Names Beneath”

**Category:** Optional discovery/exploration.  
**Location:** Forgotten Soul alcove on the optional woodland branch, between the forest trail and the deep-wood clearing.

### Interaction contract

- The discovery is visible through a distinct environmental cue and a subtle audio/visual placeholder signal; no final VFX/audio is required in M6-001.
- The player approaches and interacts once. Communion with Forgotten Souls reveals a short memory fragment, not a controllable spirit.

### Recovered Chapter 1 dialogue and memory clues

The earlier Chapter 1 draft records this exchange. Preserve the wording and order:

- Forgotten Soul: **“Don't let them take the names.”**
- Protagonist: **“You can hear me?”**
- Forgotten Soul: **“Apparently.”**
- Forgotten Soul: **“They said no one would remember.”**
- Protagonist: **“I don't know who you are.”**
- Forgotten Soul: **“Then remember what I say.”**

The associated memory imagery includes a **lantern**, a **covered carriage**, **escorted people**, and a **symbol on a metal container**. Present these as fragmented memory impressions, not a complete exposition scene. The discovery title **“The Names Beneath”** remains a working label unless the original authored entry confirms it as final.

- The discovery records a stable ID such as `ashenbrook_names_soul_01`.
- Discovery can be found before or after the main mission's Hollow Stag encounter; it is not a mission prerequisite.
- The memory can be revisited from a journal/history entry if that UI is approved, but the reward claim remains one-time.
- Do not grant an unapproved Soul Legacy stat, mastery point or combat ability. Any XP amount must be approved as part of the Chapter 1/optional XP allocation.

## 7. Enemy and mini-boss encounter contracts

All final health, damage, speed, cooldown, range and reward values remain **open until playtested**. Existing M2 greybox values are reusable test defaults only; they are not automatically appropriate for Chapter 1.

### Hollow Crawler — ordinary enemy

- Role: introductory close-range pressure enemy; teaches target acquisition, automatic basic attacks, spacing and dodge timing.
- Behaviour: approach the player, enter a readable telegraph, perform one discrete close-range attack, recover, then resume pursuit.
- Telegraph: clear wind-up pose/primitive indicator with enough time for a new player to react.
- Arena: one enemy in a controlled space, with no overlapping enemy telegraphs on first contact.
- Required tests: acquisition, chase, telegraph, one attack resolution, recovery, death, objective event emitted once.

### Gloom Hound — ordinary enemy

- Role: faster pursuit/approach pressure that contrasts with the Crawler; tests repositioning and dodge timing.
- Behaviour proposal: shorter approach cycle and a committed lunge/charge with a visible wind-up and recovery. Do not implement a second attack until the first is readable and balanced.
- Telegraph: direction/landing path must be visible and not rely on colour alone.
- Arena: sufficient lateral room to dodge; avoid placing the first Hound in a narrow collision trap.
- Required tests: target validity, lunge/attack resolves once, collision boundary, dodge interaction, recovery and one death objective event.

### Hollow Stag — mini-boss

- Narrative role: a territorial woodland victim corrupted/altered by the wider events. It is not the Chapter 1 major boss and must not be presented as an intelligent mastermind.
- Encounter role: first authored multi-phase-feeling mini-boss test, but keep the initial implementation to a small, deterministic pattern set.
- Approved prior direction: a territorial forest mini-boss with telegraphed charge attacks.
- First-pass pattern set from the existing encounter proposal: **Antler Rush**, **Ground Rend**, **Branch Sweep** and **Predator’s Circle**. Treat these as the intended four-move design baseline; exact sequencing, telegraph durations, damage, cooldowns, hitboxes and recovery windows remain prototype-tuning tasks. Each move must have a distinct readable tell and collision-safe counterplay. Do not implement them as unavoidable overlapping attacks.
- State flow: INTRO/IDLE → TELEGRAPH → CHARGE/ATTACK → RECOVERY → REPOSITION/CHASE; death disables attacks and emits exactly one defeat event.
- Player counterplay: observe the wind-up, move laterally or dodge, punish during recovery. Do not require a specific occupation ability.
- Arena: bounded but not cramped; clear sightline to the Stag; no lethal environmental hazards in the first test.
- Boss-control resistance follows the approved global combat rules. The Stag may resist control, but do not invent immunity values.
- Required tests: phase/state transitions, telegraph visibility/state, charge direction, collision safety, one damage resolution per attack, recovery window, death cleanup, one mission event, checkpoint recovery during encounter.

## 8. Reward and progression contract

### Approved constraints

- Chapter 1 total main-story XP budget: **850 XP**. This is the chapter budget, not an approved per-mission allocation.
- Side missions/chains share **2,400 XP** across the full campaign's optional budget. No per-slice side-mission amount is approved.
- Optional exploration/memory sites share **1,500 XP** across the campaign; optional elite/challenge rooms share 975 XP.
- Main-story-only progression must remain viable; no random drop, optional mission or grinding requirement may block story completion.
- Equipment has four approved slots: Weapon, Armour, Focus and Relic; 60 equipment entries; Common, Uncommon, Rare, Epic and Legendary tiers; deterministic upgrade ranks 0–5. Exact item catalogue/base stats and vendor prices remain open.
- The first usable equipment progression is guaranteed in Chapter 1. Do not assume an exact item stat line or vendor price.
- The established qualitative Chapter 1 reward path is: settlement basic weapon/starter equipment; wilderness first meaningful equipment upgrade; shrine memory-related crafting material; abandoned outpost rare upgrade material plus an experimental-equipment clue; optional Memory Keeper encounter unique accessory or special crafting component. The Hunter finale is a story capture event, not ordinary boss loot. Exact catalogue entries and stats remain open.
- No premium currency, durability tax, gear-score gate or pay-to-progress mechanic.

### Slice reward proposal

- Main mission: one deterministic first-clear reward transaction, with its XP amount allocated from the 850 XP Chapter 1 total after the full Chapter 1 mission budget is reconciled.
- Side mission: one deterministic optional reward transaction; XP amount drawn from the approved 2,400 XP side-mission/chains campaign pool after allocation approval.
- Forgotten Soul: one discovery claim with no stat/ability effect unless separately approved; its XP amount is open.
- Guaranteed equipment: a deterministic first usable Chapter 1 item. Proposed slot is Weapon for immediate readability, but slot, item identity, rarity and stats require approval against the complete Chapter 1 gear path.
- No random equipment drop is needed to pass the main mission.
- Reward IDs must be stable and unique, e.g. `mission:ashenbrook_missing`, `side:ashenbrook_daren_optional_thread`, `discovery:ashenbrook_names_soul_01`, `equipment:chapter1_first_weapon`.

**Blocking dependency:** the active branch currently has no production item database/inventory/equipment runtime files. The approved four-slot design is in `docs/DECISIONS.md`, but exact item catalogue/stats remain open. M6-002 must not implement an arbitrary equipment schema or silently replace the four-slot contract. Approve the first guaranteed item's identity/stats and minimal inventory/equip persistence before implementing the reward grant.

## 9. Occupation test arena

This is a separate test scene and is not part of the Chapter 1 campaign route.

- Create three isolated test runs/fixtures, one each for Soul Binder, Shadow Assassin and Shadow Mage.
- Each run starts from a fresh test campaign/player fixture and explicitly unlocks/selects that one occupation in test-only setup.
- Do not allow the production Ashenbrook scene to call `unlock_selection()`, select an occupation or write an occupation selection to the campaign save.
- Reuse the existing occupation definitions, four-slot loadout runtime, ability runtime, mastery ledger and enemy health/control hooks.
- Use labelled greybox targets: single-target, line, area, controllable ordinary enemy and boss-resistant enemy.
- Test baseline ability availability and the approved mastery-gated enhancements independently. Do not assume an unverified extension hook is complete.
- Validate the three occupation kits independently; do not implement campaign switching or allow cross-tree mastery purchases.
- The arena must not grant campaign XP, equipment, story mission progress or persistent campaign rewards.

## 10. Repository inventory and readiness audit

Inventory below is based on source/document inspection at the M6-001 base revision. “Exists” means a file/resource was found in the active branch; it does not imply new Godot verification during this design task.

| Area | Existing files/resources | Reusable capability | Gap for M6 |
|---|---|---|---|
| Project/startup | `project.godot` | Godot 4.7 project, Mobile renderer, landscape viewport, M2 startup scene | Change startup to Ashenbrook only after integration; keep M1/M2 test scenes |
| Player | `scenes/player/player.tscn`, `scripts/player/player_controller.gd` | CharacterBody3D, camera-relative movement, dodge, health, combat, progression/occupation nodes | Authored Chapter 1 player presentation and scene wiring |
| Camera/input | `scenes/camera/follow_camera.tscn`, `scripts/input/player_input_adapter.gd`, `scenes/ui/touch_controls.tscn` | Existing follow camera and keyboard/gamepad/touch adapter | Scene composition, safe-area check in new level |
| Combat | `scripts/combat/player_combat_controller.gd`, `scripts/combat/health_component.gd`, `scripts/combat/damage_packet.gd` | Auto target/basic attack, typed damage, health/barrier/mitigation | Enemy-specific tuning, attack readability and encounter telemetry |
| Enemy | `scenes/enemies/greybox_melee_enemy.tscn`, `scripts/enemies/enemy_controller.gd` | Reusable IDLE/CHASE/TELEGRAPH/ATTACK/RECOVERY/DEAD melee AI; timed root/slow/mark/pull hooks | Crawler/Hound scene variants and dedicated Hollow Stag controller/patterns |
| Occupations | `scripts/occupations/occupation_controller.gd`, `scripts/occupations/occupation_ability_runtime.gd`, `scripts/abilities/ability_controller.gd` | Three occupation definitions, loadout/activation and mastery runtime | Separate test arena and complete isolated occupation probes |
| Progression | `scripts/progression/character_progression.gd` | XP/level cap, unique XP source claims and mastery-point awards | Approved per-mission XP allocation and reward UI |
| Missions | `scripts/missions/mission_definition.gd`, `scripts/missions/mission_objective_definition.gd`, `scripts/missions/mission_manager.gd` | Resource definitions, prerequisite graph, one active mission, event objectives, first-clear reward and state export/restore | Authored mission resources, event bridge, stable event de-duplication, journal/objective UI |
| Checkpoints/save | `scripts/checkpoints/checkpoint_definition.gd`, `scripts/checkpoints/checkpoint_manager.gd`, `scripts/campaign/campaign_runtime.gd`, `scripts/campaign/checkpoint_spawn_marker.gd`, `scripts/save/save_manager.gd` | One-slot autosave, validation/backup, checkpoint routing, full-health recovery, objective and player-state preservation | Ashenbrook initial checkpoint, multi-scene definition registration and restart/death integration |
| Current test scenes | `scenes/arenas/m1_test_arena.tscn`, `scenes/arenas/m2_combat_arena.tscn` | Verified movement/combat arenas; M2 includes player, enemies, camera, touch controls and checkpoint marker | Ashenbrook campaign scene and occupation test arena |
| UI | `scenes/ui/touch_controls.tscn`, debug overlays | Touch controls and development telemetry | Interaction prompt, dialogue panel, mission/objective display, discovery feedback |
| Equipment | `docs/DECISIONS.md` | Approved four-slot design direction and progression constraints | No production item database, inventory/equipment runtime or item catalogue found in active branch |
| Assets | `docs/ASSET_LICENSES.md` | Licence register and candidate pack names | No third-party assets imported; exact pack versions/licences not verified |
| Tests | `tests/m1_foundation_tests.gd`, `tests/m2_combat_tests.gd`, M3/M4/M5 suites | Broad regression foundation; M5 objective/save/recovery coverage | M6 scene composition, interaction, event dedupe, enemy/boss, rewards and full journey tests |

### Important implementation findings

1. `CampaignRuntimeController.mission_definitions` is initially empty. No Ashenbrook mission resource registry is currently authored.
2. `CampaignRuntimeController` currently registers only the `m2_arena_start` checkpoint and its M2 scene. M6 must define an Ashenbrook initial checkpoint and a safe way to register all authored checkpoint definitions/markers without clearing valid definitions during a scene transition.
3. `MissionManager` supports only one active mission. The proposed sequential side-mission unlock avoids expanding that contract in the first slice.
4. `MissionManager.record_objective_event()` clamps objective counts but has no stable event-ID ledger. A repeated event can still over-count a partially completed objective. M6 needs one-shot event emitters and/or an idempotent event-ID contract, with save/reload tests.
5. `SaveManager` serialises mission state against the currently registered definition set and uses schema version 1. The M6 content registry must be available before loading an existing save. If the serialised mission/event shape changes, add a deliberate schema migration and preserve the invalid-save non-overwrite rule.
6. The existing enemy controller has a reusable melee state machine and boss control resistance, but no authored Stag charge pattern or boss phase controller.
7. The M2 arena's greybox values are test defaults, not approved Ashenbrook balance values.
8. The project has no production dialogue, interaction, quest journal, item inventory or equipment UI system in the active branch.
9. `ASSET_LICENSES.md` records candidate packs but no imported assets. Verify the exact licence included with the exact downloaded pack before use.

## 11. Asset and presentation requirements

### Visual target

- Fully 3D stylised dark fantasy, premium low-poly rather than toy-like.
- Angled top-down camera, landscape 16:9 primary composition and responsive landscape layouts.
- Ashenbrook should read as a frontier settlement at the edge of an old woodland; use environmental storytelling and clear landmarks.
- Keep the player/enemy silhouettes, telegraphs and interaction targets readable at mobile resolution.

### Required authored asset categories

- Terrain/ground modules, forest floor, path edges and settlement ground.
- Modular settlement buildings, fences, gates, props, crates, tools and readable landmarks.
- Woodland trees, rocks, roots, shrubs and obstacle props.
- Player placeholder and NPC placeholders for the settlement cast.
- Hollow Crawler, Gloom Hound and Hollow Stag models/animations.
- Forgotten Soul marker/alcove prop.
- Simple telegraph and hit feedback placeholders.

### Licence and import gate

- Use primitive greybox geometry until a chosen pack's exact licence is checked.
- Prefer CC0 art and MIT/BSD/Apache code. CC-BY requires tracked attribution. Do not use unclear/restrictive packs without explicit approval.
- For every imported item, record source URL, creator, exact pack/version, download date, licence file, attribution, modifications, import format and in-game use in `docs/ASSET_LICENSES.md`.
- Do not infer a licence from a publisher's general website or another pack.
- No external asset import is part of M6-001.

### Performance readiness

Performance target: **30 FPS minimum, 60 FPS recommended** on the agreed minimum-tier Android hardware. The precise device class and measurable memory/load-time budgets remain open. M6-002 should add profiling counters and measure scene frame time, draw calls, visible lights/shadows, texture memory and load time on a physical device. Do not claim the target is met until the minimum-tier device is named and tested.

## 12. Save, checkpoint and reward integration

### Required lifecycle

1. Start a new campaign in Ashenbrook and activate its authored entry checkpoint.
2. Register all mission definitions before save validation/load.
3. Start the main mission and persist its active state.
4. Persist each objective progress update at a safe boundary; do not write every frame.
5. Activate any later checkpoint only after its marker is registered in the active scene.
6. On death, route to the last activated checkpoint, restore full health, clear transient dodge state and preserve objective progress.
7. On scene replacement, preserve progression/occupation/mastery ledgers through the already-verified pre-free snapshot flow.
8. On application restart, load the validated save, restore mission/checkpoint/player state in deterministic order and resume at the saved checkpoint.
9. Claim each mission/discovery/equipment reward once using stable IDs; a failed save must roll back the reward transaction.
10. A malformed/unsupported save must not be overwritten by silently creating a new campaign.

### Required technical additions

- Ashenbrook checkpoint definition and spawn marker with stable IDs.
- Multi-checkpoint registration that does not erase the registry when the current scene changes.
- Content registry initialisation before `SaveManager.load_campaign()`.
- Stable event IDs or equivalent deduplication for kill/interact/discovery events; save the dedupe state if required for partial objectives.
- Explicit schema migration if the mission/event save shape changes from schema version 1.
- Reward transaction tests for save failure, duplicate completion, duplicate interaction, duplicate discovery and application restart.

## 13. Test and acceptance plan

### Automated suites to add

- `tests/m6_001_ashenbrook_scene_tests.gd`: scene resources load, required nodes/groups exist, player/camera/input/touch composition, checkpoint marker registration and no occupation selection in campaign.
- `tests/m6_002_interaction_mission_tests.gd`: interaction range/one-shot event, mission prerequisite order, main/side lifecycle, objective event ID dedupe, duplicate event and objective clamp, dialogue completion hooks.
- `tests/m6_003_ashenbrook_enemy_tests.gd`: Crawler/Hound state transitions, attack once, telegraph state, Stag charge/collision/recovery, death cleanup and one defeat event.
- `tests/m6_004_reward_save_tests.gd`: guaranteed item grant, XP source IDs, reward rollback, save/reload, duplicate claim protection, corrupt-save non-overwrite and checkpoint restore.
- `tests/m6_005_occupation_arena_tests.gd`: independent fresh fixtures for Soul Binder, Shadow Assassin and Shadow Mage; no campaign occupation selection side effects.
- `tests/m6_006_vertical_slice_flow_tests.gd`: end-to-end mission → discovery → boss → return → side mission → reward → death/restart recovery.

These are proposed filenames; reuse or consolidate existing test files if repository conventions make that clearer. The assertions and acceptance conditions are mandatory even if filenames change.

### Required Godot verification after implementation

For each bounded M6-002 integration commit, Antigravity must report exact branch/HEAD and run:
- Godot 4.7.2 headless import.
- `--check-only` for every changed/new GDScript.
- Focused new M6 suite(s) and all relevant M1–M5 regression suites.
- Editor startup and a windowed Ashenbrook smoke run.
- Focused runtime probes for interaction, mission progression, enemy telegraphs, boss attacks, save/reload and death recovery.
- Cleanup of test saves, backups, temporary files and generated test artifacts.
- Warnings/errors, exit codes, assertion totals and working-tree status.

M6-003 must additionally complete the full player journey, test all three occupations in the separate arena, measure performance on approved target hardware and classify Windows desktop, Android device, Android export and release evidence separately.

## 14. Bounded M6-002 implementation sequence

Each item is a separate coherent task/commit. Do not combine unrelated systems into a large untestable change.

| Order | Task | Scope and likely file targets | Acceptance gate |
|---|---|---|---|
| 1 | M6-002A — Ashenbrook scene and checkpoint foundation | New `scenes/campaign/ashenbrook_slice.tscn`, environment composition, player/camera/touch UI, authored checkpoint marker; update `CampaignRuntimeController` registration and startup only after tests are adapted | Scene loads, connected route bounds/collisions, checkpoint activates, M1/M2 scenes remain usable |
| 2 | M6-002B — Interaction, dialogue and mission event bridge | New interaction component/interface, interactable resources, prompt/dialogue/objective UI, authored mission resources; update MissionManager with stable event dedupe | Main mission starts/advances/completes once; side mission unlocks sequentially; interactions persist |
| 3 | M6-002C — Crawler/Hound encounter variants | New enemy scene variants/resources, telegraph presentation and tuning; reuse `EnemyController` where behaviour fits | Distinct roles, clear telegraphs, one attack/defeat event per action, dodge counterplay |
| 4 | M6-002D — Hollow Stag mini-boss | Dedicated boss controller/scene and arena composition; reuse HealthComponent/DamagePacket and approved boss resistance rules | Charge telegraph/collision/recovery/death tests; no occupation ability required |
| 5 | M6-002E — Reward and minimal equipment persistence | Only after approval of item identity/stats and inventory contract; implement four approved slots and deterministic reward transaction, save migration if required | Guaranteed item, no random-drop gate, equip/save/reload/duplicate claim tests |
| 6 | M6-002F — Forgotten Soul discovery and journal feedback | Discovery resource/interaction, memory presentation, one-time discovery claim and journal entry | Optional path, stable discovery ID, no permanent companion, no unapproved Soul Legacy effects |
| 7 | M6-002G — Separate occupation test arena | New isolated test scene and test fixtures for each occupation | All three tested independently; no campaign unlock/selection/save leakage |
| 8 | M6-002H — Full slice integration and regression closeout | Full journey wiring, UI polish within greybox scope, telemetry, tests and docs | Full M6-003 journey candidate passes before milestone acceptance |

The order may be adjusted only when a dependency is discovered and documented. Do not import final art during these greybox integration gates.

## 15. Open decisions and approval gates

The following are intentionally unresolved. M6-002 must not guess them.

| ID | Open decision | Why it matters |
|---|---|---|
| D1 | Confirm how the slice loads the already-completed first two Chapter 1 main missions before starting The Missing (main mission 3) | Several Chapter 1 mission-title variants exist in prior drafts |
| D2 | Locate/confirm Daren's optional side-story title and exact missing-family/workshop objective sequence; do not substitute The Unfinished Battle | The side-story catalogue has multiple draft threads; current mapping is provisional |
| D3 | Confirm the final discovery title and whether the recovered dialogue/memory fragment grants XP | Narrative canon and optional XP allocation |
| D4 | Confirm exact settlement contact for the main mission and final dialogue text for Eira/Daren | Avoid inventing cast relationships or dialogue |
| D5 | Allocate the Chapter 1 850 XP budget among missions/discovery and allocate the side mission from the 2,400 optional side-mission pool | Existing code needs concrete first-clear values |
| D6 | Approve the guaranteed first Chapter 1 equipment item's slot, identity, rarity and base stats | Four slots are approved, but item catalogue/stats are open and no item runtime exists |
| D7 | Approve minimal inventory/equipment persistence scope for the vertical slice | Required to make a guaranteed item a real usable reward |
| D8 | Confirm exact sequencing and numerical tuning of Antler Rush, Ground Rend, Branch Sweep and Predator’s Circle after prototype playtest | Four-move design baseline carried forward; exact mechanics/tuning remain open |
| D9 | Confirm whether the Forgotten Soul discovery can be replayed in a journal and what the player sees after discovery | Requires UI/content decision |
| D10 | Confirm minimum Android test device class and measurable memory/load-time budgets | Performance target is 30 FPS minimum / 60 FPS recommended; hardware-specific validation remains open |
| D11 | No open decision: duration targets carried forward | Vertical slice 10–15 minutes; full Chapter 1 90–110 minutes |

### Known conflict / correction

- The approved `DECISIONS.md` specifies **four** equipment slots: Weapon, Armour, Focus and Relic.
- No item database/inventory implementation was found in the active branch during this audit. The vertical slice must follow the four-slot approved decision; do not implement a six-slot system based on any unrelated/older draft.
- The approved Chapter 1 sequence is The Unfinished Battle; A Place to Call Home; The Missing; Beyond the Watch; Voices Beneath Stone; The Records That Changed; The Abandoned Outpost; No Way Back; The Hunter. The Missing is main mission 3. The Unfinished Battle is main mission 1, never Daren's side mission.
- The Chapter 1 total XP budget is approved at 850, but per-mission allocations are not. Do not assign arbitrary XP values.

## 16. M6-001 completion checklist

- [x] Read repository rules, decisions, implementation status, active task and development plan.
- [x] Confirmed M5-002 closeout evidence and current branch base.
- [x] Inspected player, combat, enemy, mission, checkpoint, campaign, save, progression and occupation foundations.
- [x] Inspected current arena composition, touch UI, equipment design authority and asset register.
- [x] Identified exact reusable files, absent systems and integration risks.
- [x] Defined a bounded Ashenbrook route, mission/discovery/encounter contracts, reward constraints and test-only occupation arena.
- [x] Defined save/recovery dependencies, acceptance tests and implementation sequence.
- [ ] User approval of mission/narrative/reward/open-decision items.
- [x] Carried forward the established 10–15 minute slice target and 90–110 minute Chapter 1 target.
- [x] Carried forward the 30 FPS minimum / 60 FPS recommended Android performance target; minimum-tier device remains to be named.
- [x] Carried forward the four-move Hollow Stag design baseline; numerical tuning remains for prototype.
- [ ] M6-001 accepted; M6-002 authorised.

**M6-001 remains a design draft pending user review. No gameplay implementation is authorised by this document alone.**
