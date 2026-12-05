# M4 — Progression and Equipment Specification

**Status:** Draft 0.2 — approved by user on 2026-12-04; M4-001A implementation and Windows desktop verification complete. M4-001B 36-node mastery-effect design approved; baseline behaviour implementation pending.  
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


---

## 8. Draft 0.2 — Complete design proposal (approved 2026-12-04)

The user explicitly approved this complete proposal on 2026-12-04. Values and rules below are approved design authority except where a subsection explicitly labels details as open or requiring a later approval pass.

### 8.1 Character XP curve

**Proposal:** XP thresholds are the amount required to advance from the listed current level to the next level. XP is cumulative and never lost on death, mission replay or respec.

| Current level → next | XP | Current level → next | XP |
|---|---:|---|---:|
| 1 → 2 | 300 | 13 → 14 | 502 |
| 2 → 3 | 317 | 14 → 15 | 519 |
| 3 → 4 | 334 | 15 → 16 | 535 |
| 4 → 5 | 350 | 16 → 17 | 552 |
| 5 → 6 | 367 | 17 → 18 | 569 |
| 6 → 7 | 384 | 18 → 19 | 586 |
| 7 → 8 | 401 | 19 → 20 | 603 |
| 8 → 9 | 418 | 20 → 21 | 620 |
| 9 → 10 | 435 | 21 → 22 | 636 |
| 10 → 11 | 451 | 22 → 23 | 653 |
| 11 → 12 | 468 | 23 → 24 | 670 |
| 12 → 13 | 485 | 24 → 25 | 850 |
| 25 → 26 | 912 | 26 → 27 | 975 |
| 27 → 28 | 1,038 | 28 → 29 | 1,100 |
| 29 → 30 | 1,200 | | |

**Milestone arithmetic:**
- Levels 1 → 24: sum of the first 23 thresholds = **11,155 XP exactly**.
- Levels 24 → 29: next five thresholds = **4,875 XP exactly**.
- Levels 1 → 29: cumulative total = **16,030 XP exactly**.
- Level 30 requires a further **1,200 XP** beyond the approved full-campaign budget. Level 30 is therefore a post-campaign/long-tail milestone, not a required campaign level.
- The larger step at Level 24 is intentional: the main story grants a complete viable build, while optional play funds five additional levels. This creates a noticeable late-game progression stretch; playtesting must confirm it feels rewarding rather than grindy.

**Award rules (Proposed):**
- Grant XP once when a mission objective is first completed; replaying a completed mission grants no repeatable XP.
- Boss XP is included in the relevant mandatory main-mission award. Do not double-pay a boss as both a mission and a boss reward.
- Grant exploration/elite/side-mission XP only for first-time completion or discovery.
- XP gained during a mission is escrowed and awarded at the mission-completion/results point. If the player abandons or fails, no mission-clear XP is paid; any explicitly marked discovery XP already granted remains.
- XP overflow carries across multiple levels in one award. Award one skill point per level crossed.
- At Level 30, XP is capped; no further XP is stored. The approved full-campaign budget reaches only Level 29, so normal campaign content does not waste XP at the cap.

### 8.2 XP budget distribution

**Main-story XP by chapter (Proposed; mandatory first-clear rewards):**

| Chapter | Main-story XP |
|---|---:|
| 1 — The Life Before Darkness | 850 |
| 2 — The Experimental Prison | 1,150 |
| 3 — The Kingdom That Forgot | 1,250 |
| 4 — The Broken Resistance | 1,400 |
| 5 — The Forgotten Civilization | 1,500 |
| 6 — The War of Bound Souls | 1,650 |
| 7 — The Last Boundary | 1,655 |
| 8 — Beyond the Chains | 1,700 |
| **Total** | **11,155** |

These are chapter totals, not per-mission allocations. Each chapter total is to be divided among its mandatory missions and mandatory boss/culmination clear. The player must receive enough XP from the mandatory route alone to hit the exact chapter totals.

**Optional XP (Proposed; 4,875 total):**

| Optional source | Total XP budget | Distribution rule |
|---|---:|---|
| Side missions and side-story chains | 2,400 | Fixed first-clear rewards; weighted toward multi-step chains |
| Exploration discoveries / hidden memory sites | 1,500 | Fixed rewards for authored discoveries, not random drops |
| Optional elite encounters / challenge rooms | 975 | First-clear XP per authored encounter |
| **Total** | **4,875** | |

Optional XP is not required for any story gate, boss damage check, occupation unlock or ending. A player who completes all main missions reaches Level 24. A player who completes all authored optional content reaches Level 29.

### 8.3 Skill points and mastery progression

