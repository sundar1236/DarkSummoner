# M4-001B — Occupation Mastery Effect Matrix

**Status:** Approved design baseline — user approved on 2026-12-04; source implementation committed, Godot verification pending.  
**Branch:** `development/godot-4.7.2-foundation`  
**Design baseline:** Approved M4 Draft 0.2, M3 occupation kits/mastery ledger, and verified M4-001A progression.  
**Scope:** Define the gameplay effect and tuning contract for all 36 occupation mastery nodes. This document is design authority only after explicit user approval; it does not authorise runtime implementation yet.

## 1. Locked structure

- Three permanent occupations: Soul Binder, Shadow Assassin and Shadow Mage.
- Three branches per occupation, four sequential nodes per branch.
- Node costs remain **1 / 2 / 2 / 4**; each branch costs 9 points and one occupation's complete tree costs 27.
- One mastery point per character level gained. Main-story-only Level 24 grants 23 points; full authored campaign Level 29 grants 28.
- No mastery node is a campaign gate. Each active ability's baseline function remains available without mastery investment.
- Mastery effects improve a playstyle; they do not unlock the ability itself.
- No cross-occupation purchases. Respec rules remain those approved in M4 Draft 0.2.

## 2. Global effect and stacking rules

1. **Reference values:** Percentages apply to the current base ability value before equipment and Soul Legacy modifiers. Where an exact prototype value is mentioned, it is a reference point from M3-002, not a claim that prototype tuning is final.
2. **Damage:** Mastery damage bonuses for the same ability add together, not compound. A single ability's total mastery damage bonus is capped at **+30%**. Conditional bonuses apply only while their stated condition is true.
3. **Cooldown:** Mastery cooldown reductions are additive with equipment/legacy cooldown efficiency and share the approved **20% total cooldown-efficiency ceiling**. Cooldowns never fall below 80% of their unmodified base value.
4. **Energy:** Mastery energy-cost reductions are additive and capped at **15% total cost reduction**. Costs are rounded up to the next whole energy point. No mastery increases the 100-point ultimate capacity or changes the approved 8-energy successful-basic-hit prototype rule.
5. **Healing and barriers:** Healing cannot exceed missing health. Barrier effects do not stack with themselves; recasting refreshes duration and replaces remaining barrier strength rather than adding it. Barrier strength is capped at 20% of maximum health from mastery.
6. **Control and bosses:** Slow, pull, blind, taunt and other control effects have reduced duration/strength against bosses and major bosses; bosses cannot be permanently displaced or locked out of actions. Control durations do not stack: a reapplication refreshes the stronger remaining effect only.
7. **Trigger discipline:** Every proc has an explicit internal cooldown or one-trigger-per-cast limit. Multi-hit/area abilities cannot multiply a single-target proc against a crowd unless the node explicitly says per-target.
8. **No hidden global bonuses:** Effects apply only to the named ability, named target condition or named defensive window. They do not silently increase all damage, all attack speed or all survivability.
9. **Baseline first:** Guardian Manifest, Shadow Wall, Binding Chains, decoy behaviour, critical hits and control effects must have functional unmastered baseline implementations before their mastery bonuses are enabled. A mastery node may enhance, never supply a mandatory core ability function.
10. **Balance target:** Occupations must remain comparably viable. Soul Binder emphasises sustain, coordinated spirit pressure and protection; Shadow Assassin emphasises precision, repositioning and punish windows; Shadow Mage emphasises ranged shaping, constructs and controlled space.



## 2.1 Approved cross-system combat guardrails — 2026-12-04

The user approved the complete 36-node matrix by saying “proceed”. The following interpretations resolve the matrix's previously open stacking references without changing any node's identity or proposed value:

