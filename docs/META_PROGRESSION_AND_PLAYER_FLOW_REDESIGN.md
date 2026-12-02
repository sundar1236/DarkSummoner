# Dark Summoner — Meta Progression and Player Flow Redesign

## Design objective

Complete the non-combat player systems before expanding the combat/gameplay content beyond the current Floor 1 baseline. The player should always understand:
- where to go next;
- what a reward is for;
- what is permanent and what resets after a run;
- how to improve without being forced into the Shop;
- what is unlocked now and what can be earned later.

The game should feel like a premium dark-fantasy action roguelike, not a stamina-driven mobile economy.

## Core design decisions

### 1. Gear availability: show the collection, do not grant the collection

Do **not** grant every gear item at the beginning. Doing so removes discovery, boss rewards, build decisions and long-term goals.

Instead:
- Show the full gear catalogue from the start, including locked items, slot, rarity, stats, set affiliation and acquisition source.
- Give a new profile a deliberately modest starter loadout. The opening build must be viable, not powerful enough to trivialise Floor 1.
- Unlock the remaining equipment through authored campaign milestones, elite encounters, boss rewards, optional trials and earned in-game currency.
- Keep permanent equipment separate from run-only runes, cores and Soul Echoes.
- Never silently equip a drop. Show the item, compare it with the current slot and let the player choose.
- Duplicates must have a useful, transparent destination (upgrade, refinement or salvage); do not create duplicate items that have no purpose.

Starter gear should cover the player's basic needs without creating an early damage spike. Avoid filling six slots with the current high-stat items unchanged: their combined attack, critical chance, attack speed and HP bonuses would distort the opening balance. If all six slots are to be occupied, introduce a dedicated low-stat starter set and validate its total power against every starting hero.

### 2. Remove the campaign energy wall

The core Tower expedition should not consume Energy. A player must be able to retry, learn boss patterns, test a hero and experiment with a build without waiting for a timer or spending premium currency.

Energy may remain as a future optional-event resource, but it must not:
- block the main Campaign start button;
- charge again after defeat;
- charge for retrying the same floor;
- be required to claim ordinary progression rewards.

Do not compensate for removing the gate by making Normal difficulty harder. The challenge should come from readable enemy roles, encounter composition and boss mechanics.

### 3. One clear purpose per hub destination

| Destination | Single responsibility | Player question it answers |
|---|---|---|
| Campaign | Main Tower route, floor selection, difficulty and Start | What should I play now? |
| Heroes | Hero roster, unlocks, hero growth and current selection | Who do I want to play? |
| Gear | Six equipment slots, inventory, comparison, equip and upgrade | How do I prepare my build? |
| Summoning Circle | Run-only runes, cores, relics and adjacency previews | What temporary build do I take into this run? |
| Grimoire | Talent-card collection, lore, relic records and acquisition sources | What have I discovered? |
| Events | Daily Hunts, achievements, patrol claims and time-limited objectives | What optional goals can I pursue? |
| Shop | Earned-currency supplies and clearly labelled future services | What can I buy with resources I earned? |
| Profile / Settings | Player identity, account progress, accessibility and audio | How do I manage my profile and experience? |

Permanent Sanctuary upgrades belong with long-term progression, not mixed into the Events feed. Events should present objectives and claims; the upgrade screen should explain permanent stat changes and costs.

## Recommended first-time player journey

1. Intro and short story prologue establish the Soulbound mark, the Grimoire and the first seal.
2. Player chooses one starter hero from the intentionally available opening roster. Other heroes remain visible with honest unlock conditions.
3. Player sets a profile name.
4. A short guided Sanctuary tour introduces Campaign, Heroes, Gear, Summoning Circle and Grimoire. It should be skippable and never block later navigation.
5. Gear preparation shows the starter loadout, explains the empty/locked slots and previews where the first upgrades come from.
6. Campaign presents Floor 1 as the recommended first expedition. Normal is the default; higher difficulties are explained and unlocked through progression rather than accidentally selected.
7. After the first encounter, the reward screen explains the difference between permanent gear, run-only Soul Echoes, Gold and Shades.
8. After the first floor milestone, the player is directed to the relevant destination only when there is a meaningful new action (equip a drop, claim a completed mission, or inspect a newly discovered Grimoire entry).
9. After defeating the Hollow Sentinel, show the seal-restoration story beat, a clear gear comparison, the next-floor unlock preview and a replay option.

