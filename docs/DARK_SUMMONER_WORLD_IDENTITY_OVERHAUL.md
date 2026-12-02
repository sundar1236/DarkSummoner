# Dark Summoner — World Identity & Gameplay Systems Overhaul

**Status:** design baseline for the next gameplay implementation cycle  
**Target branch:** `main`  
**Principle:** preserve the existing Dark Summoner identity; do not copy another game's named encounters, presentation, progression framing, or floor composition.

## 1. Core fantasy

The player is a **Soulbound Hunter** carrying a living Grimoire. The Abyssal Tower is a prison built around five broken seals. The Abyssal Altar is the ancient mechanism that binds the Hunter to the Tower and lets them shape the echoes trapped inside it.

The player fantasy is not “meet a helpful character and pick a random buff.” It is:

1. Enter a hostile dominion of the Tower.
2. Survive enemy formations and learn the dominion's combat language.
3. Collect experience, Soul Echoes, equipment and relic materials.
4. When the Soulbound mark resonates, let the Altar reveal three possible Echoes.
5. Bind one Echo and alter the build for the remainder of the run.
6. Discover the seal's memory, defeat its guardian, and return to the Altar with permanent consequences.

## 2. Replace the generic Valkyrie level-up encounter

The current `skill_draft_modal.tscn` literally announces “YOU'VE ENCOUNTERED VALKYRIE” and “Choose a blessing from the Valkyrie.” This conflicts with the world because Frost Valkyrie is already a playable character concept.

### New flow: Soul Echo Resonance

- XP fills the Soulbound resonance meter.
- On level-up, combat pauses and the arena darkens at the edges.
- The Grimoire opens; three Echo fragments rise from its pages.
- Each card communicates: Echo name, rarity, current rank, next rank, exact stat/effect change, and a short piece of in-world lore.
- Player binds one Echo. It is immediately applied to the run and recorded in the Grimoire.
- Refresh is framed as **Reweave** and should consume a clearly communicated run resource or be limited by an explicit free charge. It must never silently reroll.
- Learned Skills becomes **Bound Echoes** and shows current ranks, synergies and evolution progress.
- When a synergy is complete, the Altar performs a short **Resonance** evolution presentation; no generic “Valkyrie blessing” terminology remains.

### Echo families

- **Umbral:** shadow blades, afterimages, execution and evasion.
- **Abyssal:** void projectiles, rupture, gravity and control.
- **Ember:** burn, explosion, damage over time.
- **Tempest:** chain lightning, attack speed and piercing.
- **Warden:** shields, damage reduction, revival and sustain.
- **Spirit:** summoned companions, orbitals and soul collection.

Existing skill IDs and stat mechanics should remain stable during the presentation change. Do not break saved builds, tests or evolution recipes just to rename a skill.

### Frost Valkyrie encounter

Frost Valkyrie should not be a random level-up vendor. Reserve her for a specific optional **Memory Trial** in the Frostbound Crypt:
- A visible frozen sigil appears in a later Frostbound room.
- Interacting starts a short challenge, not a free reward.
- The player faces a unique movement/telegraph test.
- Victory grants a Frost Echo, Valkyrie lore entry, or character shard.
- Defeat does not end the main run; it closes that trial for the current run.
- This is a future feature until a dedicated encounter scene, data, reward and tests exist.

## 3. Floor design: from static painting to playable chamber

The current arena background loads four full-screen 720×1280 layers (background, floor, props, foreground). Those layers provide mood and parallax-like depth, but they do not create a room graph, navigable room variation, meaningful cover, or encounter landmarks.

The room must be composed from **three complementary layers**:

1. **Atmosphere:** existing authored floor art, lighting and particles.
2. **Architecture:** runtime room boundaries, floor inlays, pillars, broken walls, shrines, gates, stairs and themed landmarks.
3. **Gameplay geometry:** validated collision blockers, hazard volumes, spawn zones, reward sites and safe lanes.

Do not claim the floor is modular or playable until layers 2 and 3 exist and are tested. The new `ArenaRoomLayout` currently adds the first architecture/inlay layer only; it intentionally does not add collision blockers because current enemy steering does not pathfind around obstacles.

### Room grammar

Every room must retain a clear player-safe navigation loop:
- Keep the centre and at least two cross-room lanes clear.
- Never spawn enemies or pickups inside decorative landmarks.
- Keep all hazards readable and telegraphed before damage.
- Keep joystick travel space and camera framing clear of the HUD.
- Use a distinct silhouette per room, not only a palette swap.
- Vary room layout by encounter seed, not random unrepeatable geometry.

### Five dominions

