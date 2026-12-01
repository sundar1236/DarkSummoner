# Dark Summoner — Phase 4 Release Readiness & Android Checklist

## Status Overview
- **Phase 3 (Art Redesign):** Deferred (preserving all existing hero/enemy/UI art)
- **Phase 4 (Release Readiness, Tasks 22–28):** Completed on `main`

---

## Android Export & Configuration Audit (`export_presets.cfg`, `project.godot`)
- **Application Name / Package:** `Dark Summoner` / `com.darksummoner.game` (`version/code = 1`, `version/name = "1.0.0"`)
- **Architectures:** `arm64-v8a=true`, `x86_64=true` (`armeabi-v7a=false`, `x86=false`)
- **Renderer & Textures:** `gl_compatibility` (desktop & mobile), `textures/vram_compression/import_etc2_astc=true`
- **Orientation & Display:** Portrait (`window/handheld/orientation=1`, `screen/orientation=1`), `window/stretch/mode="canvas_items"`, `window/stretch/aspect="expand"`
- **Full-Screen & Safe Areas:** `screen/immersive_mode=true`, `screen/immersive_mode_cutout=true`, `screen/edge_to_edge=true`, runtime safe-area inset scaling in `scripts/ui/safe_area_helper.gd`
- **Mobile Lifecycle & Input (`scripts/core/main_controller.gd`, `scripts/ui/virtual_joystick.gd`):**
  - `set_quit_on_go_back(false)` routes Android Back requests cleanly through `handle_back_navigation()`
  - `NOTIFICATION_APPLICATION_PAUSED` / `NOTIFICATION_APPLICATION_FOCUS_OUT` flushes `SaveManager.save_profile()`, suspends master audio output (`AudioServer.set_bus_mute(0, true)`), resets held joystick state, and auto-pauses active combat via `_pause_combat()`
  - `NOTIFICATION_APPLICATION_RESUMED` / `NOTIFICATION_APPLICATION_FOCUS_IN` restores volumes via `AudioManager.apply_volumes()` respecting user mute state
- **Launcher Icons & Splash:** `android_icon_192.png`, `android_adaptive_foreground_432.png`, `android_adaptive_background_432.png`, `app_icon_512.png`
- **Build Verification:**
  - `godot_console --headless --path . --export-debug "Android" "export/DarkSummoner-debug.apk"` succeeded with Android build-tools `35.0.0` (aligned & debug-signed APK: `export/DarkSummoner-debug.apk`, ~96.3 MiB)
  - `adb install -r` succeeded on connected Android 14 device (`I2202`, `1080x2400`, top display cutout `82px`), and `com.darksummoner.game/com.godot.game.GodotAppLauncher` launched without errors (interactive on-screen device walkthrough awaits manual device unlock)

---

## Pre-Publish Release Checklist (User Action Required Before Store Upload)
- [x] Verify `arm64-v8a` native libraries and GL Compatibility renderer export
- [x] Enable edge-to-edge (`screen/edge_to_edge=true`) and cutout-safe HUD layout
- [x] Verify Android hardware back routing, background auto-pause, audio suspend/resume, and save persistence
- [ ] Configure release signing keystore (`.keystore`, alias, and passwords kept outside git) and bump `version/code` per upload
- [ ] Run final interactive playthrough on unlocked physical device (`I2202` / Android 14+) covering Campaign, Gear, Combat, Level-Up Draft, Boss defeat, and background/resume
- [ ] Export `.aab` release bundle (`gradle_build/use_gradle_build=true`, `gradle_build/export_format=1`, `min_sdk="24"`, `target_sdk="35"`) when ready for Play Console internal testing

---

## Release Notes — v1.0.0 (Phase 4 Release Readiness)
- **Full-Screen Adaptive UI:** Switched stretch aspect to `expand` across `9:16`, `19.5:9`, `20:9`, `21:9`, `3:4` tablet, short/wide phone, notched safe-area, and desktop windows with dynamic grid columns, header flex sizing, and combat background framing.
- **Controls & Gameplay Fixes:** Fixed joystick braking deceleration on release, ensured touch release over HUD overlays resets the virtual stick cleanly, fixed pre-existing GDScript parse errors, and guarded out-of-tree wave spawn timers.
- **Balance & Progression:** Rebalanced starter hunter ATK (`13–18` base), starter gear bonuses, enemy HPs (`Swarmer 65`, `Cultist 90`, `Charger 145`, `Elite 320`, `Mini-Boss 580`, `Boss 850`), Cultist floor/difficulty-scaled projectiles, and run XP thresholds (`150` base with `1.35x` scaling) so Floor 1 encounters and Boss fights feel tactical without early one-shots or EXP flooding.
- **Animated Showcases & Play Store Readiness:** Upgraded `HeroPedestalView` with hero-specific elemental aura particles and interactive tap-to-rotate 8-directional sprites across `MainMenu`, `ViewCharacters`, `ViewGear`, and `CharacterSelectView`; removed offline/placeholder store/ad labels and added `[preset.2]` (`Android Play Store AAB`, `min_sdk="24"`, `target_sdk="35"`, `export_format=1`) in `export_presets.cfg`.
- **Stability & Performance:** Reduced redundant per-frame `queue_redraw()` calls, cached projectile homing lookups with squared distance checks, hardened repeated start/pause/death/retry transitions, and added automated regression coverage across all 5 suites.