Do not interrupt the opening with several pop-ups, daily timers, shop offers or multiple competing red badges.

## Economy and retention guardrails

### Currency roles
- **Gold:** common earned currency for gear upgrades and selected earned-currency shop supplies.
- **Shades:** rare progression currency for permanent Sanctuary improvements and selected hero unlocks.
- **Gems:** premium/rare currency. Never make core campaign access, retries or essential starter power depend on Gems.
- **Energy:** not used by the main Tower campaign. If retained, reserve it for optional activities only.

Avoid selling direct power that invalidates earned progression. The Shop must never be the fastest or only reliable route to a viable Floor 1 build.

### Remove negative player pressure
- No stamina lockout on the main game loop.
- No mandatory daily login or daily mission to remain competitive.
- No loss of permanent gear, Shades or earned profile progress on defeat.
- No forced purchase after a failed run.
- No fake countdowns or unavailable buttons that look purchasable.
- No unearned combat-power inflation from starter gear, free currency or stacked multipliers.
- No duplicate reward without a useful conversion path.
- No unexplained locked feature: show its unlock condition or label it as not yet available.

Daily missions and patrols should be bonus rewards, not chores required to fund ordinary play. A player who skips several days must not fall behind permanently.

## System completion order before expanding gameplay

### Meta Phase A — Profile and onboarding
- Verify first-time and returning-player routing.
- Ensure hero selection and profile-name setup happen once and save correctly.
- Add a skippable guided hub tour and contextual first-use hints.
- Verify save migration and reset behavior.

### Meta Phase B — Heroes and equipment
- Complete hero roster states: available, locked, selected and unlockable.
- Define the modest starter loadout and acquisition milestones.
- Complete the gear catalogue, six-slot equip/unequip, comparison, upgrade and salvage/duplicate handling.
- Ensure each hero uses the same fair gear rules and no hero is accidentally advantaged by starter inventory.

### Meta Phase C — Summoning Circle and Grimoire
- Complete run-item inventory and adjacency explanation.
- Make the Grimoire a useful collection with acquired/undiscovered states, lore and accurate acquisition sources.
- Do not show inactive Artifact or Workshop controls as if they work.

### Meta Phase D — Events and Shop
- Complete daily mission and achievement progress/claim feedback.
- Keep patrol rewards optional and clearly timed.
- Keep the Shop limited to functioning earned-currency offers until a real billing provider is implemented.
- Either implement a tab fully or remove it from the active navigation; never expose a fake Chest, Wish, Limited or Top-up flow.

### Meta Phase E — Navigation, accessibility and release polish
- Audit every button, back action, modal, tab, badge and empty state.
- Verify safe areas, small screens, scrolling, text overflow and touch targets.
- Ensure settings, profile, shop and hub screens cannot overlap or leave stale modals open.
- Update the README and player guide to match the actual current game.

Only after these meta phases are implemented and checked should the project expand the gameplay content beyond Floor 1. Floor 1 remains the balance and quality baseline until the user tests it.

## Acceptance criteria

A meta phase is complete only when:
- every visible control has a real, tested action or is removed from the active UI;
- all purchases and claims validate ownership, currency and duplicate state before granting rewards;
- save/load preserves the same profile, gear, unlocks and mission progress;
- a new player can reach and replay the main campaign without Energy or premium currency;
- the starter build is viable but does not create excessive early DPS or survivability;
- locked content communicates a truthful unlock source;
- the README, UI labels and actual code agree;
- Godot import, automated tests and the relevant mobile layout checks have been run.

## Current source observations

At the current main revision:
- Campaign start deducts 5 Energy.
- The profile's default Energy is 45/50.
- The new-profile gear initializer grants only a Shadow Dagger; the other five slots are empty.
- The Shop's Chest, Wish, Limited and Top-up tabs are disabled; real-money billing is not integrated.
- The Grimoire Artifact tab is not implemented.
- Events currently contains Daily Missions, Achievements, Patrol and Sanctuary upgrades.
- The README still contains older naming and progression statements that conflict with the newer Soul Echo / Hollow Sentinel direction.

These are audit findings, not claims that the listed redesign phases have already been implemented.