- **Player damage reduction:** one additive pool shared by equipment, Soul Legacy, mastery and temporary defensive abilities; the combined reduction is capped at **35%**. Shared Resolve (8%), Soul Intercept (10%) and Unseen Passage (15%) contribute to this same cap. They do not multiply one another. If multiple sources are active, add their percentages and clamp the final total to 35%.
- **Soul Intercept ordering:** calculate the capped percentage mitigation first; Soul Intercept is included in that percentage pool, not applied as a second uncapped reduction layer. Any remaining damage is then absorbed by an active finite ward/barrier, then applied to health. Ward/barrier pools are finite health-based absorption and do not count as percentage damage reduction.
- **Enemy outgoing-damage reduction:** effects such as Silent Field, Nightfall/Dread and Null Zone share a separate **35% outgoing-damage-reduction cap per attacker/target pair**. Their values add, do not multiply; boss-halving is applied to each effect before the cap. This is distinct from the player's incoming-damage-reduction pool.
- **Critical chance:** equipment-derived critical chance remains capped at **35 percentage points**. Total combat critical chance from base, equipment and mastery is capped at **50%**. Weakness Exploit adds 10 percentage points only while its marked-target condition is valid.
- **Cooldown and energy:** the approved 20% total cooldown-efficiency ceiling and 15% mastery energy-cost-reduction ceiling remain unchanged. Round final energy costs up to a whole point after applying reductions.
- **Damage bonuses:** bonuses for one ability add together and are clamped to the matrix's +30% mastery-only cap for that ability. Conditional marked-target/low-health bonuses remain conditional and are included in that cap.
- **Finite barriers and wards:** a recast replaces the active pool and refreshes its timer; it never adds to an existing pool. Shadow Wall's mastery branch maximum is 20% max health. Eternal Pact's ward is a separate 12% max-health pool tied to Guardian Manifest duration.
- **Boss controls:** boss/major-boss mitigation of control values is applied before any duration/strength cap; bosses cannot be taunted by Shadow Decoy or permanently displaced/locked.

These are approved implementation interpretations for M4-001B. They do not finalise equipment item stats, Soul Legacy effects, or global enemy balance.

## 3. Soul Binder

Identity: medium-range spirit cooperation, coordinated pressure and defensive support.

### Branch A — Soul Pact

| Order / cost | Node | Proposed effect |
|---|---|---|
| 1 / 1 | **Soul Link** | Spirit Call restores **2% of the Binder's maximum health** when it hits at least one enemy. Trigger limit: once every **8 seconds**. Multiple enemies hit by the same cast do not multiply the heal. |
| 2 / 2 | **Shared Resolve** | While Guardian Manifest is active, the Binder takes **8% less incoming damage**. This is a personal defensive modifier; it does not require or imply a companion AI. |
| 3 / 2 | **Resonant Bond** | Hitting an enemy with Spirit Call empowers the Binder's next Wraith Strike cast within **4 seconds**, adding **15% damage**. The empowerment is consumed on cast, including a miss. |
| 4 / 4 | **Eternal Pact** | Guardian Manifest creates a one-time ward equal to **12% maximum health** when cast. The ward lasts only for Guardian Manifest's active duration, does not stack, and is replaced on recast. |

### Branch B — Spirit Manifestation

| Order / cost | Node | Proposed effect |
|---|---|---|
| 1 / 1 | **Spirit Call** | Spirit Call damage increases by **15%** and its targeting range increases by **1 metre** (M3 reference: 18 damage / 8 m). |
| 2 / 2 | **Wraith Strike** | Wraith Strike damage increases by **10%** and line width increases by **20%** (M3 reference: 22 damage / 1.25 m width). |
| 3 / 2 | **Guardian Manifest** | Guardian Manifest duration increases by **1 second** (M3 reference: 3 seconds). Any baseline pulse damage remains separately tuned; this node does not add a new pulse. |
| 4 / 4 | **Spirit Convergence** | Ancestral Ascendance damage increases by **12%** and its radius increases by **0.5 metres** (M3 reference: 48 damage / 5 m radius). |

### Branch C — Soul Command

| Order / cost | Node | Proposed effect |
|---|---|---|
| 1 / 1 | **Focused Command** | Spirit Call and Wraith Strike energy costs are reduced by **10%**, subject to the global 15% mastery energy-reduction cap and round-up rule (M3 reference costs: 20 and 25). |
| 2 / 2 | **Soul Intercept** | While Guardian Manifest is active, it absorbs **10% of incoming damage** that would otherwise reach the Binder, before the remaining damage is processed. This is a separate mitigation layer and must respect the global damage-reduction ceiling. |
| 3 / 2 | **Resonance Burst** | Every **third successful basic hit** while Guardian Manifest is active releases one short-range spirit pulse for **12 shadow damage** to nearby enemies. Internal limit: one pulse every **3 seconds**; no energy is generated by the pulse. |
| 4 / 4 | **Ancestral Chorus** | Ancestral Ascendance gains **15% damage**. For each enemy hit, restore **3 energy**, capped at **12 energy per cast**. The energy return occurs once per target per cast. |

## 4. Shadow Assassin

Identity: close-range precision, repositioning and burst.

### Branch A — Shadow Movement

