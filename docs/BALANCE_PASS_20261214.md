# Balance pass "C" — 2026-12-14

User request: check balance and adjust ally and enemy stats. Three options (A smoothing, B harder ordinary waves, C B plus harder boss waves) were measured and the user picked **C**. All enemy numbers for stages 6-20 live in tests/tools/build_stages_006_020.py (rerun from the project root); stages 1-5 are the authored wave .tres files.

Measured on Linux x86_64, Godot 4.7.2 headless, isolated HOME per process, not on the Mac. Fixed-level numbers use a temporary probe built like tests/tools/campaign_simulation.gd (greedy one-drag bot, recommended level, 120-turn cap, seeds 1000-1019). They are bot results, not human win rates.

## What changed

Allies (data/units/allies):
| Unit | Change | Why |
| --- | --- | --- |
| Erin | base ATK 26 -> 28, ATK growth 10% -> 12% | lowest damage share (14.9% of party damage) |
| Kain | ATK growth 10% -> 11% | small front-line bump |
| Lucian | MATK growth 12% -> 11%, HP growth 9% -> 10% | highest damage share (26.1%) and most deaths |

Ordinary waves (HP and ATK/MATK multipliers):
| Stages | Before | After |
| --- | --- | --- |
| 1 | 1.10 | unchanged |
| 2 | 1.15 | 1.25 |
| 3-5 | 1.20 (crowd waves 0.95/0.80/0.70 HP) | 1.30 (crowd HP 1.05/0.90/0.80) |
| 6-19 | generator value | +0.15 HP and +0.15 offense (ORDINARY_HP_BONUS / ORDINARY_OFFENSE_BONUS) |
| 20 | 1.3 | unchanged (wave 4 is already a 12-enemy stall point) |

Boss waves (offense multiplier; HP multipliers unchanged except Bellwarden):
| Boss | Before | After |
| --- | --- | --- |
| Stage 1 Slime King | 1.10 | 1.15 |
| Stages 2-5 kings | stage value | +0.1 (1.25 / 1.30) |
| Stages 6-19 default (BOSS_WAVE_OFFENSE) | 1.2 | 1.3 |
| Stage 10 Thorn Matron | 1.2 | 1.2 (override; was a spike) |
| Stage 18 Eclipse Regent | 1.2 | 1.15 (override; was a spike) |
| Stage 19 Hollow Bellwarden | 1.2, BOSS_HP_SCALE 0.774 | 1.8, BOSS_HP_SCALE 0.80 (was 20/20, a rest stop) |
| Stage 20 Bell Caller | 1.6 | 1.6 (12-09 decision kept) |

Bellwarden HP scale 0.95 was tried first; it raised the stage 19 controlled budget to 14 optimized pincers and broke campaign_balance_test's five-to-twelve bound. 0.80 keeps it at 12, so the test is unchanged.

## Results

Fixed-level wins /20 at the recommended level (before -> after): 1 20->20, 2 19->20, 3 19->20, 4 18->19, 5 20->18, 6 20->20, 7 19->19, 8 19->18, 9 19->14, 10 14->13, 11 20->20, 12 18->14, 13 17->16, 14 19->20, 15 17->14, 16 17->16, 17 17->16, 18 11->17, 19 20->18, 20 5->7. Total 348 -> 340 of 400. Damage taken in ordinary waves about x1.27, battle length about x1.03.

Party damage share before -> after: Kain 17.9 -> 18.3%, Lena 21.4 -> 20.7%, Erin 14.9 -> 19.0%, Garr 19.7 -> 18.7%, Lucian 26.1 -> 23.3%.

Completion simulation (completion_simulation.gd --policy=balanced --stop-at-clear), battles to clear all 20 / defeats: seed 1000 54/20 -> 51/19, seed 1001 54/18 -> 52/21. Most defeats moved from acts 3-4 to stages 4-9; seed 1000 now loses stage 9 (Rootbound King) eight times before its first clear.

## Limitations

- Act 1 is still easy for the bot even after +0.1; bosses decide most battles and ordinary enemies rarely threaten because Walter's healing absorbs them.
- Economy spiral seen in some seeds (before and after): repeated losses make the bot buy levels, the enemy level floor (party median -2) follows, and fragments stall. Option B seed 1000 never cleared stage 20 in 108 battles this way; the final C seeds did not hit it, but only two seeds were run.
- Stage 9 is now the steepest point of act 2 in both fixed-level and completion runs. Stage 20 remains the hardest stage overall (7/20).
- Not checked: macOS run, editor, device, human play.
