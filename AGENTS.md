# Project working rules

- Communicate with the user in Korean. Keep English source strings, code comments and project documentation; runtime game text supports English/Korean.
- Read docs/PROJECT_HANDOFF.md, README.md, docs/EDITOR_GUIDE.md, docs/TERRA_RULES.md and docs/ARCHITECTURE.md before extending the project.
- Target 30 authored stages with variable waves per stage. The current content is stages 001-005 (23 waves total).
- Reuse scenes/battle/battle.tscn. Add stage and wave content as Resources under data/stages; do not copy battle scenes for each stage.
- The deployed party has at most six allies. An owned roster is separate and must not be represented by putting every owned unit into the battle scene.
- Keep shared definition Resources independent from future mutable owned-unit, equipment, level, XP and save state. Preserve permanent content keys.
- Preserve smooth pointer following, no movement trail, wave-continuous allied positions, researched chain rules, inspection and readable cut-ins.
- Keep real editable nodes, scene instances, exported properties and content Resources. Fix warning causes instead of suppressing them.
- Preserve .uid files when moving scripts and update references, tests and docs together. Keep generated output outside the source asset browser.
- Run applicable tests in tests/regression plus content_test.gd after structural/content changes. Update docs/PROJECT_HANDOFF.md with actual results and limitations.
- Do not implement speculative progression/equipment rules or report planned systems as completed content.

- Read docs/STAGE_DESIGN.md before adding or revising stages, enemies, bosses or environments. Maintain a coherent faction/boss/habitat theme.
- Every boss combat mechanic must be taught by an earlier ordinary encounter. Use introduce -> rehearse -> combine -> assess; scale familiar mechanics instead of introducing surprise rules at the boss. Track prerequisite encounters and do not report unintroduced mechanics as design-complete.
- At the same level, slime strength is Blue < Green < Red; preserve the HP/offense hierarchy through level growth.

## Evidence-based changes

- Read docs/CURRENT_STATUS.md for active decisions; dated older notes may describe superseded states.
- Follow docs/WORKFLOW.md, scaling the process to the task. Small reversible edits do not need a design ceremony or new test harness.
- For bugs, reproduce the reported behavior before editing when practical; record the trigger and expected result. If reproduction is unavailable, state that limitation rather than claiming a demonstrated fix.
- Trace affected callers, shared Resources, localization and saves before changing a contract. Prefer the smallest coherent fix; do not add speculative abstractions or weaken tests to match a wrong result.
- Use tests/run_checks.ps1 for applicable regression scripts. Exit code 0 alone is insufficient: script errors, engine errors and warnings in logs must be investigated. Only the exact known Windows root-certificate diagnostic is classified separately.
- Verify the surface the user reported: headless tests do not prove editor UI state, rendered layout, real audio output or Android behavior. Report those checks separately; do not claim an untested surface works.
- Measure performance against a named baseline under equivalent conditions; distinguish import/loading time, frame cost, memory and human playtesting. A passing simulation is not a human balance verdict.
- In handoff notes, put current state and remaining limitations first; preserve historical results as history. Do not repeat old active-state claims after they are superseded.
- Do not automatically add agents, multi-model reviews, network services or installations because an external workflow recommends them. Use only available, authorized tools and project-appropriate checks.
