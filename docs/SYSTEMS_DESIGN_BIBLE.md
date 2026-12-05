# Dark Summoner — Systems Design Bible

This is the consolidated gameplay/system contract. Detailed source-level implementation handoffs remain in their milestone files; approved design takes precedence over prototype values.

## 1. Player, camera and input

- One playable 3D protagonist using CharacterBody3D.
- 360-degree camera-relative movement; normalise diagonal input.
- Fixed-yaw angled top-down camera; target pitch 52.5 degrees and follow smoothing 0.16s are M1 prototype targets.
- Keyboard, gamepad and Android touch support.
- Android touch: left virtual joystick and right dodge control; desktop hides touch UI by default.
- Landscape composition; safe-area and responsive-layout checks required.
- Dodge prototype: 2.5m intended travel, 0.30s duration, 2.0s cooldown, 0.18s protected window. Treat as prototype tuning, not immutable final balance.

## 2. Combat contracts

- Shared typed DamagePacket and HealthComponent are the common damage boundary.
- Damage types: Physical, Shadow, Spirit and rare Pure.
- Automatic basic attacks acquire nearest valid target, respecting range, validity, death and line-of-sight.
- One attack activation can deliver at most one hit to a target.
- Enemy contact alone does not deal damage; explicit attack activation does.
- Dodge protected-window API is the authoritative incoming-hit rejection check.
- Dead actors stop movement/attacks and emit death once.
- Enemy AI uses readable telegraph → attack → recovery windows; greybox values remain provisional.
- Bosses resist control; no permanent displacement or lock.

## 3. Global combat caps and order

- Player incoming percentage damage reduction is one additive pool shared by equipment, Soul Legacy, mastery and temporary defensive effects; maximum 35%.
- Resolve percentage mitigation first; apply finite ward/barrier absorption to remaining damage; apply health last.
- Finite barriers are separate pools, do not count toward percentage cap, and do not stack with themselves. Recast replaces pool and refreshes timer.
- Enemy outgoing-damage reductions use a separate additive 35% cap per attacker/target pair.
- Total combat critical chance cap: 50%. Equipment-derived critical chance contributes at most 35 percentage points.
- Per-ability mastery damage bonuses are additive, not multiplicative, with +30% maximum per ability.
- Total cooldown efficiency cap: 20%; cooldown floor is 80% of base.
- Mastery energy-cost reduction cap: 15%; round final cost up.
- Status effects do not stack; reapplication refreshes stronger remaining effect.
- Proc cooldowns and one-trigger-per-cast limits are mandatory.
- No hidden global bonuses.

## 4. Occupation mastery architecture

Three occupations × three branches × four sequential nodes = 36 nodes.

- Branch point costs: 1 / 2 / 2 / 4 = 9 points per branch.
- Full occupation tree: 27 points.
- One skill point per character level-up.
- Level 24: 23 points; Level 29: 28 points.
- No mastery node is mandatory for campaign completion.
- Core ability functions work unmastered; explicitly described enhancements are node-gated.
- Occupation selection is permanent for the campaign; respec does not change occupation.

### Soul Binder

**Soul Pact**
1. Soul Link (1): Spirit Call restores 2% max health on hit; once/8s; no per-target multiplication.
2. Shared Resolve (2): Guardian Manifest active → 8% less incoming damage.
3. Resonant Bond (2): Spirit Call hit empowers next Wraith Strike within 4s for +15%.
4. Eternal Pact (4): Guardian Manifest creates one-time 12% max-health ward for duration; no stacking; recast replaces.

**Spirit Manifestation**
1. Spirit Call (1): +15% damage, +1m range (prototype 18 damage / 8m).
2. Wraith Strike (2): +10% damage, +20% line width (prototype 22 damage / 1.25m).
3. Guardian Manifest (2): +1s duration (prototype 3s).
4. Spirit Convergence (4): Ancestral Ascendance +12% damage, +0.5m radius (prototype 48 damage / 5m).

**Soul Command**
1. Focused Command (1): Spirit Call/Wraith Strike costs -10%, subject to 15% global mastery energy-cost cap, round up (prototype costs 20/25).
2. Soul Intercept (2): Guardian Manifest absorbs 10% incoming damage before remaining damage reaches Binder; included in shared 35% DR pool, not separate uncapped barrier.
3. Resonance Burst (2): Every third successful basic hit while Guardian Manifest active releases nearby pulse for 12 Shadow damage; once/3s; no energy generation.
4. Ancestral Chorus (4): Ancestral Ascendance +15% damage; restores 3 energy per enemy hit, max 12 per cast, once per target.

### Shadow Assassin

**Shadow Movement**
1. Shadow Step (1): +1m collision-safe travel; prototype up to 5m; cannot bypass walls or change vertical position.
2. Veil Dash (2): After Shadow Step, +15% movement speed for 2s; refresh, no stacking.
3. Phantom Return (2): Reactivate within 2s to return toward departure position, collision-safe and limited to original travel; only one energy/cooldown cost.
4. Unseen Passage (4): Shadow Step grants 15% DR for 1.5s; no stacking; respects shared 35% cap.

**Lethal Precision**
1. Marked Prey (1): 5s mark; Assassin +8% damage to marked target with basics and occupation abilities; one mark.
2. Twin Execution (2): +15% Twin Execution damage to marked target.
3. Weakness Exploit (2): +10 percentage points crit vs marked target; equipment cap still applies; total combat cap 50%.
4. Final Severance (4): Twin Execution gets another +20% damage to marked targets at/below 25% health; not instant kill.