**Proposed level-up contract:**
- Character starts at Level 1 with zero unspent mastery points.
- Each level gained awards exactly one mastery skill point. No separate skill-point currency is introduced.
- Level 24 grants 23 total points; Level 29 grants 28 total points.
- Existing branch costs remain: node costs 1 / 2 / 2 / 4 in sequence; each branch costs 9; all three branches cost 27.
- At Level 24, the player can complete two full branches (18 points) and invest five points into the third, or distribute points more broadly. This is enough to form a meaningful specialised build before the final chapters.
- At Level 29, the player can complete all 27 nodes in their chosen occupation's tree and retain one unspent point.
- Points are spent only in the permanently selected occupation's tree. No cross-occupation purchases.
- Respec refunds all spent mastery points and returns them to the unspent pool. It does not change occupation. **Proposed cost:** a fixed, escalating in-game currency fee by respec count (free first respec; then 500, 1,000, 2,000, capped at 2,000). No real-money payment and no consumable drop requirement.
- No mastery node should be a mandatory campaign progression gate. Core ability functions remain usable without optional mastery investment.

**Mastery effect authoring rules (Proposed; individual node effects still require a separate approval pass):**
- Each branch's first node is a foundational reliability/efficiency improvement; second and third nodes create distinct tactical choices; fourth node is a defining capstone.
- Avoid flat damage-only nodes across the entire tree. Effects should alter a recognisable play pattern: spirit cooperation/formation, mobility/precision/veil, or spell shaping/constructs/control.
- Keep all three occupations within a comparable power budget. No node may make a basic ability mandatory for a different occupation's viability.
- Mastery modifiers should use explicit additive or multiplicative stacking rules; no hidden stacking or unbounded cooldown reduction.
- The complete 36-node effect matrix is a required design subtask before implementation. This proposal does not claim those effects are final.

### 8.4 Soul Legacy

**Proposal:** Soul Legacy is a separate, account-of-this-campaign progression layer representing memories and willing echoes carried forward by the protagonist. It is not a second skill-point pool and does not replace occupation mastery.

- Resource name: **Legacy Fragments** (working name).
- Earned from first-time main-story chapter milestones, selected side-story conclusions and authored hidden memory sites. Never random enemy drops.
- Proposed total available in one full campaign: 24 fragments — 12 from mandatory chapter milestones and 12 from optional discoveries/side-story conclusions.
- Spend on a small permanent legacy board with three themes: **Vitality** (survivability), **Resonance** (energy/skill sustain), and **Resolve** (defensive recovery/consistency). These are working theme labels.
- Proposed structure: 3 themes × 4 ranks; each rank costs 2 fragments, for 24 total to complete the board. Main-story-only play can buy 6 of 12 ranks; optional play completes the board.
- Effects should be modest, global and occupation-neutral. Proposed per-rank effect budget: approximately 2–3% in a single relevant stat, with hard caps on total health, energy and recovery bonuses. Exact stats and stacking require a dedicated balance pass.
- No Legacy Fragment may be required to unlock a mission, ability, occupation, ending or mandatory boss vulnerability.
- No respec cost is proposed for Legacy initially; if added, it must be a low-friction in-game option and not destroy earned fragments.

**Open for approval:** name, theme names, exact sources, 24-fragment total, board layout, effects and caps.

### 8.5 Equipment and inventory

**Proposed four universal equipment slots:**

| Slot | Item role | Primary stat families |
|---|---|---|
| Weapon | Main offensive identity | Attack, attack speed, critical chance |
| Armour | Core defence | Maximum health, damage reduction |
| Focus | Occupation/skill support | Skill power, energy capacity, cooldown efficiency |
| Relic | Build-shaping utility | Conditional effects, resistance, resource sustain |

- All three occupations can equip every slot. Items may have different flavour text and compatible stat combinations, but no occupation-exclusive slot or required unique item.
- Proposed inventory: 60 item entries, with stackable materials stored separately and not consuming equipment slots. No weight limit.
- One item per slot can be equipped. Replacing gear sends the old item to inventory; if inventory is full, the equip action is blocked with a clear explanation.
- Equipment is earned through authored rewards, vendors and optional encounters. Random drops may supplement but never replace guaranteed story rewards.
- No item durability, breakage, or repair tax.
- No gear score gate for missions.

**Proposed rarity tiers:**
- Common — one basic stat line.
- Uncommon — two modest stat lines.
- Rare — two stat lines with higher rolls or one minor passive.
- Epic — two/three stat lines plus one distinctive passive.
- Legendary — fixed authored identity effect plus controlled stat lines; not required for campaign completion.
- No set bonuses in the first progression implementation. Revisit only after the base equipment model is balanced.

