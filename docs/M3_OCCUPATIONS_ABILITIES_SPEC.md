# M3-001 — Occupation Selection and Ability Runtime Foundation

- Status: **Source implementation committed; Godot verification pending Antigravity**
- Owner: ChatGPT for source implementation/review/docs; Antigravity for Godot import, parser, editor, runtime and device verification.
- Branch: `development/godot-4.7.2-foundation`
- Base commit: `d7dabe7af3a5246b48ea8346ea9073fc6c364985`
- Engine: Godot 4.7.2, typed GDScript.

## 1. Purpose

Introduce the reusable occupation identity and ability activation foundations without inventing unapproved occupation-specific skill effects or progression values.

## 2. Approved occupation definitions

Exactly three campaign occupations are available:

| Occupation | Approved mastery branches |
|---|---|
| Soul Binder | Soul Pact; Spirit Manifestation; Soul Command |
| Shadow Assassin | Shadow Movement; Lethal Precision; Veil Techniques |
| Shadow Mage | Shadow Sorcery; Shadow Constructs; Abyssal Control |

Each occupation exposes exactly these three branch labels in its data resource. The labels and branch structure are approved. Individual mastery node names/effects, point thresholds and skill effects are not defined by this task.

## 3. Selection contract

- The player has exactly one occupation for a campaign.
- The selection flow is unlocked explicitly by the Chapter 2 progression/awakening flow; this task exposes `unlock_selection()` for that future caller.
- Selection before unlock is rejected.
- The first valid selection succeeds and emits `occupation_selected`.
- A second selection or another unlock attempt is rejected.
- `reset_for_new_campaign()` is reserved for a future new-campaign lifecycle; it is not a respec or mid-campaign switch.
- Persistence and chapter gating implementation belong to future campaign/save systems.

## 4. Ability runtime contract

- Four supported loadout slots: Active 1, Active 2, Active 3 and Ultimate.
- Ability data stores an identifier, display label, slot, cooldown duration and energy cost.
- Loadout configuration is atomic; null/invalid definitions and duplicate slots reject the complete candidate loadout without replacing the current one.
- Activation is requested through `try_activate(slot, target)`.
- Shared validation rejects activation when the actor is missing/dead, currently dodging, the slot is not equipped, cooldown remains, or configured energy is insufficient.
- A successful request consumes its configured energy cost, starts that slot's cooldown and emits `activation_requested` exactly once.
- Energy capacity/current value are configured externally. This task defines no fixed capacity, cost, generation, regeneration or combat reward.
- The controller deliberately does not execute effects or mutate targets. Occupation-specific effect implementations are a later approved scope and subscribe to the activation request contract.

## 5. Integration

- Both controllers are children of the reusable player scene.
- Existing automatic basic attacks, player health, movement and dodge remain owned by their existing components.
- No occupation selection UI, skill buttons, touch layout, save serialization or campaign chapter state is added.

## 6. Explicitly open / excluded

Do not infer or implement:
- Final names, effects, targeting, animations, VFX or balance for occupation skills.
- Final exclusive innate-talent names or effects.
- Mastery node effects, prerequisites, costs or point awards.
- Energy generation/recovery rules and ultimate thresholds.
- Respec economy, campaign persistence or chapter-transition UI.
- Three complete occupation kits.

These remain subject to design approval and later implementation tasks.

## 7. Acceptance and verification

- Three valid occupation resources, each with three unique approved mastery branches.
- Chapter 2 unlock gate and one-time permanent selection enforced.
- Four-slot ability loadout validation is atomic.
- Per-slot cooldown and externally configured energy costs work.
- Activation is blocked during dodge and after player death.
- Existing M1/M2 combat and dodge regressions remain green.
- Antigravity must run headless import, static checks, M1/M2/M3 suites, editor startup and M2 arena smoke test. ChatGPT does not claim Godot runtime verification until evidence is returned.


## M3-002 — Approved occupation kits and mastery ledger

Status: Source implementation committed; Godot verification pending Antigravity.

The three occupations each configure three active slots and one ultimate when the Chapter 2 selection signal fires. The shared innate talent Communion with Forgotten Souls remains separate from the Soul Binder kit.

### Soul Binder
Identity: medium-range spirit cooperation, coordinated pressure and defensive support.
- Active 1 — Spirit Call: 8 s cooldown, 20 energy, 18 single-target shadow damage, 8 m range.
- Active 2 — Wraith Strike: 10 s, 25 energy, 22 line damage, 7 m range, 1.25 m width.
- Active 3 — Guardian Manifest: 18 s, 30 energy, defensive effect hook, 3 s duration, 8 pulse damage metadata.
- Ultimate — Ancestral Ascendance: 60 s, 100 energy, 48 area damage, 5 m radius.
- Masteries: Soul Pact (Soul Link, Shared Resolve, Resonant Bond, Eternal Pact); Spirit Manifestation (Spirit Call, Wraith Strike, Guardian Manifest, Spirit Convergence); Soul Command (Focused Command, Soul Intercept, Resonance Burst, Ancestral Chorus).

### Shadow Assassin
Identity: close-range precision, repositioning and burst.
- Active 1 — Shadow Step: 7 s, 18 energy, collision-ray-limited reposition up to 5 m.
- Active 2 — Marked Prey: 12 s, 22 energy, 20 single-target damage, 8 m range.
- Active 3 — Twin Execution: 14 s, 28 energy, 32 single-target damage, 2.5 m range.
- Ultimate — Thousandfold Eclipse: 60 s, 100 energy, 55 area damage, 4.5 m radius.
- Masteries: Shadow Movement (Shadow Step, Veil Dash, Phantom Return, Unseen Passage); Lethal Precision (Marked Prey, Twin Execution, Weakness Exploit, Final Severance); Veil Techniques (Shadow Decoy, Veil Counter, Silent Field, Nightfall).

### Shadow Mage
Identity: ranged damage, defensive constructs and battlefield control.
- Active 1 — Shadow Bolt: 5 s, 15 energy, 16 single-target damage, 12 m range.
- Active 2 — Shadow Wall: 16 s, 25 energy, barrier effect hook, 4 s duration.
- Active 3 — Binding Chains: 14 s, 28 energy, control effect hook, 10 pulse damage metadata, 3 m radius.
- Ultimate — Abyssal Cataclysm: 60 s, 100 energy, 52 area damage, 5.5 m radius.
- Masteries: Shadow Sorcery (Shadow Bolt, Umbral Lance, Void Burst, Eclipse Nova); Shadow Constructs (Shadow Wall, Binding Chains, Phantom Spear, Living Construct); Abyssal Control (Grasping Field, Abyssal Pull, Null Zone, Abyssal Dominion).

### Mastery rules
- Three branches per occupation, four sequential nodes per branch.
- Costs remain 1 / 2 / 2 / 4 (9 per branch; 27 total).
- Progression must grant points through the runtime API; this task does not award points per level or alter the campaign XP budget.
- Duplicate purchases and skipping a node prerequisite are rejected.
- No respec or mid-campaign occupation switching.

### Prototype tuning and boundaries
- Ultimate energy capacity: 100; successful basic hit generation: 8 energy. All values are provisional.
- Single-target, line, area and Shadow Step greybox payloads are routed through the existing HealthComponent/DamagePacket contract.
- Guardian Manifest, Shadow Wall and Binding Chains currently expose effect hooks/metadata; full damage absorption, spirit AI, enemy restraint/slow/interrupt, decoys, counters and mastery stat modifiers are not implemented in this slice.
- No final animation, VFX/SFX, touch ability UI, save persistence, Chapter 2 UI integration or final balance is claimed.