**Veil Techniques**
1. Shadow Decoy (1): Shadow Step leaves departure decoy for 1.5s; ordinary enemies prioritise it; 15% Assassin max health; bosses cannot be taunted.
2. Veil Counter (2): Avoid enemy hit during existing dodge protected window → next basic within 3s +20% damage and +5 energy; once/4s.
3. Silent Field (2): While decoy exists, enemies within 3m deal 10% less damage to Assassin; bosses half.
4. Nightfall (4): Thousandfold Eclipse applies Dread to enemies hit: -15% outgoing damage for 3s; bosses half reduction/duration.

### Shadow Mage

**Shadow Sorcery**
1. Shadow Bolt (1): +15% damage, +2m range (prototype 16 damage / 12m).
2. Umbral Lance (2): Shadow Bolt pierces first enemy and hits one additional enemy behind for 65% normal damage; no double hit.
3. Void Burst (2): Shadow Bolt impact deals 40% normal damage in 1.5m radius; primary target receives no duplicate splash.
4. Eclipse Nova (4): Abyssal Cataclysm +12% damage and +0.75m radius (prototype 52 damage / 5.5m).

**Shadow Constructs**
1. Shadow Wall (1): barrier 15% max health and +1s duration (baseline 10% / 4s; result 15% / 5s).
2. Binding Chains (2): +0.75m radius (prototype 3m); does not increase control duration.
3. Phantom Spear (2): While Shadow Wall active, first enemy damaging barrier each second is struck by returning spear for 10 Shadow damage; max one/sec; no DoT tick procs.
4. Living Construct (4): Wall +1s duration and +5 percentage points max-health barrier; branch total 20%; recast replaces, never stacks.

**Abyssal Control**
1. Grasping Field (1): Binding Chains slows ordinary enemies 15% for 2s; bosses half slow and duration.
2. Abyssal Pull (2): Binding Chains pulls ordinary enemies up to 1.5m toward centre, collision-safe; bosses at most 0.5m, no interrupt.
3. Null Zone (2): Binding Chains-affected enemies deal 10% less damage for 2s; bosses half; no stacking, refresh.
4. Abyssal Dominion (4): Binding Chains +0.5m radius and +1s control duration; no added damage.

## 5. Baseline versus mastery-gated behaviour

Core ability functions work unmastered. The following enhancements are gated:
- Shadow Decoy deployment → Shadow Decoy node.
- Phantom Return → Phantom Return node.
- Binding Chains slow → Grasping Field node.
- Collision-safe pull → Abyssal Pull node.

Baseline available unmastered: basic Shadow Step travel; Binding Chains damage/restraint; critical/mark foundations; Guardian Manifest; Shadow Wall.

## 6. Progression and XP

- Character level cap: 30.
- Approved cumulative progression: 11,155 main-story XP reaches Level 24; 16,030 total campaign XP reaches Level 29; +1,200 XP reaches Level 30 (17,230 total).
- Chapter XP budgets: Ch1 850, Ch2 1,150, Ch3 1,250, Ch4 1,400, Ch5 1,500, Ch6 1,650, Ch7 1,655, Ch8 1,700 (total 11,155).
- Optional XP: side missions/chains 2,400; exploration/memory sites 1,500; elite/challenge rooms 975 (total 4,875).
- One mastery point per level-up.
- Per-mission XP allocation remains open unless recorded in an approved reward table.

## 7. Soul Legacy

- 24 Soul Legacy fragments total.
- 12 mandatory milestones and 12 optional.
- Three themes × four ranks; two fragments per rank.
- Exact effect values, interactions and caps remain open; do not implement guessed bonuses.

## 8. Equipment and economy

- Exactly four slots: Weapon, Armour, Focus, Relic.
- Inventory capacity: 60 equipment entries; materials tracked separately.
- Rarities: Common, Uncommon, Rare, Epic, Legendary.
- Upgrade ranks 0–5, deterministic, no failure or destruction.
- Upgrade costs by rank: 100 / 150 / 225 / 325 / 450 Ashen Marks plus 1 / 1 / 2 / 2 / 3 Echo Dust.
- No durability/repair tax, gear-score gates, premium shop/currency or pay-to-progress.
- First usable equipment is guaranteed in Chapter 1; random drops are bonus-only.
- Equipment + Soul Legacy incoming DR share the 35% player cap. Equipment crit contribution max 35 percentage points; cooldown efficiency max 20%.
- Exact item catalogue, item base stats, vendor prices and full currency/material totals remain open.

## 9. Enemy and encounter principles

- Ordinary enemy archetypes have distinct combat roles and readable telegraphs.
- Hollow Crawler: slower, close-range melee role.
- Gloom Hound: faster pursuit and committed lunge; lateral dodge counterplay.
- Hollow Stag: four-move mini-boss baseline — Antler Rush, Ground Rend, Branch Sweep, Predator's Circle. Current numerical values are provisional. Not yet authored into the production Ashenbrook route.
- Enemy prototype stats and attack values are not final campaign balance.
- Boss control resistance, collision-safe movement and one-hit activation rules are mandatory.

## 10. Open system decisions

- Exact equipment item catalogue/base stats and vendor prices.
- Soul Legacy effects/caps.
- Full currency/material reward totals.
- Final energy economy and ability tuning where not explicitly approved.
- Minimum Android hardware, memory/load-time budgets and performance profile.
- Audio, voice, localisation, monetisation and online requirements.
