# M6-002A — Ashenbrook perimeter collision correction handoff

**Branch:** `development/godot-4.7.2-foundation`  
**Verified base:** `f8b6a589be08937c92896446e622bdca3e29824c`  
**Scene correction:** `6888bbf541548e691a80dc75a8618d478a83a681`  
**Test coverage:** `8bef97e7e83704a9cb5307c3184794713382d912`  
**Verification target:** `8bef97e7e83704a9cb5307c3184794713382d912`  
**Status:** Source and test correction committed; Godot verification pending.

## Finding

Antigravity's M6-002A smoke-test review found that the east perimeter collider did not span the full north-south route boundary. The ground and west side cover 76m along Z, from -66m to +10m. The east boundary previously reused the 48m north/south box rotated 90 degrees, leaving two 14m openings along the east perimeter.

## Correction

In `scenes/campaign/ashenbrook_slice.tscn`, BoundaryEast now uses the same `SideBoundaryShape` as BoundaryWest: `Vector3(1, 2, 76)`. The unnecessary 90-degree rotation was removed. Its center remains at X=24m, Z=-28m, aligned with the east edge of the 48m-wide ground plane.

The M6 scene test now asserts:
- Both side boundaries use box collision shapes.
- Both side colliders have the full 76m route length.
- The east collider remains axis-aligned like the west collider.

No route, ground, enemy, mission, checkpoint, reward, story, art, or balance changes were made.

## Verification required

Use Godot `4.7.2.stable.official.ed1daf0bf` on Windows and test exact HEAD `8bef97e7e83704a9cb5307c3184794713382d912`.

1. Confirm branch and exact HEAD.
2. Headless import: `Godot_v4.7.2-stable_win64_console.exe --headless --path . --import --quit`.
3. Headless editor check: `Godot_v4.7.2-stable_win64_console.exe --headless --path . --editor --quit`.
4. Static checks:
   - `Godot_v4.7.2-stable_win64_console.exe --headless --path . --check-only --script scripts/arenas/ashenbrook_slice.gd`
   - `Godot_v4.7.2-stable_win64_console.exe --headless --path . --check-only --script scripts/campaign/campaign_runtime.gd`
   - `Godot_v4.7.2-stable_win64_console.exe --headless --path . --check-only --script tests/m6_001_ashenbrook_scene_tests.gd`
5. Run the M6 suite: `Godot_v4.7.2-stable_win64_console.exe --headless --path . --script tests/m6_001_ashenbrook_scene_tests.gd`. Expected total is 29 assertions if all conditional shape checks execute.
6. Run all 12 M1–M5 regression suites and compare against the previous 421/421 baseline.
7. Run editor startup and a windowed Ashenbrook smoke scene; inspect the east perimeter collider in the editor or via a read-only runtime probe to confirm continuous coverage from Z=-66m to Z=+10m.
8. Confirm test save cleanup and report exact commands, assertion counts, warnings/errors, working tree and generated local files.

## Verification boundary

The source edit and test assertions have been reviewed in the repository, but ChatGPT has not run Godot. The previous M6-002A verification at `f8b6a589be08937c92896446e622bdca3e29824c` remains valid for that earlier source only. Do not extend that verification result to this correction until Antigravity tests the exact new HEAD. Android device/export and release verification are not requested or claimed.
