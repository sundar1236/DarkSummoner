# M4 — Progression and Equipment Specification

**Status:** Draft 0.1 — design audit started; not approved for gameplay implementation.  
**Branch:** `development/godot-4.7.2-foundation`  
**Design authority:** `docs/DECISIONS.md`  
**Predecessor:** M3-002 (closed for Windows desktop prototype scope).

## 1. Purpose

Build the progression layer that connects character XP and level-ups, occupation mastery, Soul Legacy, equipment, and campaign rewards. The main campaign must make a normally progressing player capable of completing the story; optional exploration should provide stronger or more specialised builds without becoming mandatory grinding.

Approved design principle: **“The main story makes the player capable; exploration makes the player exceptional.”**

## 2. Approved constraints (locked)

| Area | Approved rule |
|---|---|
| Character level cap | Level 30 |
| Main-story XP budget | 11,155 XP; reaches Level 24 |
| Optional-content XP budget | 4,875 XP |
| Full-campaign XP budget | 16,030 XP; reaches Level 29 |
| Skill-point award | 1 skill point per character level-up |
| Occupation mastery | 3 branches × 4 nodes per occupation |
| Mastery costs | 1 + 2 + 2 + 4 = 9 points per branch; 27 points for all 12 nodes |
| Campaign viability | Main-story-only progression must remain sufficient to complete the campaign |
| Respec | May cost in-game resources; cannot change the permanent occupation |
| Occupation | Exactly one permanent occupation, chosen at the beginning of Chapter 2 |

The XP budgets and level milestones are approved targets, not a defined per-level XP curve. Do not infer a curve or distribute XP among missions without approval.

## 3. M4 workstreams

### M4-A — Character XP and levels
- Define XP sources and award timing.
- Define the XP threshold for each level while preserving the approved cumulative budgets and milestone levels.
- Define overflow handling, level-up sequencing and level-cap behaviour.
- Award exactly one skill point for each level gained.
- Connect level-up awards to the existing occupation mastery ledger without bypassing its prerequisites or costs.

### M4-B — Occupation mastery progression
- Reuse the existing three-branch/four-node ledger for each occupation.
- Apply approved point costs and sequential prerequisites.
- Define the actual gameplay effect of each mastery node before implementing stat modifiers.
- Keep occupation selection permanent; respec cannot change occupation.
- Do not invent mastery effects from node names alone.

### M4-C — Soul Legacy
- Define the progression resource, earning sources, spending, limits and effects.
- Keep Soul Legacy distinct from occupation mastery and equipment.
- All numerical values, caps and effect details remain open.

### M4-D — Equipment and inventory
- Four equipment slots are recorded in DECISIONS.md as a proposal pending finalisation, not an approved implementation contract.
- Confirm slot names, item categories, equip restrictions, inventory capacity/stacking, rarity tiers, attributes, upgrade rules and dismantle/sell rules.
- Exact stats, costs, upgrade materials and drop rates remain open.
- Equipment must support all three occupations without making any occupation dependent on a specific random drop.

### M4-E — Rewards and economy
- Define XP, equipment, currency and material reward rules for main missions, side missions, exploration, elite encounters and first-time boss clears.
- Main-story rewards must support the approved Level 24 target without optional-content grinding.
- Optional rewards may improve build quality but must not gate campaign completion.
- Exact quantities, drop tables, currencies and prices remain open.

## 4. Explicitly not approved / do not implement yet

- Per-level XP thresholds or per-mission XP allocations.
- Soul Legacy values, caps, upgrade paths or effects.
- Four equipment slots as a final locked design; slot names and item taxonomy.
- Rarity names/probabilities, item stats, set bonuses, upgrade costs/materials, drop rates and vendor prices.
- Currency types, economy sinks and reward quantities.
- Mastery node gameplay effects and numerical modifiers.
- Any random reward rule that can make the main campaign require grinding.

## 5. Dependencies and implementation boundaries

- M3-001 occupation definitions and M3-002 mastery ledger are the technical baseline.
- M3-002 prototype ability values are not final balance values.
- M4 design must be approved before implementing unresolved numerical rules.
- Save persistence and campaign checkpoint/reload integration belong to M5 unless a narrowly scoped M4 interface is explicitly approved.
- No UI, art, VFX or audio work is included in this design audit.
- One coherent implementation task per commit; no branch creation, force-push or merge to main.
- Antigravity owns Godot import/static/editor/runtime/device verification. ChatGPT must not claim local Godot verification.

## 6. Design acceptance criteria

- [ ] Every approved progression rule is represented without contradiction.
- [ ] XP thresholds and award distribution reach Level 24 from main-story XP and Level 29 from total campaign XP, with cap 30.
- [ ] Skill-point totals and mastery purchase costs/prerequisites are mathematically consistent.
- [ ] Soul Legacy has a distinct, approved progression contract.
- [ ] Equipment slots, item taxonomy, rarity, stats and upgrade economy are explicitly approved.
- [ ] Main, optional and boss reward rules preserve campaign viability without grinding.
- [ ] Open decisions are clearly labelled and not treated as implementation authority.
- [ ] User approves the final M4 design before implementation begins.

## 7. Current task

**M4-001 — Progression and Equipment Design Audit**  
Owner: ChatGPT.  
Status: In progress — design inventory and decision capture only.  
Next: present a concrete, internally consistent progression/equipment proposal for approval. Do not modify gameplay source until the numerical systems and open design decisions are approved.
