# Dark Summoner — Floor 1 Production Slice

## Direction

Floor 1 is the player's first complete Tower expedition, not a smaller copy of later floors. Its job is to teach the combat language, establish the Altar/Soul Echo fiction, introduce the Tower's first guardian, and give the player room to learn enemy tells before difficulty rises.

- **Dominion:** Abyssal Ruins
- **Theme:** a ruined sanctum built around a sealed wound in the world
- **Player fantasy:** a dangerous, soul-marked hunter binding fragments of enemies to survive
- **Floor guardian:** The Hollow Sentinel, Keeper of the First Seal
- **Central antagonist:** Lord Malakar remains the force behind the Tower; he should not be presented as the same boss in every early chamber.

## Five-chamber campaign structure

| Chamber | Encounter | Purpose | Intended pressure |
|---|---|---|---|
| 1 — The Broken Threshold | Two short waves | Teach movement, stationary auto-attack, target priority and safe spacing | Swarmers first; one cultist introduces readable ranged pressure |
| 2 — The Sundered Nave | Two mixed waves | Teach kiting and threat ordering | Add chargers; mix melee and ranged pressure without flooding the arena |
| 3 — The Oathless Gallery | Elite encounter | First major skill check and reward moment | Mini-boss leads wave one; elite guard leads wave two |
| 4 — The Cracked Reliquary | Two mixed waves | Test learned movement and build choices | Controlled mix of swarmers, cultists and chargers |
| 5 — The First Seal | Boss encounter | Deliver a distinct guardian fight and close the first chapter | Telegraph-led attacks, readable recovery windows and a clear victory beat |

### Floor 1 authored wave roster

| Chamber | Wave 1 | Wave 2 | Total |
|---|---:|---:|---:|
| 1 | 4 | 5 | 9 |
| 2 | 5 | 6 | 11 |
| 3 | 5 (includes mini-boss) | 6 (includes elite) | 11 |
| 4 | 6 | 7 | 13 |
| 5 | Boss only | — | 1 boss |

Floor 1 uses a curated encounter director. It must not inherit the generic late-tower formula that previously produced up to 26 regular enemies across two waves at later chamber numbers. Later floors may use their own authored or data-driven profiles; Floor 1's counts are intentionally fixed.

## Valkyrie direction

Keep Frost Valkyrie as a playable hero and a separate story character. Her moral position should contrast with the other soul-marked hunters: she is a fallen guardian who once defended the seals, now bound by a broken oath. She distrusts the Summoner and does not offer free power.

Recommended Floor 1 use: a brief, optional **Memory Trial** after the Oathless Gallery, unlocked by interacting with a damaged ward. The player chooses to accept her test or continue. A successful trial grants a defensive/utility Echo and a lore fragment; failure costs time or a small resource, never the whole run. This is a side encounter, not the level-up screen and not a mandatory gate.

Level-ups remain the Altar's resonance: three Soul Echoes are revealed and the player binds one. Valkyrie should not be the repeated vendor behind every level-up.

## Damage and survivability rules

### Baseline values currently present in the code

- Starting heroes have 115–140 base HP, 13–18 base ATK and approximately 1.85–2.4 attacks per second.
- Floor 1 enemy baselines: Swarmer 65 HP / 10 contact damage; Cultist 90 HP / 8 contact damage / 14 ranged damage; Charger 145 HP / 20 contact damage.
- The Floor 1 boss baseline is 850 HP. Its current telegraphed attacks include a 30-damage area strike, a 26-damage charge and 14–20-damage projectile patterns before floor/difficulty multipliers.
- Critical basic attacks currently double the base hit. The normal early hit should take several attacks to defeat a standard Swarmer; no starter hero should erase a fresh enemy with one basic hit.

### Design guardrails

