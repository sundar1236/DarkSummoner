# Approved Decisions and Open Decisions

Status labels: Approved, Proposed, Open, Superseded. Only Approved items are implementation authority.

## Approved game direction
- Full redesign: fully 3D stylized dark fantasy, premium low-poly (not toy-like), angled top-down camera.
- Landscape, 16:9 primary reference; responsive other landscape ratios.
- Android-first; Windows and iOS planned.
- Handcrafted connected campaign regions, not an empty open world or endless arena.
- Survival-action RPG with roguelite progression elements; automatic basic attacks, manual skills and dodge.
- Mixed asset strategy: suitable permissively licensed environment/ordinary enemy/prop assets; custom protagonist, key NPCs, major bosses and signature VFX.

## Protagonist and occupations
- Anti-hero forced into villain role by necessity; central motivation is freedom.
- Starts having already lost freedom; hidden organisation erases identity/memory and experiments to suppress/control unusual potential.
- Shared innate talent: Communion with Forgotten Souls; this is not Soul Binder.
- One protagonist permanently chooses exactly one occupation: Soul Binder, Shadow Assassin or Shadow Mage.
- Final player choice occurs at the beginning of Chapter 2. Early behaviour may influence presentation/hints but never secretly lock or auto-select.
- All occupations equally supported and can complete the campaign. Story/dialogue/interactions/mission approaches/skills vary by occupation.
- Three occupations publicly forbidden and feared; stigma is not proof of evil and changes gradually through witnessed actions.
- Exclusive second innate talents have working labels Soul Binding, Shadow Step and Shadow Weaving; final names remain Open.

## Predecessor
- Earlier talented person resisted an unknown entity and was killed; their remaining will/echo persists through forgotten souls.
- Helps break suppression and enables Chapter 2 awakening; cannot fight for protagonist or solve problems.
- Not a permanent companion/master; original occupation is not a fourth choice.
- Approved phrase: “I unshackle yours. Now… unshackle theirs.”
- Identity, name, gender, history and original occupation remain Open.

## Endings
Three independent post-final-battle choices; not occupation-dependent and no outcome preview:
1. The Unshackler — “No being shall ever own another's freedom.”
2. The Sovereign — “If someone must bear the burden of ruling, let it be me.”
3. The Reforger — “The world does not need another master. It needs another way.”
All have moral costs. Earlier choices affect details but never remove an ending.

## Campaign
Eight chapters; five major bosses:
1. The Life Before Darkness — Hunter.
2. The Experimental Prison — Warden of Suppression is not a major campaign boss.
3. The Kingdom That Forgot.
4. The Broken Resistance.
5. The Forgotten Civilization — Ancient Guardian.
6. The War of Bound Souls — Bound Commander.
7. The Last Boundary — Gatekeeper.
8. Beyond the Chains — The Stillness.

Continuity: The Stillness is not identified as an established entity before Ch8. Eira investigates independently after Ch1. Hunter and Vael remain ideological opponents, not automatic allies. Returning characters appear conditionally. The predecessor is not a permanent ghost companion. Aethrion created the Boundary as protective containment; it was not originally created by The Stillness to imprison the world. The Memory Archive preserved memories/testimony; accumulated memories developed emergent consciousness, The Stillness. The organisation modifies protective systems; The Stillness exploits those changes.

Chapter settings: Ch1 Ashenbrook; Ch2 Hollow Sanctum; Ch3 Veyr/Greyhaven; Ch4 Ashen Marches/Cinderhold; Ch5 Veiled Expanse/Aethrion/City Beneath/Mnemonic Spire; Ch6 Shattered Deep/Vhal'Kora; Ch7 Null Expanse/Threshold/Boundary/Silent Axis; Ch8 Pale Dominion.

### Chapter 1 — approved Ashenbrook campaign baseline

The approved nine-main-mission sequence is:

1. The Unfinished Battle
2. A Place to Call Home
3. The Missing
4. Beyond the Watch
5. Voices Beneath Stone
6. The Records That Changed
7. The Abandoned Outpost
8. No Way Back
9. The Hunter

The approved settlement outcome is Direction B: Ashenbrook survives the Hunter's capture event, but the settlement is changed by it. It is not destroyed or wholly lost.

Daren is the Ashenbrook blacksmith and equipment contact. His established personal thread concerns a missing family member; his workshop and the settlement's ability to endure are part of the local story. The Unfinished Battle is main mission 1, not Daren's optional side mission.

The Forgotten Soul encounter's recorded dialogue is:
- “Don't let them take the names.”
- “You can hear me?”
- “Apparently.”
- “They said no one would remember.”
- “I don't know who you are.”
- “Then remember what I say.”

Its memory imagery includes a lantern, a covered carriage, escorted people and a symbol on a metal container. The encounter communicates through fragmented memories and impressions, not a permanent spirit companion.

The Chapter 1 reward path is established qualitatively: basic weapon/starter equipment from the settlement; first meaningful equipment upgrade in the wilderness; memory-related crafting material at a shrine; rare upgrade material and an experimental-equipment clue at the abandoned outpost; unique accessory or special crafting component from the optional Memory Keeper encounter. The Hunter finale is a story capture event, not an ordinary boss-loot payout.

Chapter 1's main-story XP budget is 850 XP. Mission-by-mission allocation remains open. Exact equipment catalogue entries, item identity, rarity and base stats also remain open; do not infer them from the qualitative reward path.


