# Enemy roster — 2026-10-19

Latest active roster: 22 ordinary types, five thematic kings, and six allies. Stage availability, all nine new teachers, action schedules and the complete five-stage teaching map are authoritative in FIVE_STAGE_COMBAT.md and new_enemy_roster.json. Ordinary HP growth is now 8%; earlier appearances/bosses/statements below are historical. Summons grant no permanent XP.

Current slime tiers: at equal levels Blue < Green < Red; level-1 HP 160/180/200 and ATK 10/12/14. Stages 1/2 now use the kings described in BOSSES_001_002.md. Read STAGE_DESIGN.md for mandatory theme/teaching requirements and implemented teaching mapping.

Thirteen active ordinary enemies include the eleven-family roster and two teaching slime variants. Stages 1/2 now use Slime King and Skeleton King; later bosses retain their existing patterns. Wave keys/count (23), enemy levels, reward XP and player progression remain; stage-1/2 lineups/positions are reauthored as documented in STAGE_DESIGN.md. No extra battle scene is created.

## Active roster

Cross 1/2 means one/two cells in EACH cardinal direction, centered on the acting enemy, no diagonals. Units do not block the attack area. Multi-cell targets are hit once per action. Physical damage uses ATK vs DEF; fire magic uses MATK vs MDEF. Classless slimes have no weapon/element affinity or class mark. All three enemy link slots are None; enemies act independently on their countdown.

| Enemy | Class / affinity | Basic action | Extra effect | Stages |
| --- | --- | --- | --- | --- |
| Blue Slime | None | Physical cross 1 | None | 1, 2, 3 |
| Green Slime | None | Physical cross 1 | None | 1, 2, 3 |
| Red Slime | None | Physical cross 1 | None | 2, 3 |
| Skeleton Swordsman | Sword | Physical vertical 2 each | Guaranteed Stun, 1 control turn | 2, 3 |
| Skeleton Axeman | Axe | Physical horizontal 2 each | Guaranteed Stun, 1 control turn | 2, 3 |
| Skeleton Archer | Bow | Physical cross 2 | None | 2, 3 |
| Skeleton Fire Mage | Mage / Fire | Marked 3x3 magic every 3 phases | Guaranteed Burn, 1 turn, 4% max HP | 2, 3, 4, 5 |
| Goblin Swordsman | Sword | Physical cross 1 | 20% Stun, 1 control turn | 3, 4, 5 |
| Goblin Axeman | Axe | Physical cross 1 | 20% Stun, 1 control turn | 3, 4, 5 |
| Goblin Archer | Bow | Physical cross 1 | 20% Stun, 1 control turn | 3, 4, 5 |
| Goblin Holy Shaman | Mage / Holy | Healing cross 1 | Heal nearby enemies, no self-heal | 4, 5 |

| Charging Blue Slime | None | One-cell charge every 2 phases | Physical push, nearest-empty fallback, 20% Stun | 1 |
| Budding Green Slime | None | Physical cross 1 every 3 phases | One random Blue summon, cap 8 | 1 |

## Editable resources

- Unit files: `data/units/enemies/new_roster/<unit_key>.tres`.
- Authoring library: `data/catalogs/game_content.tres`, Units & Skills dock.
- Enemy Tactics exports: Basic Action (Role Damage / Physical / Magic / Heal), Basic Reach, Allowed Stages, Encounter Enabled, Burn Chance / Duration / Ratio, Stun Chance / Duration, normal movement/countdown/stat properties.
- Basic Action/Reach overrides affect enemies only. Allied one-cell basics and the newly authored allied role links remain unchanged.
- The seven earlier ordinary definitions remain in the catalog for permanent-key/editor/test compatibility with Encounter Enabled=false. They are referenced by neither waves nor boss summons. Validators reject retired or stage-incompatible enemies in encounters/summons.
- Inspector Role=None (-1) supports unclassed creatures; the five playable classes and their numeric identities are retained.