1. **No surprise one-shots on Normal.** At the starting 115–140 HP range, ordinary enemy hits should generally stay around 6–15% of starting HP. A heavy, clearly telegraphed charger/boss hit may reach roughly 20–26%, but it must have a reliable dodge/escape window.
2. **Damage is not difficulty by itself.** Increase pressure through enemy roles, spacing, telegraph timing and combinations before raising raw damage.
3. **One readable threat at a time in the opening chamber.** Do not combine multiple ranged volleys and charger impacts before the player has learned to move.
4. **Defence must be meaningful but bounded.** Damage reduction is capped at 75%; reflect damage is calculated from prevented damage, not from the full incoming hit.
5. **Build power must be earned.** No automatic full equipment loadout should be injected at run start. Permanent gear and run-only Altar items are separate systems.
6. **No early runaway DPS.** Basic attacks, criticals, passives, active skills, pets, burns, extra projectiles and skill evolutions must be evaluated together; a single isolated ATK check is not enough.
7. **Boss fairness.** Telegraphs must precede damage; boss attacks need recovery windows; overlapping hitboxes must not apply the same attack more than once.

### Damage validation checklist

- Record damage dealt and received by source: basic, critical, passive, active skill, pet, burn, enemy contact, ranged projectile, charge, area attack and boss projectile.
- Test all four starting heroes on Normal with no permanent upgrades and no equipped gear, then with representative early gear.
- Verify the number of basic hits to defeat a Swarmer, Cultist, Charger and elite.
- Verify the boss time-to-kill and player hits-to-defeat at each difficulty.
- Verify dodge invulnerability, armour reduction, reflect, burn ticks and projectile collision cannot double-apply damage.
- Tune Normal first; Hard and Torment should increase pressure in measured steps, not multiply every stat indiscriminately.

## Floor 1 completion criteria

Floor 1 is not complete until all of the following are real and tested in-game:

- Five distinct authored chamber layouts with collision-safe geometry, readable paths, spawn-safe zones and obstacle-aware enemy movement.
- Chamber-specific enemy composition, spawn timing, elite rules and boss introduction.
- Gear/relic drops with visible pickup feedback, clear rarity, fair drop rates and a working inventory/equip path.
- No full six-slot starter gear injection; the initial loadout is intentional and explainable.
- Soul Echo Altar interaction, rank-up choices, evolution rules and readable build history.
- Optional Valkyrie Memory Trial with success/failure outcomes, rewards and lore.
- Hollow Sentinel boss with a distinct visual identity, attack cadence, telegraphs, phase changes, reward and post-boss story beat.
- Floor 1 story beats, Grimoire entries, completion screen, rewards and replay/unlock behavior.
- Damage telemetry and balance tests for all four heroes and all three difficulty settings.
- Godot headless tests, editor import validation, Android build and on-device portrait/fullscreen testing.

## Current implementation status

This change adds the curated Floor 1 encounter roster and its unique first-seal guardian title. It does **not** claim that the entire Floor 1 is finished. Physical chamber geometry, enemy obstacle navigation, gear drops, Valkyrie trial, boss-specific mechanics/art, story scenes, damage telemetry and device validation remain required before Floor 1 can be called complete.


## Floor 1 implementation additions

The current Floor 1 pass now includes physical obstacle profiles for all five chambers, spawn validation and obstacle-aware enemy steering. The Oathless Gallery offers an optional Frost Valkyrie Memory Trial: two small waves with reduced enemy HP and damage, followed by a defensive Echo reward (+4 percentage points damage reduction and +8 maximum HP). Declining the trial continues the campaign without penalty.

Persistent gear now drops from Floor 1 enemies at role-based rates, elite encounters guarantee a meaningful chance, and The Hollow Sentinel guarantees a tier-two equipment drop. Gear is magnetised to the player and stored in the persistent gear inventory; it is not auto-equipped.

The Hollow Sentinel uses a distinct three-attack pattern (seal slam, shard fan and guardian rush) rather than Lord Malakar's late-tower pattern. Damage telemetry records outgoing damage, incoming damage, critical hits and incoming hit count.

**Still requires Godot runtime verification:** project import, static body collision, obstacle navigation under real enemy movement, modal layout on mobile aspect ratios, gear pickup/save persistence, the optional trial's full combat flow, and all four hero balance runs. This source pass does not mark Floor 1 release-ready.
