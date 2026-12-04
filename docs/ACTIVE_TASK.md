# Active Task and Handoff

## M0-001 — Verify and complete Godot project foundation
- Owner: Antigravity (completed)
- Branch: `development/godot-4.7.2-foundation`
- Completion commit: `e9b235536b79507800e7900ed8b7cc86e2b2565b`
- Status: **Completed** — Godot 4.7.2 editor/import and Windows desktop runtime checks passed; Android toolchain inspected, with export/device blockers documented.

### Completion evidence
- Godot: `4.7.2.stable.official.ed1daf0bf`.
- Headless import, script static check, editor startup and minimal 3D scene runtime all exited with code 0. Full commands and observations are in [TESTING_AND_VERIFICATION.md](TESTING_AND_VERIFICATION.md).
- Windows runtime: Forward Mobile, Vulkan 1.2.142 on GeForce GT 710, 1280x720 landscape viewport, five rendered frames.
- Android APK export, Android device runtime, release validation, and Windows/iOS export remain unverified. The local Gradle toolchain mismatches are recorded in the test report.
- The M0 commit's test script read the default handheld orientation as 0 (landscape), but the committed `project.godot` did not explicitly persist that setting. This follow-up adds the explicit setting; Antigravity must re-import and rerun the smoke test before gameplay implementation. Do not describe this follow-up as locally runtime-verified until that check is recorded.

## M1-001 — Player, camera, movement and input foundation
- Owner: Antigravity (implementation and local Godot verification)
- Design/spec owner: ChatGPT
- Branch: `development/godot-4.7.2-foundation`
- Status: **Ready for implementation after the M0 configuration smoke-check below.**
- Scope: build the reusable player locomotion, angled top-down camera and cross-platform input foundation in a greybox test arena. One coherent feature, one commit, then push and report the SHA.

### Preflight gate — M0 configuration follow-up
- [ ] Pull this branch and confirm `project.godot` contains `window/handheld/orientation=0`.
- [ ] Run Godot 4.7.2 headless import and editor startup; confirm no parse/import errors.
- [ ] Run the M0 test scene and confirm the runtime log still reports landscape and the Mobile renderer.
- [ ] Append the exact command, Godot version, result and limitations to [TESTING_AND_VERIFICATION.md](TESTING_AND_VERIFICATION.md).
- If the explicit orientation setting is rejected or behaves differently in Godot 4.7.2, stop and report the actual editor setting/key; do not silently remove or replace it.

### Approved design constraints
- One playable protagonist; 3D `CharacterBody3D` controller with a capsule greybox until the art pipeline is proven.
- Full 360-degree movement, camera-relative: input up moves toward the camera's forward ground-plane direction; diagonal input is normalized; no grid or lane movement.
- Fixed-yaw angled top-down camera, target pitch 50–55 degrees (use 52.5 degrees initially), follow smoothing target 0.12–0.20 seconds (use 0.16 seconds initially). Keep the player readable and avoid camera clipping through test geometry.
- Initial movement speed target: 5.0 m/s. Treat movement/camera tuning values as prototype values, not final balance.
- Controls must work with keyboard, gamepad left stick and Android touch. Desktop keyboard default: WASD; dodge: Space. Gamepad: left stick; dodge: south face button. Do not require a connected controller.
- Android touch: left virtual joystick for movement and a distinct right-side dodge button. Touch UI must respect safe areas and adapt to landscape aspect ratios. Hide touch-only controls on desktop.
- Dodge prototype: 2.5 m intended travel, 0.30 s duration, 2.0 s cooldown and 0.18 s protected-window timer. These are provisional prototype values. Implement movement/cooldown/state only; do not build damage, hitbox, enemy or combat systems in M1.
- Input actions must be centralized in Input Map / a documented input adapter, not hard-coded separately throughout player logic.
- Use typed GDScript, stable node paths/IDs, reusable scenes and clear separation between input collection, movement, dodge state and camera follow.
- No external assets. Use primitive greybox meshes/materials only.

### In scope
1. Player scene and controller with acceleration/deceleration, normalized camera-relative movement, gravity/floor handling and collision-aware movement.
2. Follow camera with approved angled view, smoothing and stable framing; no orbit controls unless required for a documented accessibility reason.
3. Input mapping/adapter for keyboard, gamepad and touch.
4. Dodge state machine, cooldown feedback/state and protected-window timer (no combat integration).
5. A dedicated M1 test arena and a small debug readout or test hooks sufficient to verify speed, input source, dodge state and cooldown.
6. Update implementation status, testing report and handoff; commit and push the complete M1 unit.

### Out of scope
- Basic attacks, targeting, skills, ultimate, health/damage, enemy AI, hit reactions, animation assets, occupation abilities, progression, missions, save system, production environment art, multiplayer and monetization.
- Android APK/release/device claims unless an actual export/install/runtime test is performed and recorded.

### Acceptance criteria
- [ ] M0 preflight gate passes and is documented.
- [ ] Player scene instantiates and runs in Godot 4.7.2 with no parser, resource or runtime errors.
- [ ] WASD, gamepad left stick (when available) and Android touch joystick all produce the same normalized camera-relative movement contract.
- [ ] Movement is 360-degree, diagonal speed is normalized, and the player cannot move through static collision geometry.
- [ ] Player stops predictably on input release; acceleration/deceleration are tunable exported values.
- [ ] Camera maintains the target angled view, follows smoothly without jitter, and does not clip through the simple test arena.
- [ ] Dodge starts only when available, moves the player collision-safely, ends after its configured duration, starts cooldown, and becomes available again after cooldown.
- [ ] Dodge protected-window timer is exposed as a clear state/signal for future combat integration; no damage immunity claim is made before a damage system exists.
- [ ] Touch controls are visible and usable in the Android-oriented layout, respect safe areas, and are hidden in desktop mode.
- [ ] Test arena includes flat ground, ramps/obstacles and boundaries sufficient to exercise movement/collision/camera.
- [ ] Static checks, editor startup and runtime smoke test pass; exact commands, results, platform and limitations are recorded.
- [ ] No third-party assets or licences are introduced.
- [ ] One complete M1 commit is pushed to this branch; SHA and changed-file summary are recorded below.

### Implementation handoff (Antigravity fills after completion)
- Commit SHA:
- Changed files:
- Godot version / host:
- Tests and exact outcomes:
- Known issues / limitations:
- Next recommended task:

### Workflow
Read `AGENTS.md`, `docs/PROJECT_RULES.md`, `docs/DECISIONS.md`, `docs/IMPLEMENTATION_STATUS.md`, this file and `docs/DEVELOPMENT_PLAN.md` before editing. Antigravity is the sole implementation writer for M1. ChatGPT may review the pushed result after the handoff. Do not create a branch, force-push, merge to `main`, or modify preserved legacy branches.