## Progression/combat
- One skill point per level-up; 3 mastery branches x 4 nodes per occupation.
- Branch costs 1+2+2+4=9; full tree 27 points.
- Main-story XP budget 11,155 (Level 24); optional 4,875; full campaign 16,030 (Level 29); cap 30.
- Main story viable without grinding. Three active skills + one ultimate; basic attacks automatic.
- Respec may cost in-game resources but cannot change occupation.
- Soul Binder uses willing spirit cooperation, not enslavement. Distinguish Spirit Legacy passive contributions from limited Spirit Formation; no unlimited army.
- User-approved M4 Draft 0.2 (2026-12-04): four equipment slots (Weapon, Armour, Focus, Relic); 60-entry equipment inventory; Common/Uncommon/Rare/Epic/Legendary tiers; no set bonuses in first pass; deterministic 0–5 upgrade ranks; Ashen Marks and Echo Dust economy direction. Exact item catalogue/base stats and vendor prices remain open.
- Damage types: Physical, Shadow, Spirit and rare Pure.

## Platform baseline
Godot 4.7.2 is user-specified; verify installed editor/templates. Typed GDScript. Android min API 33 (Android 13); target API 36 pending export/store validation. Landscape; Mobile renderer initial target; compatibility/hardware must be tested. Blender/GLB pipeline candidate. Prefer CC0 art and MIT/BSD/Apache code; CC-BY only with tracked attribution.

## Open decisions — do not guess
Protagonist identity/history; predecessor identity/history; organisation founders/hierarchy; exact Aethrion timeline; Stillness limits; final innate/skill names and effects; exact equipment catalogue/stats/economy; Soul Legacy values/caps; audio/voice/localisation; monetisation/online requirements; minimum Android hardware; performance budgets; returning-character fates/cinematics.

## Change control
For any proposed change, record existing decision, proposed change, reason, impact and user approval. Do not implement unapproved changes.

## M4 Draft 0.2 approval — 2026-12-04

The user approved the complete M4 Draft 0.2 proposal. The following are implementation-authorised:
- XP thresholds for Levels 1→30: 300, 317, 334, 350, 367, 384, 401, 418, 435, 451, 468, 485, 502, 519, 535, 552, 569, 586, 603, 620, 636, 653, 670, 850, 912, 975, 1,038, 1,100, 1,200 XP.
- Main-story chapter XP: 850, 1,150, 1,250, 1,400, 1,500, 1,650, 1,655, 1,700 (total 11,155); optional XP: side missions/chains 2,400, exploration/memory sites 1,500, optional elites/challenges 975 (total 4,875).
- Cumulative milestones: 11,155 XP → Level 24; 16,030 XP → Level 29; 1,200 additional XP → Level 30.
- One mastery skill point per level gained; 23 points at Level 24 and 28 at Level 29; sequential node costs 1/2/2/4; respec cannot change occupation.
- Soul Legacy proposal: 24 Legacy Fragments (12 mandatory, 12 optional), three themes × four ranks, two fragments per rank; exact effects/caps remain a separate balancing pass.
- Equipment and economy proposal: Weapon/Armour/Focus/Relic; 60 equipment entries; five rarity tiers; deterministic upgrades; Ashen Marks and Echo Dust; guaranteed mandatory equipment progression; no optional grinding or random-drop dependency for campaign completion.
- Main-story-only campaign viability remains mandatory.

Still open and not implied approved: individual effects for all 36 mastery nodes, final item catalogue/base stats, exact vendor prices, and complete campaign currency/material totals.


## M4-001B mastery effect approval — 2026-12-04

The user approved the complete 36-node Occupation Mastery Effect Matrix by saying “proceed”. The matrix at `docs/M4_MASTERY_EFFECT_MATRIX.md` is the implementation authority for all node names, branch placement, values, triggers and point costs.

Approved cross-system combat interpretations:
- Player incoming percentage damage reduction is one additive pool shared by equipment, Soul Legacy, mastery and temporary defensive abilities, capped at 35% total. Shared Resolve, Soul Intercept and Unseen Passage all contribute; they do not multiply.
- Resolve percentage mitigation first, then apply any finite ward/barrier absorption to the remaining damage, then health. Finite pools do not count toward the percentage cap and never stack with themselves.
- Enemy outgoing-damage reductions share a separate additive 35% cap per attacker/target pair.
- Total combat critical chance is capped at 50%; equipment-derived critical chance is capped at 35 percentage points.
- Keep the approved +30% mastery damage cap per ability, 20% total cooldown-efficiency ceiling and 15% mastery energy-cost-reduction ceiling.
- Boss-control resistance and all matrix proc limits are mandatory.

Implementation order is mandatory: first implement and test unmastered baseline behaviour for Guardian Manifest/ward, Shadow Wall/barrier, Binding Chains restraint/slow/pull, Shadow Decoy targeting/expiry, critical/mark state and Shadow Step return/post-step effects. Then integrate the complete 36-node mastery effect system. These baseline behaviours are not mastery unlocks. No UI, save persistence, final balance or platform verification is implied by design approval.


## M4-001B baseline implementation defaults — prototype-only

Source baseline commit d6ca5587e372defce8d681e5f682ca7e6a878701 uses Guardian Manifest 3s / 8 Spirit pulse damage / 3m radius; Shadow Wall 10% max-health finite barrier / 4s; Binding Chains 10 Shadow damage / 3m radius / 1s root; Marked Prey 5s; Shadow Step return window 2s; and a temporary 1.5 critical-damage multiplier. These are test defaults, not final balance approval. Revisit after Godot runtime evidence.
