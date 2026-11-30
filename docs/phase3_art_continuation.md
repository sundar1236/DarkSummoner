# DarkSummoner — Phase 3 Art Production Continuation Guide

Use this document to resume Phase 3 artwork production seamlessly on another device without repeating completed steps or breaking style/size consistency.

---

## 1. Current Progress (Completed & Verified)

### Approval Gates (Section 11)
- [x] **Enemy style test (`f1_swarmer`):** Approved and saved at `assets/art/enemies/floor_1/swarmer/f1_swarmer_ref.png` (`521 × 521` RGBA).
- [x] **Boss style test (`boss_f1`):** Approved and saved at `assets/art/bosses/floor_1/boss_f1_ref.png` (`1024 × 1024` RGBA).

### Hero Animation Coverage (Mobile-Optimized 5-Direction Format)
- **Shadow Hunter (`shadow_hunter` — 8/8 Complete!):**
  - [x] `idle`: `assets/art/characters/shadow_hunter/idle/shadow_hunter_idle_5dir.png` (`512 × 640`, `221.9 KB`, 5 rows × 4 frames at `128 × 128` per cell)
  - [x] `run`: `assets/art/characters/shadow_hunter/run/shadow_hunter_run_5dir.png` (`768 × 640`, `283.4 KB`, 5 rows × 6 frames at `128 × 128` per cell)
  - [x] `attack`: `assets/art/characters/shadow_hunter/attack/shadow_hunter_attack_01_5dir.png` (`512 × 640`, `252.0 KB`, 5 rows × 4 frames at `128 × 128`)
  - [x] `skill`: `assets/art/characters/shadow_hunter/skill/shadow_hunter_skill_01_5dir.png` (`768 × 640`, `365.5 KB`, 5 rows × 6 frames at `128 × 128`)
  - [x] `dodge`: `assets/art/characters/shadow_hunter/dodge/shadow_hunter_dodge_5dir.png` (`512 × 640`, `242.0 KB`, 5 rows × 4 frames at `128 × 128`)
  - [x] `hurt`: `assets/art/characters/shadow_hunter/hurt/shadow_hunter_hurt_5dir.png` (`512 × 640`, `225.6 KB`, 5 rows × 4 frames at `128 × 128`)
  - [x] `death`: `assets/art/characters/shadow_hunter/death/shadow_hunter_death_5dir.png` (`768 × 640`, `324.7 KB`, 5 rows × 6 frames at `128 × 128`)
  - [x] `victory`: `assets/art/characters/shadow_hunter/victory/shadow_hunter_victory_5dir.png` (`512 × 640`, `235.8 KB`, 5 rows × 4 frames at `128 × 128`)
- **Death Knight (`death_knight` — Renamed from misnamed warrior files):**
  - Renamed `storm_reaper_8dir.png` → `assets/art/characters/8dir/death_knight_8dir.png` and `storm_reaper_portrait.png` → `assets/art/characters/death_knight_portrait.png`.
  - Extracted 7 single-angle refs ready under `assets/art/characters/death_knight/` (`ref_s`, `ref_sw`, `ref_w`, `ref_nw`, `ref_n`, `ref_se`, `ref_e`).
- **Storm Reaper (`storm_reaper`) ← START HERE NEXT:**
  - Canonical design is in `assets/art/ui_reference/hero_stage_storm_reaper.png` (hooded masked storm mage with violet eyes & orbiting rune orb). Generate 3D chibi `ref_s.png` + `SW, W, NW, N` refs first.

### Extracted Single-Angle References Ready for Shadow Hunter
Located in `assets/art/characters/shadow_hunter/`:
- **South (`S`):** `ref_s.png`
- **South-West (`SW`, front-left 3/4):** `ref_se.png` *(Note: in the legacy 8-dir sheet, `ref_se.png` is visually angled front-left/SW)*
- **West (`W`, left profile):** `ref_w_clean.png` *(use `ref_e.png` if right profile is preferred, then mirror)*
- **North-West (`NW`, back-left 3/4):** `ref_nw_clean.png` *(or `ref_ne.png` for back-right 3/4, then mirror)*
- **North (`N`, back view):** `ref_n.png`

---

## 2. Locked Production Workflow & Rules (Important!)

To keep mobile APK/VRAM size lightweight while maintaining 100% visual quality in Nano Banana:

1. **Do NOT generate 8×6 (48-frame) sheets in one prompt.** Image generators scramble directions, shrink characters, and add text labels. Always generate **1 direction at a time** as a small grid:
   - **4-frame animations** (`idle`, `attack`, `dodge`, `hurt`): **2 rows × 2 columns** (`1:1` Square aspect ratio).
   - **6-frame animations** (`run`, `skill`, `death`): **2 rows × 3 columns** (`3:2` or `1:1` aspect ratio).
