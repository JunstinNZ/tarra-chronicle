# Difficulty increase — 2026-10-21

2026-12-14 balance pass "C" (BALANCE_PASS_20261214.md) supersedes the multipliers in the table below: stage 1 ordinary 1.10 (unchanged), stage 2 ordinary 1.25, stage 3-5 ordinary 1.30, crowds 1.05/0.90/0.80 HP; boss-wave offense stage 1 1.15, stage 2 1.25, stages 3-5 1.30 (boss HP multipliers unchanged). Stages 6-20 are set in tests/tools/build_stages_006_020.py.

The user completed the current content and found it too easy. This pass raises pressure through existing enemies and mechanics, without adding surprise boss rules, changing faction themes or changing player growth/save data. Stage 0 remains unchanged. Twenty-three numbered wave Resources remain editable in the Inspector.

| Encounter | HP multiplier | ATK and MATK multiplier |
| --- | --- | --- |
| Stage 1 ordinary | 1.10 | 1.10 |
| Stage 2 ordinary | 1.15 | 1.15 |
| Stage 3-5 ordinary | 1.20 | 1.20 |
| Every numbered boss | 1.20 | Same as its stage |
| Stage 3 wave 3 crowd | 0.95 (formerly 0.80) | 1.20 |
| Stage 4 wave 3 crowd | 0.80 (formerly 0.65) | 1.20 |
| Stage 5 wave 4 crowd | 0.70 (formerly 0.55) | 1.20 |

Added crowd guards act every three phases instead of four. Original teacher schedules, warnings, control probabilities, summon caps, composition and XP rewards remain unchanged. Definition base stats, slime color hierarchy and saved allied levels are preserved. Enemy level floors still follow the median living party level. Wave-to-wave healing is unchanged.

WaveDefinition.offense_multiplier is applied to both grown ATK and MATK with integer rounding at wave spawn, before the legacy additive physical bonus. It therefore also strengthens MATK-based enemy healing. The multiplier is local to authored wave arrivals: dynamically summoned enemies retain their existing summon-system stats/caps and do not receive an implicit wave multiplier. HP scaling uses the existing wave export. No shared UnitDefinition mutation, new save fields or adaptive mid-hit changes occur.

Exact before/after authored values: simulation/difficulty_tuning_20261021.json. Controlled stationary boss reference budgets are 5/8/10/11/10 optimized pincers at recommended level +1; the regression now explicitly bounds the harder budget at five through twelve, replacing the former three-through-ten target. These are damage-budget fixtures, not actual boss battle durations.

Validation: difficulty_tuning_test, balance_test, campaign_balance_test, progression_test, wave_formations_test and content_test pass at .godot/validation/checks-20261021-155112-258/results.json. stage_teaching_test, encounter_actions_test, enemy_roster_test and content_test also pass at checks-20261021-154918-821. That first run exposed the deliberately increased boss budget and a stale TC-font UID cache; editor import refreshed the cache and the bounded budget assertion was updated explicitly. No warning was suppressed.

Simulation methodology: tests/tools/campaign_simulation.gd uses legal one-unit drag/swap moves and production resolution/AI/statuses, bypassing animation. Saved-growth comparisons use seeds1000-1002 from level1, retain earned XP, and allow one retry per stage. Fixed-level linked/no-link comparisons use seed1000 and recommended levels1/3/6/7/9; the no-link run removes healing/buffs as well as offensive links. Frozen-level runs intentionally disable normal growth and are stress diagnostics, not the New Game experience. Reports are deterministic heuristic results, never human win rates. All user directories are isolated; real saves untouched. No APK rebuilt or physical-device verification. Human pacing/difficulty review remains necessary.

## Matched results

All three saved-growth seeds completed stages1-5 before and after. Retry-bearing stage attempts increased from one (seed1002 stage5) to two (seed1000 stage2 and seed1001 stage5). Post-change action counts: seed1000 46/65/24/26/46; seed1001 36/26/30/35/90; seed1002 36/25/34/29/41. Retry actions are cumulative. Before totals were 53/26/21/36/42, 36/26/30/34/40 and 40/30/22/19/143. Higher stats do not monotonically increase action count or deaths: different kill timing changes AI, placement and subsequent XP/attrition. Do not describe these samples as a uniform percentage difficulty increase.

Fixed recommended-level linked seed1000: stages1/4 defeat after62/40 actions; stages2/3/5 clear in25/28/39. Same no-link setup: all five defeat in66/52/38/46/70. This supports the value of the full link kit, not a guarantee that every possible player requires links. Fixed stage1/4 failures are a deliberate-growth stress limitation and remain human-playtest priorities. Actual saved-growth runs clear those stages at earned levels.

Reports: simulation/difficulty_before_20261021.json, difficulty_after_20261021.json, difficulty_linked_20261021.json and difficulty_no_links_20261021.json. Headless runs logged the known Windows certificate diagnostic; an early after run also had the stale font UID cache warning, resolved by editor import before clean final regressions. No gameplay error was observed.