| Floor | Identity | Architecture and combat language | Story reveal |
|---|---|---|---|
| 1 — Abyssal Ruins | Broken seal / lost kingdom | Fractured circular sanctum, broken pillars, radial runes, collapsed outer walls; mixed swarm and ranged pressure | The Tower is a prison around a wound, not merely a monster-filled tower |
| 2 — Ember Catacombs | Buried war dead | Long crypt aisles, sealed sarcophagi, furnace vents, narrow side chambers; fire zones and charger ambushes | The old kingdom tried to weaponise souls |
| 3 — Frostbound Crypt | Memory and betrayal | Ice galleries, crystal obelisks, frozen bridges, circular trial chamber; slow zones and precision telegraphs | The Frost Valkyrie guarded a seal and remembers the first betrayal |
| 4 — Blighted Sanctum | Corruption of life | Root-choked halls, living altars, overgrown courtyards, pulsing growths; area denial and enemy regeneration | The Altar's power can heal or corrupt depending on what is bound |
| 5 — Crimson Throne | The prison's heart | Concentric throne dais, broken processional path, chained pillars, boss arena with phase landmarks | Lord Malakar is tied to the broken seals and the Hunter's Soulbound mark |

## 4. Encounter structure

A floor is a sequence of authored room templates selected from a deterministic seed:
- **Combat chamber:** learn the floor's enemy mix.
- **Cache chamber:** optional reward, gear or upgrade material.
- **Altar chamber:** choose a permanent-for-run blessing/boon only after paying a visible cost or completing a short interaction.
- **Elite chamber:** named enemy formation with a unique mechanic and better loot.
- **Memory Trial:** optional character/lore challenge, first used for Frost Valkyrie on Floor 3.
- **Guardian chamber:** unique floor boss, intro, multi-phase fight and story payoff.

Do not repeat the same two-wave arena with only a different enemy array for every node. Reuse combat systems, but change room silhouette, objectives, hazards and reward decisions.

## 5. Boss and guardian identity

Lord Malakar should be the central antagonist, not automatically the name displayed for every floor boss. Each floor needs a named guardian with a distinct silhouette, mechanic, arena landmark and reason to serve the seal. The Crimson Throne is where Malakar's identity and relationship to the Soulbound are finally revealed.

If existing boss assets are only visual variants of one boss, keep the current shared mechanics until unique behaviours are implemented; do not misrepresent them as five fully unique bosses.

## 6. Story delivery

- Keep the four-act intro as a concise prologue, but make it explain the Soulbound, Grimoire, Altar and five seals.
- Add short floor-arrival vignettes, not long forced cutscenes.
- Give each elite and guardian one line of contextual dialogue before combat and one after victory.
- Record discoveries in the Grimoire's Chronicle.
- Let character selection change small lines and memory responses, without forking the entire plot.
- Make campaign map labels, boss titles, event copy, skill names and reward descriptions use the same world vocabulary.

## 7. System dependencies and acceptance criteria

### A. Soul Echo progression
- No generic Valkyrie encounter on level-up.
- Every level-up presents valid, distinct offers.
- New Echo and rank-up choices are clearly distinguished.
- The exact effect displayed matches the effect applied.
- Reweave is deterministic in tests and never spends resources on a failed reroll.
- Bound Echoes list stays accurate after every choice and evolution.
- Existing skill IDs, saves and evolution recipes remain compatible.

### B. Room architecture
- Each of the five dominions has a different room silhouette, not just tint.
- Room geometry is visible over authored art at all supported aspect ratios.
- Safe lanes remain open; no decorative geometry obscures the hero, enemies, pickups or telegraphs.
- Boss and elite variants receive their own room treatment.
- Reduced-motion settings are respected.

### C. Gameplay geometry (future implementation gate)
- Collision blockers use the existing wall layer and have matching navigation/steering support.
- Enemy movement never gets stuck on pillars or corners.
- Spawn points and drops are validated against blockers.
- Hazard damage and telegraphs are tested.
- Touch and camera testing is performed on physical devices.

### D. Narrative
- The intro explains why the Hunter enters the Tower and what the Altar does.
- Five floor reveals connect into one causal story.
- Frost Valkyrie is an intentional character/trial, not a generic skill-selection NPC.
- Lord Malakar is introduced with motivation and a clear relationship to the seals.
- Story text remains consistent with actual implemented encounters.

## 8. Implementation order

1. Identity and narrative foundation: intro copy, terminology, Echo level-up presentation.
2. Floor architecture layer: room silhouettes and landmarks on all five dominions.
3. Room graph and gameplay geometry: collision, spawn validation, navigation/steering.
4. Encounter and boss narrative: guardian identities, memory trials, boss phases.
5. Reward and Grimoire integration: Echo log, floor discoveries, loot and meta progression.
6. Full QA: deterministic tests, fresh profile, migrated profile, device playthrough, performance.

**Release rule:** this overhaul is not Play Store-ready until all acceptance criteria marked as gameplay requirements are implemented and verified.