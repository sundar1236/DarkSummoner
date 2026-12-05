# Antigravity Responsibilities
Own local Godot editor work, implementation, imports and runtime/device tests. Read AGENTS.md and mandatory docs first. Work only on ACTIVE_TASK.md. Report exact versions, commands, test outcomes and blockers. Update status/handoff, commit and push before user switches back to ChatGPT. Never commit secrets, signing keys or credentials.

## Current assigned task — M6-002A

Pull exact branch HEAD `1784692ea17faf198320f824c88b72ebfa795c46` from `development/godot-4.7.2-foundation` and verify it. Read `docs/PROJECT_RULES.md`, `docs/ACTIVE_TASK.md`, `docs/M6_ASHENBROOK_VERTICAL_SLICE_SPEC.md` and `docs/TESTING_AND_VERIFICATION.md` first. Run the M6-002A commands and M1–M5 regression suites. Open `res://scenes/campaign/ashenbrook_slice.tscn` in Godot 4.7.2, verify player/camera/touch composition and checkpoint placement, then run a windowed smoke. Also open/run `res://scenes/arenas/m2_combat_arena.tscn` to confirm the existing arena still works. Report parser/import errors, warnings, exact suite totals, exit codes, save cleanup and working-tree state. Do not implement later M6 tasks or claim Android/release verification.
