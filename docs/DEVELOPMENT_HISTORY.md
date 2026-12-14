# Development History and Design Decisions

2026-10-16: five-stage growth/tactical/art expansion completed. See FIVE_STAGE_GUIDE.md and the latest PROJECT_HANDOFF for 29-suite verification and limits.

This curated history records the current branch and user intent. It is not a verbatim chat export. Actual source and CURRENT_STATE.md take precedence over older plans.

## Original concept

The user sketched allies enclosing enemies on a grid. Repositioning creates joint attacks and additional allies contribute their skills. The early concept included RPG levels, three equipment slots and stage clears. Discussions explored 12x12/12x16 fields, a timed drag, initiative, more durable enemies, bosses, terrain and phone controls. Earlier prototype claims in the pasted conversation are not automatically part of Tarra Chronicle.

## Current branch and structure

Work continued in tarra-like, separately from the old Newpj prototype. A reusable battle, unit, board, HUD, cut-in and inspection scene structure replaced monolithic presentation. Definitions became editable Resources. The campaign foundation targets 30 stages with variable waves, but preserves only authored stage 001/five waves. Unit identities are permanent keys, distinct from battle IDs and future owned roster records.

## Interaction and battle rules

Smooth dragging preserves the grab offset and follows the pointer. Swept paths and blocked diagonals prevent skipping occupied cells. No movement trails. Friendly swaps only; six-second countdown begins on the first cell move. Pincers, corner attacks and boss footprints are supported. Links follow straight unobstructed lines, skills roll once per pincer, and damage precedes healing. Wave transitions preserve ally positions and relocate only arriving enemy spawns.

## Inspection and presentation

Hold-to-inspect and right-click show real stats/skills without committing a move or replacing undo history. Cut-ins were extended for readability. The phone board became larger; bottom party/action controls were removed. Rounded card/portrait corners, smaller inset HP bars, role marks and enemy countdown badges were added. Stale Resource/tool reloads were guarded rather than errors suppressed.

## Confirmed party revision

The user removed unsupported knight-style jobs from the deployed lineup and requested Sword, Axe, Bow, Fire, Water and Healer. Existing identities were retained, original portraits regenerated consistently, and axe/fire/water skills were wired into real combat. The requested affinity diagram was added below the timer; damage advantages are pending design confirmation.

## Enemy direction and diagnostics

The user specified independent enemy action countdowns, ordinary attacks without enemy links, future status skills and custom multi-skill bosses, plus text combat records for debugging damage. The current implementation uses a countdown per enemy within each enemy phase. It does not use a global agility queue. Ordinary waves now use 2-4 intervals. Unsupported enemy pincer bonus damage and related scoring/descriptions were removed.

## Latest pause and feedback work

Upper-right Pause/Esc menu added with combat log, copy, audio sliders, restart and resume. Pending attack/movement timers pause correctly. Audio settings and text logs persist under user://. Original Ruins Oath was copied into the project and loops. Floating numbers were enlarged with outlines/pop/offsets and checked in rendered gameplay. Last fix guards missing AffinityLegend/HUD nodes during editor reload and reapplies layout when they return.

## Preserve when continuing

Latest authoring request added Units & Skills, a real Godot editor dock over a shared content catalog. All eight non-boss definitions have three editable slots; all nine units including the boss are editable. The user explicitly deferred enemy skill activation. Conditions now include trigger/chance and participant/caster-HP gates that run in actual pincer resolution. Defaults were expanded to three skills, with 18 skills initially registered. Create/duplicate/save/unlist and slot Undo were verified; 14 regression suites passed, including 77 final library checks. No owned-roster/progression or new boss AI was introduced. Read CONTENT_LIBRARY.md and CURRENT_STATE.md instead of older one-skill descriptions.

Latest 2026-10-15 presentation/content direction: the user restricted all jobs to Sword/Axe/Bow/Fire/Water/Lightning/Holy. Old role enum entries were removed while preserving retained numeric values. Sera became Holy, Sentinel became actual Axe (including weapon affinity), and the dragon became Fire. Existing names/keys/UIDs remain. Axe/Bow vector marks were made heavier; the five approved marks stayed unchanged. The tiny affinity row became a full-width icon/name explanation with complete cycles and visible multipliers/Holy neutrality. All 13 regression suites passed and the rendered battle HUD was visually checked. This supersedes older role/class maps in the history.

2026-10-15 combat revisions: ratio damage replaced the historical exponent formula. After an initial three-pincer/HP120 pass, the user changed the target to four neutral basic-only pincers, so ordinary HP is now 160; boss HP remains 240. The user confirmed both cyclic affinity tables and x1.5/x0.5, with Holy/healing neutral. Weapon/Element fields are independent of Role, per-hit affinity is recorded, enemies also apply affinity to fixed base damage, and inspection/legend reflect the rules. Red enemy HP bars include a null-export editor-reload guard. Current source and CURRENT_STATE supersede older HP/formula/unfinished-affinity notes. All 13 regression scripts passed; affinity and balance suites cover actual resolution as well as numeric tables. Incoming enemy defense mitigation and progression remain unfinished.

Conversation in Korean; game/docs/comments in English. Editable scenes/Inspector Resources, clear GDScript, actual gameplay verification, no speculative progression implementation. Preserve UIDs and stable keys. Update handoff documents after changes. Boss designs and numerical affinity/link scaling require further user direction. Do not confuse authored stage count with the 30-stage target.