2. **Do NOT attach `kael_varyn_8dir.png` when generating Shadow Hunter, Storm Reaper, or Soul Binder.** Their existing `assets/art/characters/8dir/*_8dir.png` sheets already match Kael's 3D chibi rendering style. Attaching Kael alongside another hooded hero causes character contamination (silver hair, cyan eyes, grimoire).
   - *Only* attach `kael_varyn_8dir.png` when redesigning **new/old Enemies and Bosses** (`floor_1`–`floor_5`), alongside the target enemy/boss sheet and floor background, using a **`1:1` Square single-character prompt** first.
3. **Always request a solid pure white (`#FFFFFF`) background** (instead of `"transparent background"`, which causes Nano Banana to paint a grey checkerboard). Then convert to transparent RGBA PNG with `tools/art/slice_grid.py`.
4. **5-Direction Mobile Format + `flip_h`:**
   - Generate only **5 directions** in row order: **`S` (row 0), `SW` (row 1), `W` (row 2), `NW` (row 3), `N` (row 4)**.
   - Godot mirrors **`E, SE, NE`** at runtime via `flip_h` (saves 37.5% disk/VRAM size and cuts generation prompts from 8 to 5).
   - *Tip:* If Nano Banana flips `W` to face right (`E`) or `NW` to face right (`NE`), slice with the `mirror_out_path` argument in `tools/art/slice_grid.py` to flip it cleanly back.
5. **Final Cell Resolution:**
   - **Heroes & Normal Enemies:** **`128 × 128` px per cell** (heroes render at `96 px` in `player_controller.gd`; `128 px` keeps sheets ~`200–300 KB` instead of `1.5 MB+`).
   - **Bosses:** **`256 × 256` px per cell** (bosses render at `168 px` in `boss_controller.gd`).
   - Delete temporary per-direction strips (`*_s.png`, etc.) after packing the final `*_5dir.png` sheet.

---

## 3. Setup on the New Device

Git does not track empty folders. After `git pull`, recreate the Phase 3 folder tree in PowerShell from the repo root (`DarkSummoner/`):

```powershell
$heroes = @('kael_varyn', 'shadow_hunter', 'storm_reaper', 'soul_binder')
$heroActions = @('idle', 'run', 'attack', 'dodge', 'hurt', 'skill', 'death', 'victory')
foreach ($h in $heroes) {
    foreach ($a in $heroActions) {
        New-Item -ItemType Directory -Force -Path "assets\art\characters\$h\$a" | Out-Null
    }
}

$floors = @('floor_1', 'floor_2', 'floor_3', 'floor_4', 'floor_5')
$enemies = @('swarmer', 'cultist', 'charger', 'elite')
$enemyActions = @('idle', 'move', 'attack', 'hurt', 'death')
foreach ($f in $floors) {
    foreach ($e in $enemies) {
        foreach ($a in $enemyActions) {
            New-Item -ItemType Directory -Force -Path "assets\art\enemies\$f\$e\$a" | Out-Null
        }
    }
}

$bossActions = @('idle', 'move', 'attack_1', 'attack_2', 'special', 'phase_change', 'hurt', 'death')
foreach ($f in $floors) {
    foreach ($a in $bossActions) {
        New-Item -ItemType Directory -Force -Path "assets\art\bosses\$f\$a" | Out-Null
    }
}

$envFolders = @('background', 'floor_tiles', 'props', 'foreground', 'effects')
foreach ($f in $floors) {
    foreach ($ef in $envFolders) {
        New-Item -ItemType Directory -Force -Path "assets\art\environments\$f\$ef" | Out-Null
    }
}

$vfxFolders = @('hero', 'enemy', 'boss', 'projectile', 'impact', 'status', 'environment')
foreach ($vf in $vfxFolders) {
    New-Item -ItemType Directory -Force -Path "assets\art\vfx\$vf" | Out-Null
}
```

Requirement for `tools/art/slice_grid.py`: Python 3.10+ with `Pillow` (`pip install pillow`).

Usage example for a 2×2 (4-frame) sheet at `128×128`:
```bash
python tools/art/slice_grid.py <uploaded_image> assets/art/characters/shadow_hunter/attack/shadow_hunter_attack_s.png 2 2 128
```

---

## 4. Immediate Next Step — Real Storm Reaper (`storm_reaper` Master Reference `ref_s.png`)

Start right here:

- **Attach:** `assets/art/ui_reference/hero_stage_storm_reaper.png` *(Storm Reaper design)* **and** `assets/art/characters/shadow_hunter/ref_s.png` *(3D chibi style & proportions only)*
- **Aspect Ratio:** `1:1` (Square)
- **Target output:** `assets/art/characters/storm_reaper/ref_s.png`