| Order / cost | Node | Proposed effect |
|---|---|---|
| 1 / 1 | **Shadow Step** | Shadow Step maximum collision-safe travel increases by **1 metre** (M3 reference: up to 5 m). It does not bypass walls or alter vertical position. |
| 2 / 2 | **Veil Dash** | After Shadow Step completes, movement speed increases by **15% for 2 seconds**. Recasting Shadow Step refreshes the duration; the bonus does not stack. |
| 3 / 2 | **Phantom Return** | After Shadow Step, the Assassin may reactivate the same ability within **2 seconds** to return toward the starting position, limited by collision-safe movement and the original maximum travel distance. The return consumes the normal ability cooldown/energy only once per initial cast; the return cannot pass through geometry. |
| 4 / 4 | **Unseen Passage** | Shadow Step grants **15% damage reduction for 1.5 seconds** after arrival. This defensive window does not stack with itself and remains subject to the combined damage-reduction ceiling. |

### Branch B — Lethal Precision

| Order / cost | Node | Proposed effect |
|---|---|---|
| 1 / 1 | **Marked Prey** | Marked Prey applies a **5-second mark**. The Assassin deals **8% more damage** to the marked target with basic attacks and occupation abilities. Only one target can be marked at a time. |
| 2 / 2 | **Twin Execution** | Twin Execution deals **15% more damage** to a marked target. The bonus is conditional and additive with other mastery damage bonuses. |
| 3 / 2 | **Weakness Exploit** | Critical chance against the marked target increases by **10 percentage points**. Critical chance remains subject to the equipment critical-chance ceiling and a proposed **50% total combat cap**. |
| 4 / 4 | **Final Severance** | Twin Execution deals an additional **20% damage** when used against a marked target at or below **25% health**. This is bonus damage, not an instant kill; bosses are not exempt from damage but remain subject to their normal health and phase rules. |

### Branch C — Veil Techniques

| Order / cost | Node | Proposed effect |
|---|---|---|
| 1 / 1 | **Shadow Decoy** | Shadow Step leaves a decoy at the departure point for **1.5 seconds**. Nearby ordinary enemies prioritise the decoy while it exists. Decoy health equals **15% of the Assassin's maximum health**; bosses cannot be taunted by it. |
| 2 / 2 | **Veil Counter** | When the Assassin avoids an enemy hit during the existing dodge protected window, the next basic attack within **3 seconds** deals **20% bonus damage** and restores **5 energy**. Trigger limit: once every **4 seconds**. |
| 3 / 2 | **Silent Field** | While a Shadow Decoy exists, enemies within **3 metres** of it deal **10% less damage** to the Assassin. This does not stack with itself; bosses receive half the reduction. |
| 4 / 4 | **Nightfall** | Thousandfold Eclipse applies **Dread** to enemies hit, reducing their outgoing damage by **15% for 3 seconds**. Bosses receive half the reduction and duration. Dread does not stack; reapplication refreshes duration. |

## 5. Shadow Mage

Identity: ranged damage, defensive constructs and battlefield control.

### Branch A — Shadow Sorcery

| Order / cost | Node | Proposed effect |
|---|---|---|
| 1 / 1 | **Shadow Bolt** | Shadow Bolt damage increases by **15%** and range increases by **2 metres** (M3 reference: 16 damage / 12 m). |
| 2 / 2 | **Umbral Lance** | Shadow Bolt pierces the first enemy hit and can strike **one additional enemy** behind it for **65% of the bolt's normal damage**. It cannot hit the same enemy more than once. |
| 3 / 2 | **Void Burst** | Shadow Bolt's impact deals **40% of its normal damage** in a **1.5-metre radius** around the primary target. The primary target receives the normal direct hit plus no duplicate splash damage. |
| 4 / 4 | **Eclipse Nova** | Abyssal Cataclysm damage increases by **12%** and radius increases by **0.75 metres** (M3 reference: 52 damage / 5.5 m radius). |

### Branch B — Shadow Constructs

| Order / cost | Node | Proposed effect |
|---|---|---|
| 1 / 1 | **Shadow Wall** | Shadow Wall barrier strength increases to **15% of maximum health** and its duration increases by **1 second** (M3 reference duration: 4 seconds). |
| 2 / 2 | **Binding Chains** | Binding Chains radius increases by **0.75 metres** (M3 reference: 3 m). Its baseline restraint/control duration is not increased by this node. |
| 3 / 2 | **Phantom Spear** | While Shadow Wall is active, the first enemy that damages the barrier each second is struck by a returning spear for **10 shadow damage**. Maximum: one spear per second; no proc from damage-over-time ticks. |
| 4 / 4 | **Living Construct** | Shadow Wall duration increases by a further **1 second** and barrier strength increases by a further **5 percentage points** of maximum health. Total mastery barrier strength from this branch is **20% maximum health**; recasts replace, never stack, the barrier. |

### Branch C — Abyssal Control

