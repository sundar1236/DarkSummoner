# Implementation Status
Updated: 2026-12-04

## Current state
Milestone M0 — Project Foundation (`M0-001`) complete on branch `development/godot-4.7.2-foundation`.
Godot `4.7.2.stable.official.ed1daf0bf` editor import, Mobile renderer, landscape configuration, and minimal 3D test scene execution are verified on Windows (`GeForce GT 710`, Vulkan `1.2.142`). Android export toolchain feasibility has been inspected and documented with blockers. No gameplay features or third-party assets are implemented.

## Verification vocabulary
Designed; Implemented; Static-checked; Editor-verified; Runtime-verified; Device-verified; Release-verified. See [PROJECT_RULES.md](PROJECT_RULES.md).

## Completed (M0)
- Clean branch `development/godot-4.7.2-foundation` from `main` (`f96a9a2aac2a72144c3005fcd3effccdd7c6bc3c`); scaffold commits `4a7a6e9b55d9ca0f3f5c33a5c11c41c9ec9b0a92` and `64b7586`.
- `project.godot` updated and verified:
  - `run/main_scene="res://scenes/m0_test_3d.tscn"`
  - `config/features=PackedStringArray("4.7", "Mobile")`
  - `rendering/renderer/rendering_method="mobile"` and `rendering/renderer/rendering_method.mobile="mobile"`
  - `display/window/size/viewport_width=1280`, `viewport_height=720`, `stretch/mode="canvas_items"`, `stretch/aspect="expand"`, `handheld/orientation=0` (Landscape)
- Minimal test-only 3D scene (`scenes/m0_test_3d.tscn`) and typed GDScript (`scripts/m0_test_3d.gd`) implemented, static-checked (`--check-only`), editor-verified (`--editor --quit`), and runtime-verified (`--quit-after 30`).
- Android export templates and local SDK/JDK/NDK/build-tools inspected and recorded in [TESTING_AND_VERIFICATION.md](TESTING_AND_VERIFICATION.md).

## Verification summary
- **Editor-verified:** Project opens and imports cleanly in Godot `4.7.2.stable.official.ed1daf0bf` with `Forward Mobile` (`Vulkan 1.2.142`) and zero parse/import errors.
- **Static-checked:** `scripts/m0_test_3d.gd` passes `--headless --check-only` with exit code 0.
- **Runtime-verified (Windows desktop):** `scenes/m0_test_3d.tscn` runs cleanly via Godot `4.7.2.stable`, reporting `RendererConfig=mobile Runtime=mobile`, `Viewport=(1280.0, 720.0) Landscape=true HandheldOrientation=0`, and rendering frames cleanly.
- **Not verified:** Android APK export (`export_presets.cfg` not yet created; Gradle build blocked on local JDK/build-tools/NDK version mismatches); physical Android 13 (API 33+) device runtime; target API 36 export/store checks; Windows/iOS export templates (not installed). No gameplay feature is implemented.

## M0 exit criteria
1. Confirm actual Godot editor is 4.7.2. — **Done** (`4.7.2.stable.official.ed1daf0bf`).
2. Open project; resolve parse/import errors. — **Done** (clean `--import --quit` and `--editor --quit`, exit code 0).
3. Confirm landscape and Mobile renderer. — **Done** (`1280x720`, `handheld/orientation=0`, `stretch/mode="canvas_items"`, `stretch/aspect="expand"`, `Forward Mobile`).
4. Run a minimal 3D test scene. — **Done** (`scenes/m0_test_3d.tscn` + `scripts/m0_test_3d.gd`, windowed `--quit-after 30` exit code 0).
5. Inspect Android export templates and toolchain. — **Done** (templates present for Android; Windows/iOS templates absent).
6. Record actual JDK/SDK/NDK/build-tools versions and exact outcomes. — **Done** (see [TESTING_AND_VERIFICATION.md](TESTING_AND_VERIFICATION.md)).
7. Update this file and ACTIVE_TASK.md with evidence; commit/push M0. — **Done** (pending final commit/push).

## Next milestone
M1 — Player / Camera / Input (awaiting ChatGPT task specification in `ACTIVE_TASK.md`).