### Prompt (Copy & Paste):
```text
Create a single clean 3D chibi game character sprite reference (1 character only, full body, facing straight South toward the camera) adapting the exact Storm Reaper character design from the first attached image (hero_stage_storm_reaper.png) into the exact 3D chibi proportions, oversized head-to-body ratio, soft 3D rendering style, lighting, and 3/4 top-down camera angle of the second attached image.

Character details to preserve accurately from hero_stage_storm_reaper.png (DO NOT copy Shadow Hunter's daggers or outfit):
- Pointed dark charcoal hood covering the head.
- Full dark angular metallic face mask with glowing violet/magenta slit eyes (no visible skin, nose, or mouth).
- Layered dark slate-steel gothic battle armor coat with sharp layered pauldrons, purple gems on the shoulders, chestplate, and belt buckle, armored gauntlets, tattered dark flowing cape, and dark steel-plated boots.
- Floating beside his upper-right shoulder: his signature small spherical metallic rune-engraved storm orb with a glowing violet core (keep any lightning aura tight and subtle around the orb — NO big floor magic circle, NO background lightning bolts, NO UI icons, NO stars, NO text).

Pose: Standing neutral combat-ready idle pose facing straight South toward the camera with both gloved hands poised cleanly at his sides.

Isolated on a completely flat, solid pure white (#FFFFFF) background with no ground shadow, no pedestal, no magic circle, no text, no labels, no borders, and no checkerboard.
```

---

## 5. Full Continuation Roadmap (In Order)

1. **Shadow Hunter (`shadow_hunter`):** *(Complete — 8/8 `*_5dir.png` sheets packed)*
2. **Storm Reaper (`storm_reaper`):**
   - Generate 3D chibi `ref_s.png` from `assets/art/ui_reference/hero_stage_storm_reaper.png` (using `shadow_hunter/ref_s.png` only for 3D chibi proportions/style), then generate `SW, W, NW, N` refs.
   - Generate `idle`, `run`, `attack`, `skill` (Chain Lightning), then `dodge`, `hurt`, `death`, `victory`.
   - *(Note: the armored crimson-sword warrior previously saved as `storm_reaper_8dir.png` was renamed to `death_knight_8dir.png` / `death_knight_portrait.png` with refs ready in `assets/art/characters/death_knight/` for future Death Knight hero integration.)*
3. **Soul Binder (`soul_binder`):**
   - Extract clean single-angle refs from `assets/art/characters/8dir/soul_binder_8dir.png` (and generate `NE/NW` single pose if missing).
   - Generate `idle`, `run`, `attack`, `skill` (Soul Swarm), then `dodge`, `hurt`, `death`, `victory`.
4. **Kael Varyn (`kael_varyn`):**
   - Already has `assets/art/characters/kael_varyn/strips/*.png` and `kael_varyn_64_sheet.png`; upgrade any single-pose strips (`idle`, `run`, `attack`, `dodge`, `hurt`) to multi-frame if needed to match the other 3 heroes.
5. **Enemies (Floors 1–5):**
   - **Floor 1 (`Abyssal Ruins`):** `swarmer` (already has approved `f1_swarmer_ref.png` — generate `idle`, `move`, `attack`, `hurt`, `death`), then `cultist`, `charger`, `elite` (do 1:1 style-test reference first, then animations).
   - **Floor 2 (`Ember Catacombs`):** `swarmer`, `cultist`, `charger`, `elite`
   - **Floor 3 (`Frostbound Crypt`):** `swarmer`, `cultist`, `charger`, `elite`
   - **Floor 4 (`Blighted Sanctum`):** `swarmer`, `cultist`, `charger`, `elite`
   - **Floor 5 (`Crimson Throne`):** `swarmer`, `cultist`, `charger`, `elite`
6. **Bosses (Floors 1–5, `256 × 256` cells):**
   - **Floor 1 (`boss_1`):** Already has approved `boss_f1_ref.png` — generate `idle`, `move`, `attack_1`, `attack_2`, `special`, `phase_change`, `hurt`, `death`.
   - **Floors 2–5 (`boss_2`..`boss_5`):** 1:1 style-test reference first (attach `kael_varyn_8dir.png`, `boss_N_8dir.png`, `floor_N_background.png`), then animations.
7. **Environments & Combat VFX & Optional Audio:**
   - Audit existing `assets/art/environments/floors/` against the 5 floor themes and create only missing props/effects.
   - Generate transparent VFX sheets under `assets/art/vfx/`.
   - Review existing procedural audio before adding any recorded `.ogg`/`.wav` files.
8. **Final Godot Integration:**
   - Wire all `*_5dir.png` sheets (`flip_h` for `E, SE, NE`) and manifests into `DirectionalSprite8`, `PlayerController`, `EnemyController`, and `BossController`, run `tests/test_character_animation_and_combat.tscn` and full test suite, and commit cleanly.