**Proposed upgrade model:**
- Item upgrade ranks 0–5; each rank improves the item's existing primary stat by a small fixed percentage.
- Upgrade requires currency plus a slot-neutral material; no occupation-specific upgrade material.
- Proposed cost per rank: 100 / 150 / 225 / 325 / 450 currency, plus 1 / 1 / 2 / 2 / 3 materials.
- Upgrades are deterministic, never fail, and never destroy or downgrade an item.
- Dismantling returns a small amount of the generic material; selling returns currency. An item cannot be dismantled/sold while equipped.
- No reroll/affix crafting in the first implementation. No paid currency, premium shop or monetisation dependency is included.

**Stat guardrails (Proposed):**
- Use a small, readable stat vocabulary: Attack, Maximum Health, Damage Reduction, Attack Speed, Critical Chance, Skill Power, Energy Capacity, Cooldown Efficiency and selected damage resistances.
- Use caps for multiplicative stats; cooldown efficiency cannot reduce cooldowns by more than 20%; damage reduction cannot exceed 35% from equipment/legacy combined; critical chance cannot exceed 35% from equipment alone.
- Avoid direct percentage increases to every damage source on the same item. Each item should have a clear role and trade-off.
- Final base stats, item numbers, enemy scaling and occupation-specific coefficients require playtest-based balance.

### 8.6 Equipment acquisition and reward guarantees

**Proposed acquisition rules:**
- Guarantee one usable equipment item from the first mandatory boss/major reward sequence in Chapter 1, before the player enters the later campaign progression loop. This satisfies the vertical-slice requirement.
- Mandatory chapter reward cadence: at least one guaranteed equipment item or meaningful upgrade material bundle every chapter after Chapter 1; the exact item should be selected from an authored reward table, not random rarity.
- Optional elite/challenge encounters may grant higher rarity chances, but no mandatory stat check assumes those rewards.
- Every mandatory reward table must be occupation-neutral and useful to at least two different build approaches. Avoid fixed weapon drops that only support one occupation.
- Random drops are bonus-only, first-clear weighted and protected against repeated low-value duplicates. No enemy farming loop is required for baseline gear.
- Vendors provide deterministic fallback items/materials so a player who dislikes random rewards can still maintain a viable loadout.

### 8.7 Currency and economy

**Proposal:** Use one ordinary currency, **Ashen Marks** (working name), plus one generic upgrade material, **Echo Dust** (working name). Keep Legacy Fragments separate and non-farmable.

- Ashen Marks: first-clear mission rewards, side missions, exploration caches and optional encounters. Used for vendor purchases, upgrades and respec fees.
- Echo Dust: authored equipment rewards, dismantling and optional encounters. Used only for equipment upgrades.
- No premium currency, real-money purchase, energy timer or pay-to-progress mechanic.
- Proposed campaign budget target: mandatory story rewards should fund a small number of meaningful upgrades and at least one vendor fallback purchase; optional content funds broader experimentation. Exact mark/dust totals and vendor price list are not yet specified and must be set after the item catalogue and upgrade curve are approved.
- Prevent soft locks: at least one viable equipment path must always be obtainable from mandatory content, with vendor fallback if a random reward is missed.

### 8.8 Reward and progression guardrails

- Main-story XP is fixed and totals 11,155; optional XP is fixed and totals 4,875. No repeatable XP farming.
- Mandatory mission rewards should include a predictable mix of Ashen Marks and equipment/material progression, with boss/culmination rewards included in the chapter budget.
- Optional rewards improve build breadth, rarity access and Legacy completion; they do not unlock campaign-critical mechanics.
- Boss first clears may award an authored item/material plus the mission's XP allocation; never award the same XP twice.
- No mandatory enemy should require a specific occupation, mastery node, Soul Legacy rank, rarity tier or random item.
- Balance target: a main-story-only player at Level 24 with ordinary mandatory rewards can defeat the final boss with competent play; optional rewards reduce execution pressure but do not trivialise encounters.
- The first Ashenbrook vertical slice should include: one mandatory equipment reward, one optional equipment/material reward, a vendor or upgrade interaction only if its UI is in scope later, and no random-drop dependency.

### 8.9 Implementation sequencing after approval

1. **M4-001A — XP and level-up contract:** implement thresholds, XP ledger, award events and one-point-per-level integration; tests for exact Level 24/29 totals, overflow, duplicate mission claims and cap.
2. **M4-001B — Mastery effect design and runtime:** approve all 36 node effects first, then implement effects in a separate coherent task.
3. **M4-001C — Soul Legacy:** implement fragment ledger and board only after its names, sources, costs and effects are approved.
4. **M4-001D — Equipment/inventory:** implement item definitions, four slots, inventory and equip rules only after slot/item/economy approval.
5. **M4-001E — Rewards/economy integration:** authored reward tables, guaranteed first equipment reward and optional reward sources.
6. Antigravity verifies each complete implementation task on the exact commit. Save persistence remains an M5 integration unless separately approved.

