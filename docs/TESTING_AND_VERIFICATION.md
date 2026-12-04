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
- **Base SHA:** `64b7586` (scaffold `4a7a6e9`)
- **Godot Version:** `4.7.2.stable.official.ed1daf0bf` (`Godot_v4.7.2-stable_win64_console.exe` / `Godot_v4.7.2-stable_win64.exe`)
- **Host OS / GPU / Graphics API:** Windows (`10.0.26300`), `NVIDIA - GeForce GT 710`, `Vulkan 1.2.142` (`Forward Mobile`)

### Executed checks

1. **T-M0-001 — Headless project import**
   - **Command:** `Godot_v4.7.2-stable_win64_console.exe --headless --path "F:\test\DarkSummoner" --import --quit`
   - **Expected:** Clean resource scan and exit code 0 with no parse/import errors.
   - **Actual:** `first_scan_filesystem` and `loading_editor_layout` completed `[ DONE ]`, exit code `0`, zero errors/warnings.
   - **Status:** **PASS** (Editor/Import-verified).

2. **T-M0-002 — GDScript static check**
   - **Command:** `Godot_v4.7.2-stable_win64_console.exe --headless --path "F:\test\DarkSummoner" --script "res://scripts/m0_test_3d.gd" --check-only`
   - **Expected:** Typed GDScript parses without errors, exit code 0.
   - **Actual:** Exit code `0`, zero parser/type errors.
   - **Status:** **PASS** (Static-checked).

3. **T-M0-003 — Editor startup verification**
   - **Command:** `Godot_v4.7.2-stable_win64_console.exe --editor --quit --path "F:\test\DarkSummoner"`
   - **Expected:** Godot 4.7.2 editor opens with Forward Mobile renderer and quits cleanly.
   - **Actual:** Output `Godot Engine v4.7.2.stable.official.ed1daf0bf`, `Vulkan 1.2.142 - Forward Mobile - Using Device #0: NVIDIA - GeForce GT 710`, exit code `0`.
   - **Status:** **PASS** (Editor-verified).

4. **T-M0-004 — Minimal 3D test scene runtime execution**
   - **Command:** `Godot_v4.7.2-stable_win64_console.exe --path "F:\test\DarkSummoner" --quit-after 30`
   - **Expected:** Main scene `res://scenes/m0_test_3d.tscn` runs in Mobile renderer, landscape `1280x720`, renders frames, and exits cleanly.
   - **Actual:** Exit code `0`. Runtime stdout:
     - `[M0Test3D] Engine=4.7.2-stable (official)`
     - `[M0Test3D] RendererConfig=mobile Runtime=mobile`
     - `[M0Test3D] Adapter=GeForce GT 710 API=1.2.142`
     - `[M0Test3D] Viewport=(1280.0, 720.0) Landscape=true HandheldOrientation=0`
     - `[M0Test3D] RenderedFrames=5`
   - **Status:** **PASS** (Runtime-verified on Windows desktop).
   - **Limitations:** Tested on Windows desktop Vulkan (`GeForce GT 710`), not on Android mobile GPU/device.

5. **T-M0-005 — Android export templates and toolchain inspection**
   - **Commands inspected:**
     - `C:\Users\BlindMatrix\AppData\Roaming\Godot\export_templates\4.7.2.stable\` listing
     - `%APPDATA%\Godot\editor_settings-4.7.tres` Android/Java path inspection (secrets excluded)
     - `java -version`, `ANDROID_HOME` / `ANDROID_SDK_ROOT`, `C:\Android\{platforms,build-tools,ndk,cmdline-tools,cmake}`, `adb version`, `adb devices`
     - `config.gradle` and `gradle/wrapper/gradle-wrapper.properties` inside `4.7.2.stable\android_source.zip`
   - **Observed versions:**
     - **Export templates (`4.7.2.stable`):** `android_debug.apk` (127,260,725 B), `android_release.apk` (104,803,333 B), `android_source.zip` (214,418,211 B). Windows/iOS templates not installed.
     - **Android SDK (`C:\Android`):** `platforms`: `android-34`, `android-35`, `android-36`; `build-tools`: `35.0.0` (contains `apksigner.bat`, `zipalign.exe`, `aapt2.exe`); `ndk`: `28.2.13676358`; `cmake`: `3.22.1`; `cmdline-tools`: `latest`; `platform-tools`: `adb 1.0.41` (`37.0.0-14910828`).
     - **JDKs:** System `JAVA_HOME` = `C:\Users\BlindMatrix\AppData\Local\Programs\Microsoft\jdk-17.0.10.7-hotspot` (OpenJDK `17.0.10+7-LTS`); Godot `editor_settings-4.7.tres` `export/android/java_sdk_path` = `C:/Program Files/Android/Android Studio/jbr` (OpenJDK `25.0.3+-15898627-b508.16`).
     - **Godot `android_source.zip` expectations:** Gradle `8.11.1`, AGP `8.6.1`, `compileSdk 36`, `targetSdk 36`, `buildTools 36.1.0`, `ndkVersion 29.0.14206865`, `javaVersion JavaVersion.VERSION_17`.
     - **Keystores:** Debug keystore present at `%USERPROFILE%\.android\debug.keystore` and `%APPDATA%\Godot\keystores\debug.keystore` (not committed). No release keystore configured.
     - **Connected Android devices (`adb devices`):** None attached.
   - **Status:** **PASS (Inspection complete)** with **BLOCKERS** for build/device verification:
     - **Feasible (not yet executed):** Prebuilt APK debug export (`use_gradle_build=false`) once `export_presets.cfg` is added (`min_sdk=33`, `target_sdk=36`, landscape).
     - **Blocker 1 (Gradle build JDK mismatch):** Godot's `export/android/java_sdk_path` points to Android Studio JBR (Java `25.0.3`), whereas Gradle `8.11.1` / `config.gradle` targets `JavaVersion.VERSION_17` (must point to installed OpenJDK `17.0.10+7-LTS`).
     - **Blocker 2 (Gradle build SDK components):** `config.gradle` requires `buildTools 36.1.0` and `ndkVersion 29.0.14206865`, while local `C:\Android` currently has `build-tools 35.0.0` and `ndk 28.2.13676358`.
     - **Blocker 3 (Device/Release verification):** No `export_presets.cfg` in branch, no physical Android 13+ (API 33+) device attached, and no APK export/install tested on this branch (`Device-verified` = No, `Release-verified` = No).
