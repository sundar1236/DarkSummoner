# Implementation Status

**Active branch:** `development/godot-4.7.2-foundation`  
**Current HEAD:** `a28a53c372ab28ece3347e367158c25271c873e7`  
**Latest gameplay-source corrective commit:** `7dab0b319cea40e87f3de0c4d1e5dd201b70a9c3`  
**Engine baseline:** Godot `4.7.2.stable.official.ed1daf0bf`

## Current milestone

| Milestone | Status | Evidence / boundary |
|---|---|---|
| M0 Foundation | Closed | Windows editor/runtime verification recorded in historical handoff |
| M1 Player/camera/input | Closed | Windows static/editor/runtime; Android evidence is from later debug-build work, not a release claim |
| M2 Combat/enemies | Closed for documented scope | Windows static/editor/runtime and reported Android debug APK device verification; release signing/store remains unverified |
| M3 Occupation foundation/ability kits | Implemented; verification status varies by increment | Check exact source/verification evidence in historical handoffs and TESTING_AND_VERIFICATION |
| M4-001A Progression | Closed for documented scope | Windows desktop verification recorded |
| M4-001B Baseline + 36-node mastery | Closed for documented scope | Windows desktop verification recorded; Android/release not claimed |
| M5-001 Mission/save | Closed for documented scope | Windows desktop verification recorded |
| M5-002 Checkpoint recovery | Closed | Windows desktop: 12 suites / 421 assertions and 44/44 focused runtime probe |
| M6-002A Ashenbrook scene/perimeter | Closed | Windows desktop: 13 suites / 450 assertions; perimeter probe 12/12 |
| M6-002B interaction/event bridge | Closed | Windows desktop: 15 suites / 477 assertions; landscape runtime probe 17/17 |
| M6-002C Crawler/Hound variants | Closed | Windows desktop: 16 suites / 499 assertions; runtime probe 15/15 |
| M6-002D Hollow Stag | **Open — corrective verification pending** | Initial verification found 3 focused area-hitbox assertions failing, telegraph orientation drift and same-scene checkpoint cleanup gap. Corrective source/test changes committed; Antigravity must verify exact HEAD in ACTIVE_TASK |

## Current M6-002D corrective source state

- Stag joins the `checkpoint_transients` group.
- TELEGRAPH no longer rotates toward a moving target; the attack direction remains locked.
- Telegraph meshes are top-level and aligned to the locked move direction, avoiding inherited parent yaw/double rotation.
- Checkpoint recovery clears only explicitly marked transient nodes beneath the active scene, preserving player, mission state and authored geometry.
- Focused area-hitbox tests wait two physics frames after body transform assignment.
- Corrective source commits: `bc1b02b8242abd769f604d3e90edb2a6099d172a` and `7dab0b319cea40e87f3de0c4d1e5dd201b70a9c3`.
- Latest full branch verification target includes documentation-only commit `a28a53c372ab28ece3347e367158c25271c873e7`.

## Platform verification matrix

| Area | Windows desktop | Android device | Android export | Release / store |
|---|---|---|---|---|
| M1/M2 foundation | Verified | M2 debug APK device test reported | M2 debug export reported | Not verified |
| M3/M4/M5 | Verified for listed milestone scopes | Not claimed for each milestone | Not claimed for each milestone | Not verified |
| M6-002A/B/C | Verified | Not verified | Not verified | Not verified |
| M6-002D corrective | Pending | Not verified | Not verified | Not verified |

Do not transfer a device/export result from one milestone to another without verifying the exact tested commit and scope.

## Approved design coverage

- Eight-chapter canon and continuity are recorded in `GAME_DESIGN_BIBLE.md` and `CAMPAIGN_CONTENT_BIBLE.md`.
- Three occupations and all 36 approved mastery nodes are in `SYSTEMS_DESIGN_BIBLE.md` and `M4_MASTERY_EFFECT_MATRIX.md`.
- XP, equipment, Soul Legacy and global combat caps are in `SYSTEMS_DESIGN_BIBLE.md`, `DECISIONS.md` and detailed M4 specifications.
- Ashenbrook mission/scene integration is in `M6_ASHENBROOK_VERTICAL_SLICE_SPEC.md`.
- AI/dependency acceleration candidates are evaluation-only in `AI_TOOLING_AND_DEPENDENCIES.md`.

## Known open gates

- M6-002D Antigravity corrective verification.
- M6-002E reward/equipment work is blocked until first item identity/stats and minimal inventory/equipment persistence are approved.
- Remaining Ashenbrook narrative, XP allocation, side-story mapping and discovery reward details must be approved before implementation.
- Chapter 2–8 full mission/story content must be migrated into CAMPAIGN_CONTENT_BIBLE from approved earlier design work before those chapters are implemented.
- Third-party AI tooling, procedural generators, assets and plugins are not integrated until dependency admission checks pass.
- Android minimum-tier performance device/budgets and release signing/export/store verification remain open.
