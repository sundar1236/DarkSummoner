# Testing and Verification
For each task record test ID, commit SHA, Godot version, OS/device/API, exact steps/command, expected and actual results, pass/fail/blocker, evidence and limitations.

Project foundation: project opens/imports, test scene runs, renderer/orientation confirmed.
Gameplay: logic tests where practical, scene integration, Godot runtime and regression tests.
Android: documented SDK/JDK/NDK/build-tools, API 33 install/runtime, touch, suspend/resume, save persistence, frame-time and thermal behaviour; target API 36 export/store validation.
Save: new/load/overwrite/backup/recovery, interrupted write, malformed data, migrations, no duplicate permanent rewards.
Performance targets are provisional until measured on real devices. Record frame-time percentiles, memory, load time, thermal behaviour and crashes.