# Testing and Verification
For each task record test ID, commit SHA, Godot version, OS/device/API, exact steps/command, expected and actual results, pass/fail/blocker, evidence and limitations.

Project foundation: project opens/imports, test scene runs, renderer/orientation confirmed.
Gameplay: logic tests where practical, scene integration, Godot runtime and regression tests.
Android: documented SDK/JDK/NDK/build-tools, API 33 install/runtime, touch, suspend/resume, save persistence, frame-time and thermal behaviour; target API 36 export/store validation.
Save: new/load/overwrite/backup/recovery, interrupted write, malformed data, migrations, no duplicate permanent rewards.
Performance targets are provisional until measured on real devices. Record frame-time percentiles, memory, load time, thermal behaviour and crashes.

---

## M0-001 — Project Foundation Verification (2026-12-04)

- **Branch:** `development/godot-4.7.2-foundation`
- **Completion commit:** `e9b235536b79507800e7900ed8b7cc86e2b2565b`
- **Godot Version:** `4.7.2.stable.official.ed1daf0bf` (`Godot_v4.7.2-stable_win64_console.exe` / `Godot_v4.7.2-stable_win64.exe`)
- **Host OS / GPU / Graphics API:** Windows (`10.0.26300`), `NVIDIA - GeForce GT 710`, `Vulkan 1.2.142` (`Forward Mobile`)

### Executed checks recorded by Antigravity

1. **T-M0-001 — Headless project import**
   - **Command:** `Godot_v4.7.2-stable_win64_console.exe --headless --path "F:\\test\\DarkSummoner" --import --quit`
   - **Actual:** Resource scan completed; exit code `0`, zero errors/warnings.
   - **Status:** **PASS** (Editor/Import-verified).

2. **T-M0-002 — GDScript static check**
   - **Command:** `Godot_v4.7.2-stable_win64_console.exe --headless --path "F:\\test\\DarkSummoner" --script "res://scripts/m0_test_3d.gd" --check-only`
   - **Actual:** Exit code `0`, zero parser/type errors.
   - **Status:** **PASS** (Static-checked).

3. **T-M0-003 — Editor startup verification**
   - **Command:** `Godot_v4.7.2-stable_win64_console.exe --editor --quit --path "F:\\test\\DarkSummoner"`
   - **Actual:** Godot `4.7.2.stable.official.ed1daf0bf`, Vulkan 1.2.142 / Forward Mobile; exit code `0`.
   - **Status:** **PASS** (Editor-verified).

4. **T-M0-004 — Minimal 3D test scene runtime execution**
   - **Command:** `Godot_v4.7.2-stable_win64_console.exe --path "F:\\test\\DarkSummoner" --quit-after 30`
   - **Actual:** Exit code `0`; runtime reported `RendererConfig=mobile Runtime=mobile`, adapter `GeForce GT 710`, viewport `1280x720`, `Landscape=true HandheldOrientation=0`, and `RenderedFrames=5`.
   - **Status:** **PASS** (Runtime-verified on Windows desktop).
   - **Limitation:** Not an Android GPU/device test.

5. **T-M0-005 — Android export templates and toolchain inspection**
   - **Observed:** Android templates present; Windows/iOS templates absent. SDK platforms 34/35/36; Build Tools 35.0.0; NDK 28.2.13676358; CMake 3.22.1; adb 37.0.0. System JDK 17.0.10+7-LTS; Godot Java path pointed to Android Studio JBR 25.0.3.
   - **Godot android_source.zip expectations:** Gradle 8.11.1, AGP 8.6.1, compile/target SDK 36, Build Tools 36.1.0, NDK 29.0.14206865, Java 17.
   - **Status:** **PASS (inspection only)**; export/device blockers remain. No export preset, APK export, physical Android device or release keystore validation.
   
### M0 explicit orientation configuration follow-up
- The pushed M0 commit's `project.godot` did not explicitly include the handheld orientation setting, despite the runtime script reading the default value as 0.
- Follow-up adds `window/handheld/orientation=0` under `[display]` to persist the approved landscape setting.
- **Status:** Committed as a configuration hardening change; **local Godot re-import/editor/runtime verification is pending**. Antigravity must run the M0 preflight in `ACTIVE_TASK.md` and append exact outcomes before implementing M1 gameplay. Do not treat the earlier default-value log as proof that this new persisted setting was tested.

---

## M1-001 — Player, camera, movement and input foundation

- **Status:** Specification prepared; implementation not started.
- **Owner:** Antigravity.
- **Required preflight:** Re-import and rerun M0 smoke test after explicit orientation config change.
- **Required test coverage:**
  1. Player scene and controller instantiate without parser/resource/runtime errors.
  2. Keyboard, gamepad (if available) and touch input share the same normalized camera-relative movement behaviour.
  3. 360-degree movement, normalized diagonals, acceleration/deceleration, gravity and collision.
  4. Angled follow camera framing, smoothing and obstacle clipping checks.
  5. Dodge start, collision-safe travel, duration, cooldown and protected-window state.
  6. Landscape touch controls, safe-area layout and desktop visibility rules.
- **Required evidence:** Exact Godot version, host/device, commands, output, pass/fail and limitations. Android device verification must remain marked not tested unless performed on a physical device.