## Status timing

Approved chance/amount: every surviving target hit independently rolls 20%; Burn lasts one player action and deals rounded max HP x0.04 (at least 1). Enemy-phase application does not tick immediately. After the next committed player action, damage applies once and expires. Reapplication refreshes the duration and keeps the strongest active burn, without stacking pools. An expired burn does not preserve its old potency for a new application.

Stun prevents directly dragging the affected ally during the next control turn. Inspection, swaps, pincer participation and Linker skills remain available. It expires after that committed player resolution. If all living allies are stunned after an enemy phase, a short paced automatic pass resolves their next turn so the game cannot soft-lock. It uses the existing pause/speed timing. Burn/Stun appear on the existing editable Visuals/Status Label, and inspection explains the source effect and current target status.

Status state belongs to live battle dictionaries and existing deep undo snapshots; definitions and saved growth are never mutated. Existing boss poison/push and allied regeneration are separate. New ordinary on-hit statuses work in both advanced and legacy enemy-turn paths.

## Boss summons

- Stage 1 Slime King: Blue Slime x2 and Green Slime x1 every two phases.
- Stage 2 Skeleton King: none.
- Stage 3 Neris: Goblin Swordsman.
- Stage 4 Orun: Skeleton Fire Mage.
- Stage 5 Nyx: Goblin Axeman.

## Art

Eleven independent original full-body transparent PNGs were generated with the built-in image_gen tool, then copied into `assets/art/enemies_20261019/`. No existing game artwork was downloaded or substituted. All new units use Full Body plus an editable AtlasTexture Portrait referencing the same PNG. Alpha, source dimensions, crop rectangles, SHA-256, exact generation prompts and original generated-file paths are recorded in `docs/art/enemy_roster_20261019_manifest.json`. Mipmap generation is enabled for smooth board-scale rendering. Authored originals are retained without resizing or recoloring.

Contact sheet: `docs/previews/new-enemy-roster-20261019.png`. Actual Korean game previews: `new-enemies-stage-1-ko.png` through stage 4, `new-enemies-status-ko.png`, `new-enemies-inspection-ko.png`, under docs/previews. The generated previews are outside the source asset browser.

Initial base stats are starting values, not a completed human balance pass. Test actual stage difficulty, ranged skeleton pressure, healing and control effects on device. No APK is built automatically.

## Verification

Validation on 2026-10-19: 21 applicable regression suites passed with zero failures: enemy_roster_test (460 checks), content_test, basic_attack_test (376), party_roles_test, character_art_test, advanced_ai_test, role_links_test (375), content_library_test (163), combat_sequence_test, range_preview_test, localization_test, drag_test (27), inspection_test (23), terrain_preview_test, expansion_test, battle_test, mobile_touch_test, progression_test, campaign_resume_test, attacker_link_count_test (28), and unit_reload_test. All selected final logs were scanned for script/resource errors, not only exit codes. Seventeen runtime scripts reload with warnings treated as errors. Logs prefer .godot/new_enemies_final_<test>.log, otherwise .godot/new_enemies_<test>.log; import/warning/preview logs share that prefix.

Graphical previews were generated and visually inspected for actual stage-1/4 boards, status labels and the fire skeleton inspection sheet; the full eleven-character contact sheet was also inspected. All new images have real alpha, in-bounds editable portrait crops and mipmaps. The first editor scan preceded initial PNG import; subsequent complete imports have no resource/script errors. A null-definition AI fixture target was made safe through the existing role helper, and generic battle tests now clear random terrain before fixed link/pincer geometry. Environment startup still reports the Windows root certificate store error. No APK built; physical-device/human difficulty testing remains pending.


Latest teacher/background assets, exact built-in image_gen prompts and crops: docs/art/stage_teaching_20261019_manifest.json. Latest validation is recorded in PROJECT_HANDOFF.md; the verification section above is historical. Stages 3-5 redesign is design-only in STAGES_003_005_DESIGN.md.
