# M5-002 — Checkpoint Death Recovery and Scene Routing

**Status:** CLOSED — Windows Desktop verified.  
**Branch:** development/godot-4.7.2-foundation  
**Verified HEAD:** 6f6bce5e46686dce6c440204bdf67dac99d54a5d  
**Godot:** 4.7.2.stable.official.ed1daf0bf (Windows, Vulkan Forward Mobile).

## Approved behaviour

- One automatic campaign save slot; no manual save/load UI.
- Resume the active mission at the last activated checkpoint.
- Restore full health and clear transient dodge state.
- Preserve active mission/objective progress through death.
- Preserve progression XP/claim ledger, occupation selection and mastery ledger when a scene replaces the player.
- Do not overwrite invalid existing campaign saves automatically.

## Corrective implementation

- CampaignRuntime captures player-owned state from the outgoing player's tree_exiting signal while the campaign components remain valid.
- SaveManager.capture_player_state_for_transition() snapshots progression, occupation and mastery ledgers before scene teardown.
- Replacement-player binding restores the snapshot while autosave callbacks are suppressed.
- Pending transfer state clears only after successful restoration; failed restoration retains it.
- Persistent mission and checkpoint managers retain active mission/objective and checkpoint state.
- Scene-change callback uses the zero-argument signal signature.

## Final verification — PASS

- Headless import: exit 0.
- Seven GDScript static checks: 7/7, all exit 0.
- Automated regression suites: **12 suites, 421 passed / 0 failed**.
- Focused read-only runtime probe: **44 passed / 0 failed**.
- Editor startup: exit 0.
- Windowed M2 arena smoke: exit 0.
- No unintended parser/type/runtime warnings or errors. One expected push_error was emitted by the deliberate invalid-payload test.
- Test/probe save artifacts and the smoke-generated campaign save were cleaned.
- No source modifications or commits were made during Antigravity verification.

### Runtime acceptance covered

1. Outgoing tree_exiting fires while progression, occupation and mastery components are valid.
2. Snapshot includes XP, claimed-source ledger, occupation selection, mastery points and unlocked nodes.
3. Normal and death-triggered scene transitions restore the snapshot onto replacement players.
4. Successful restore clears pending state; failed synthetic restore retains it.
5. No intermediate autosaves occur during scene transition or recovery.
6. Same-scene and cross-scene lethal damage restore checkpoint placement, full health and dodge readiness.
7. Active mission/objective progress remains intact.

## Verification classification and limitations

- **Windows Desktop:** Static-checked, Editor-verified and Runtime-verified.
- **Android device:** Not verified for this milestone.
- **Android export / Release:** Not verified. No release/Gradle/AAB signing or store validation was performed.

Historical failures and corrective rounds are retained in the repository commit history. The final acceptance result above supersedes the earlier pending/failing status notes.