### 8.10 Approval checklist

The user can approve the proposal as a whole or request changes. Approval must explicitly cover:
- [ ] XP thresholds, Level 24/29 milestones and Level 30 long-tail threshold.
- [ ] Chapter XP distribution and optional XP source split.
- [ ] Skill-point/mastery spending and respec proposal.
- [ ] Soul Legacy resource, sources, 24-fragment board proposal and effect direction.
- [ ] Four equipment slots, inventory rules, rarity tiers and no-set-bonus first pass.
- [ ] Upgrade costs, currencies, acquisition guarantees and stat guardrails.
- [ ] Reward guardrails and Ashenbrook first equipment reward.

**Current authority:** Draft 0.2 is a review proposal only. No M4 gameplay source implementation is authorised by this document.


## 9. Approval record — 2026-12-04

The user confirmed “all good” after reviewing Draft 0.2. Treat the Draft 0.2 proposal as approved. M4-001 is complete. Begin M4-001A (XP thresholds, XP award ledger and level-up skill-point integration) as the next coherent implementation task. The 36 mastery-node effect matrix, detailed item catalogue/base stats and exact vendor/economy totals remain separate follow-up design work and are not silently finalised by this approval.


## 10. M4-001A implementation record

- Added a campaign XP/level component with the approved Level 1→30 thresholds, first-clear source claim protection, cumulative XP, overflow, cap handling and level-up signals.
- Integrated level-up skill-point awards with the existing occupation mastery ledger. XP earned before the Chapter 2 occupation selection is banked; selecting an occupation must not reset those earned points.
- Automated test: `tests/m4_001a_progression_tests.gd`; Antigravity verified 38/38 tests on `d0380f6df96aa2e54be7b53b6713e0373912a728`. Headless import, changed-script static checks, M1–M3 regression suites, editor startup and windowed M2 arena smoke all passed. Android device/export and release verification remain unverified.
- Persistence, mission-specific XP assignment and UI remain outside M4-001A.

## 11. M4-001B mastery effect design

- Design-only proposal is maintained in `docs/M4_MASTERY_EFFECT_MATRIX.md` (Draft 0.1; awaiting user approval).
- The proposal covers all 36 nodes, per-node effect values and triggers, additive stacking/caps, boss-control limits and baseline ability dependencies.
- No mastery effect source implementation is authorised until the user approves the complete matrix.


## 12. M4-001B mastery effect approval and implementation contract

The user approved the complete 36-node matrix on 2026-12-04. The authoritative node values and triggers are in [M4_MASTERY_EFFECT_MATRIX.md](M4_MASTERY_EFFECT_MATRIX.md).

Approved global interpretations:
- All player incoming percentage damage reduction shares a 35% additive cap across equipment, Soul Legacy, mastery and temporary defensive abilities. Shared Resolve, Soul Intercept and Unseen Passage contribute to this same pool.
- Percentage mitigation is resolved before finite ward/barrier absorption; finite pools do not count toward the percentage cap and never stack with themselves.
- Enemy outgoing-damage reductions use a separate additive 35% cap per attacker/target pair.
- Total combat critical chance is capped at 50%; equipment-derived contribution is capped at 35 percentage points.
- The 20% total cooldown-efficiency cap, 15% mastery energy-cost-reduction cap, and +30% mastery damage cap per ability remain in force.

Implementation order:
1. Implement and test all required unmastered baseline ability behaviours.
2. Integrate the 36 mastery modifiers and proc rules against those baseline behaviours.
3. Run the full M1–M4 regression set, editor startup and arena smoke on the exact implementation commit.
4. Keep Android device and release verification separately labelled; do not infer them from desktop tests.

No mastery runtime effect is considered implemented until its prerequisite base ability works without the corresponding mastery purchase.


## 13. M4-001B baseline ability-state implementation

Baseline source implementation is committed at d6ca5587e372defce8d681e5f682ca7e6a878701. It supplies Guardian Manifest's active pulse, Shadow Wall's finite barrier, Binding Chains damage/restraint, Marked Prey state, Shadow Decoy lifecycle/targeting, enemy root/slow/mark/pull hooks, critical chance caps and Shadow Step return timing/collision-safe return primitive. Decoy, return, slow and pull activations remain tied to their respective mastery nodes.

The first-pass defaults are provisional test values only: Guardian Manifest 3s / 8 Spirit damage / 3m radius; Shadow Wall 10% max-health barrier / 4s; Binding Chains 10 Shadow damage / 3m radius / 1s root; Marked Prey 5s; Shadow Step return window 2s. No mastery stat modifiers are enabled. Godot verification is pending.
