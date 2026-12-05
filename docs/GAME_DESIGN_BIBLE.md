# Dark Summoner — Game Design Bible

**Authority:** Approved decisions only. This document consolidates the game's enduring design. Detailed chapter content and numerical system rules remain in the linked specifications and registers.  
**Last consolidated:** 2026-12-06  
**Status vocabulary:** Approved / Proposed / Open / Superseded. Only Approved content authorises implementation.

## 1. Product identity

> **Scope lock — redesigned game only.** This Bible describes the redesigned Dark Summoner. All pre-redesign game concepts, storylines, characters, mission structures, systems, art direction and progression models are excluded. Do not import or infer redesigned requirements from legacy GDDs or implementation documents. Missing redesign details remain Open until approved.

- Genre: 3D dark-fantasy survival-action RPG with roguelite progression elements.
- Presentation: fully 3D, premium stylised low-poly (not toy-like), angled top-down camera.
- Primary orientation: landscape, 16:9 reference composition with responsive landscape support.
- Platforms: Android-first; Windows and iOS planned.
- Campaign: eight connected, handcrafted story regions. This is not an empty open world or an endless arena.
- Combat: automatic basic attacks; player-controlled manual skills and dodge.
- Player fantasy: an anti-hero forced into a villain's role by necessity. The central motivation is freedom.
- Visual target: readable silhouettes, combat tells and interaction targets at mobile resolution.

## 2. Core premise and protagonist

The protagonist begins after losing their freedom. A hidden organisation erases identities/memories and experiments to suppress or control unusual potential. The protagonist's shared innate talent is **Communion with Forgotten Souls**; it is not the Soul Binder occupation.

The player permanently chooses exactly one of three occupations at the beginning of Chapter 2, after the awakening/selection gate is explicitly unlocked. Earlier behaviour may influence presentation or hints but must never secretly select or lock an occupation. The three occupations are publicly forbidden and feared; stigma is not proof of evil and changes gradually through witnessed actions.

All three occupations must be equally viable through the full campaign. Story dialogue, interactions, mission approaches and skills may vary, but no occupation may be required to complete the campaign.

### Occupations

| Occupation | Identity | Mastery branches |
|---|---|---|
| Soul Binder | Medium-range spirit cooperation, coordinated pressure and defensive support | Soul Pact; Spirit Manifestation; Soul Command |
| Shadow Assassin | Close-range precision, repositioning and burst | Shadow Movement; Lethal Precision; Veil Techniques |
| Shadow Mage | Ranged damage, defensive constructs and battlefield control | Shadow Sorcery; Shadow Constructs; Abyssal Control |

Each campaign has one permanent occupation. Respec may reset mastery purchases for an approved in-game cost but cannot change occupation.

### Predecessor

An earlier talented person resisted an unknown entity and was killed; their remaining will/echo persists through forgotten souls. They help break suppression and enable the Chapter 2 awakening, but cannot fight for the protagonist or solve problems. They are not a permanent companion/master; their original occupation is not a fourth player choice.

Approved phrase: **“I unshackle yours. Now… unshackle theirs.”**

Identity, name, gender, history and original occupation remain open.

## 3. Campaign canon — eight chapters

1. **The Life Before Darkness** — Ashenbrook; major boss: Hunter.
2. **The Experimental Prison** — Hollow Sanctum; Warden of Suppression is not a major campaign boss.
3. **The Kingdom That Forgot** — Veyr / Greyhaven.
4. **The Broken Resistance** — Ashen Marches / Cinderhold.
5. **The Forgotten Civilization** — Veiled Expanse / Aethrion / City Beneath / Mnemonic Spire; major boss: Ancient Guardian.
6. **The War of Bound Souls** — Shattered Deep / Vhal'Kora; major boss: Bound Commander.
7. **The Last Boundary** — Null Expanse / Threshold / Boundary / Silent Axis; major boss: Gatekeeper.
8. **Beyond the Chains** — Pale Dominion; final major boss/entity: The Stillness.

