# Working and verification workflow

These project-specific rules adapt useful ideas reviewed in pstack without installing its Cursor plugin or adopting its model routing, sticky modes, autonomous external actions or mandatory parallelism. Source reviewed 2026-10-21: https://github.com/cursor/plugins/tree/main/pstack . This document is our own concise procedure, not a verbatim copy of that plugin.

## Before changing behavior

Read current handoff and applicable project rules. Identify the observable request, the affected content/data contract and the nearest useful check. For a bug, reproduce it with the smallest practical case. Record what failed before changing production code. If reproduction requires a missing phone, editor interaction or external state, state the gap and continue checks that are available.

Trace shared definitions, callers, EN/KO text and permanent save keys when relevant. A UI edit does not automatically require a new abstraction, exhaustive test sweep or new progression rules. Resolve factual questions by inspecting/running; ask the user about product preferences that evidence cannot decide.

## Implement and check

Make the smallest coherent change. Keep editor-editable scenes, nodes and Resource definitions. Use existing focused regression tests; add a regression only when it usefully exercises the reported behavior. Do not mirror implementation details or lower assertions just to produce green output.

Run selected regressions with:

```powershell
pwsh -File tests/run_checks.ps1 -Tests content_test,character_art_test
```

For a different installation, pass `-GodotPath C:/Tools/Godot.exe`. This runner requires Windows and PowerShell 7. It creates a separate APPDATA/LOCALAPPDATA per test under `.godot/validation/checks-*`, preserves the invoking process environment, captures stdout/stderr, applies a per-test timeout, and records exit codes, diagnostics and elapsed seconds in `results.json`. Diagnostics are checked independently of the exit code. Warnings and errors fail the check; the exact existing Windows root-certificate diagnostic is recorded as an environment limitation. Inspect the log and fix causes rather than broadening exceptions. This runner covers GDScript regression execution, not APK export or graphical/audio/device acceptance.

## Match the evidence to the claim

| Change | Useful evidence | Does not establish |
| --- | --- | --- |
| Combat rules/content | Focused regression, content validation, reproducible cases | Human difficulty/fun |
| UI/illustrations | Actual rendered screen at relevant sizes and EN/KO, layout regression | Android touch ergonomics without device testing |
| Audio | Event/routing tests and actual output/mute capture | Preferred musical style without user listening |
| Editor/tool paths | Installed binaries plus the running editor's effective settings | Live editor state from an external config-file edit alone |
| Android export | Matching templates, actual APK export/signature/alignment | Phone rendering/performance or store readiness |
| Optimization | Equivalent before/after workload, metric, build/device and repeatable procedure | A universal speedup from one unrelated timing |

The Android setup incident illustrates the editor distinction: CLI export succeeded, but an already-running editor retained old SDK paths and later overwrote the file. The user subsequently entered the paths in the editor and supplied a successful GUI export screenshot. Do not repeat external-file-only verification as proof of live editor state.

## Finish and hand off

Report the behavior changed, the checks actually run, remaining limitations and any required user step. Mark implemented, proposed, archived and device-unverified work distinctly. Update PROJECT_HANDOFF.md and CONTINUE_HERE.md with the current state first. Preserve exact art prompts and source/license records, but do not relabel their historical content as current. Keep details in the relevant guide instead of accumulating contradictory current-state paragraphs.

Do not install the entire external workflow, force new tests for every cosmetic edit, automatically delegate work, or run every test after a narrow change. Escalate verification only when failures, changes or unresolved risk justify it.