| Order / cost | Node | Proposed effect |
|---|---|---|
| 1 / 1 | **Grasping Field** | Binding Chains applies a **15% movement slow for 2 seconds** to affected ordinary enemies. Bosses receive half the slow for half the duration. |
| 2 / 2 | **Abyssal Pull** | On cast, Binding Chains pulls ordinary enemies up to **1.5 metres** toward its centre, stopping at collision geometry. Bosses and major bosses are displaced by at most **0.5 metres** and cannot be interrupted by the pull. |
| 3 / 2 | **Null Zone** | Enemies affected by Binding Chains deal **10% less damage for 2 seconds**. Bosses receive half the reduction. This debuff does not stack; reapplication refreshes duration. |
| 4 / 4 | **Abyssal Dominion** | Binding Chains radius increases by a further **0.5 metres** and its control duration increases by **1 second**. The combined Grasping Field slow remains subject to the control/boss rules above; this node adds no additional damage. |

## 6. Branch identity and build outcomes

| Occupation | Branch | Primary role | Build expression |
|---|---|---|---|
| Soul Binder | Soul Pact | Sustain and protection | Self-healing, mitigation during Guardian Manifest, one controlled ward |
| Soul Binder | Spirit Manifestation | Spirit ability potency | Stronger single-target/line tools, longer Guardian window, improved ultimate |
| Soul Binder | Soul Command | Resource and coordinated pressure | Lower core costs, barrier interception, timed pulse and ultimate energy return |
| Shadow Assassin | Shadow Movement | Repositioning and survival | Longer step, movement burst, optional return, post-step protection |
| Shadow Assassin | Lethal Precision | Mark and execute pressure | Single-target mark, marked-target damage, crit window and low-health finisher |
| Shadow Assassin | Veil Techniques | Evasion and deception | Decoy, dodge counter, decoy field and ultimate debuff |
| Shadow Mage | Shadow Sorcery | Ranged spell shaping | Stronger/ranged bolt, pierce, splash and improved ultimate |
| Shadow Mage | Shadow Constructs | Defensive structure and retaliation | Stronger/longer wall, wider chains, retaliation spear and reinforced wall |
| Shadow Mage | Abyssal Control | Space control and weakening | Slow, pull, outgoing-damage reduction and longer/wider restraint field |

## 7. Point-budget and build checks

- At Level 24, **23 points** allow two complete branches (18) plus five points in a third branch. This yields two complete specialisations and the first two nodes of a third branch, or another legal sequential distribution.
- At Level 29, **28 points** buy all 27 nodes in one occupation tree with one point remaining.
- No branch or node is required to unlock the occupation's four active abilities or complete a chapter.
- A Level 24 build can complete any two branches, so each occupation can choose a distinct pair of roles without needing optional XP.
- The full tree's 27-point cost is below the 28-point Level 29 budget and above the 23-point main-story budget, preserving the approved progression philosophy.

## 8. Implementation dependencies and non-goals

Before mastery modifiers can be implemented, the base abilities must have reliable, testable baseline behaviour for:
- Guardian Manifest's defensive/ward interaction;
- Shadow Wall barrier absorption and lifetime;
- Binding Chains restraint, slow and collision-safe pull;
- Shadow Decoy enemy prioritisation and expiry;
- critical-hit calculation and marked-target state;
- Shadow Step's optional return leg and post-step effects.

The underlying systems must be functional and independently testable at baseline, but the following enhanced behaviours remain mastery-gated exactly as their node descriptions specify: Shadow Decoy deployment (Shadow Decoy), Phantom Return (Phantom Return), Binding Chains slow (Grasping Field), and collision-safe pull (Abyssal Pull). Baseline Shadow Step travel, Binding Chains damage/restraint, critical/mark state, Guardian Manifest and Shadow Wall must work without mastery. The node descriptions are authoritative for these four enhancements.

Out of scope for this design:
- changing the approved node names, branch labels, point costs or XP progression;
- occupation switching, cross-tree purchases or campaign gates;
- UI, animation, VFX/SFX, save persistence and mission reward allocation;
- final equipment/Soul Legacy modifiers or complete enemy/boss balance;
- claiming any of these effects are implemented or Godot-verified.

## 9. Approval record — 2026-12-04

The user approved the complete 36-node matrix and global effect rules by saying “proceed”. The cross-system interpretations in Section 2.1 are now part of the approved implementation contract. The baseline ability dependencies in Section 8 are prerequisites, not mastery unlocks.

**Current status:** Approved design; all 36 node effects are represented in committed source. Godot verification is pending. Section 8 was reconciled on 2026-12-04: core ability systems remain baseline; Shadow Decoy, Phantom Return, Grasping Field slow and Abyssal Pull remain node-gated enhancements.