There are five major campaign bosses: Hunter, Ancient Guardian, Bound Commander, Gatekeeper and The Stillness. The Chapter 2 Warden is not one of them.

### Continuity invariants

- The Stillness is not identified as an established entity before Chapter 8.
- Eira investigates independently after Chapter 1.
- Hunter and Vael remain ideological opponents, not automatic allies.
- Returning characters appear conditionally; do not assume every character survives or returns.
- The predecessor is not a permanent ghost companion.
- Aethrion created the Boundary as protective containment. It was not originally created by The Stillness to imprison the world.
- The Memory Archive preserved memories and testimony. Their accumulated memories developed an emergent consciousness: The Stillness.
- The organisation modifies protective systems; The Stillness exploits those changes.
- Do not invent founders, hierarchy, exact timeline, limits or identity details for unresolved entities.

## 4. Chapter 1 — approved Ashenbrook baseline

Approved nine-main-mission sequence:
1. The Unfinished Battle
2. A Place to Call Home
3. The Missing
4. Beyond the Watch
5. Voices Beneath Stone
6. The Records That Changed
7. The Abandoned Outpost
8. No Way Back
9. The Hunter

Settlement outcome: Ashenbrook survives the Hunter's capture event but is changed by it. It is neither destroyed nor wholly lost.

Daren is Ashenbrook's blacksmith and equipment contact. His personal thread concerns a missing family member; his workshop and the settlement's ability to endure are part of the local story. **The Unfinished Battle is main mission 1, never Daren's optional side mission.**

Forgotten Soul encounter dialogue:
- “Don't let them take the names.”
- “You can hear me?”
- “Apparently.”
- “They said no one would remember.”
- “I don't know who you are.”
- “Then remember what I say.”

Memory imagery: a lantern, covered carriage, escorted people and a symbol on a metal container. The encounter communicates through fragmented memories and impressions, not a permanent spirit companion.

Qualitative reward path: basic weapon/starter equipment from the settlement; first meaningful equipment upgrade in the wilderness; memory-related crafting material at a shrine; rare upgrade material and experimental-equipment clue at the abandoned outpost; unique accessory or special crafting component from optional Memory Keeper encounter. The Hunter finale is a story capture event, not ordinary boss loot.

Chapter 1 main-story XP budget is 850 XP. Per-mission allocation remains open. Exact item catalogue, rarity and base stats remain open.

## 5. Endings

Three independent post-final-battle choices, not occupation-dependent and with no outcome preview. Earlier choices affect details but never remove an ending.

1. **The Unshackler** — “No being shall ever own another's freedom.”
2. **The Sovereign** — “If someone must bear the burden of ruling, let it be me.”
3. **The Reforger** — “The world does not need another master. It needs another way.”

All endings carry moral costs.

## 6. Combat and progression principles

- Automatic basic attacks; three active skills and one ultimate are the planned ability layout.
- Dodge is essential defensive counterplay; the protected window is an explicit gameplay contract.
- Approved damage types: Physical, Shadow, Spirit and rare Pure.
- Main-story completion must not require optional grinding.
- No enemy, gear, mastery or occupation should trivialise early encounters or invalidate the others.
- Balance values marked prototype/greybox are not final approvals.
- Do not add monetisation, online requirements or premium progression without a separate user decision.

## 7. Design authority and change control

- `DECISIONS.md` records approvals, proposals and open decisions; this Bible is the readable consolidated overview.
- Detailed approved mastery values are in `M4_MASTERY_EFFECT_MATRIX.md`.
- XP, equipment and progression contracts are in `M4_PROGRESSION_EQUIPMENT_SPEC.md` and `DECISIONS.md`.
- Chapter/mission content must be tracked in `CAMPAIGN_CONTENT_BIBLE.md` as it is approved.
- If documents conflict, stop implementation. Record the conflict and ask the user; never silently choose the newest-looking draft.
- Proposed change record: current decision, proposed change, reason, narrative/gameplay/technical impact, migration impact and explicit user approval.
