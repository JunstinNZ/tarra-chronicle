# Allied role stats and growth — 2026-10-21

Implemented for the six active ally definitions. These are editable content values, not universal hardcoded role constants. Permanent keys, XP, level thresholds, save version, equipment rules and enemy definitions are unchanged. Existing saves recompute the new stats at their already-earned levels; no reset or migration is required.

## Level 1

| Unit / key | Role | HP | ATK | DEF | MATK | MDEF |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| Kain / kain | Balanced physical front line | 145 | 28 | 32 | 6 | 20 |
| Lena / lena | High-HP physical attacker, weak to magic | 160 | 32 | 30 | 4 | 16 |
| Erin / erin | Physical ranged attacker, lighter defenses | 120 | 26 | 20 | 8 | 20 |
| Garr / guard | Water mage, magical defense | 115 | 6 | 16 | 28 | 30 |
| Lucian / lucian | Fire mage, higher offense and fragility | 110 | 5 | 14 | 30 | 28 |
| Walter / sera | Recovery and magical endurance | 130 | 8 | 20 | 24 | 32 |

Total level-one party HP remains 780, redistributed toward the physical front line. Primary offense stays near the old party budget while weak secondary attacks and distinct defenses express roles. This changes individual survival and optimal formation; it is not cosmetic.

## Growth per level, relative to level-one base

| Unit | HP | ATK | DEF | MATK | MDEF |
| --- | ---: | ---: | ---: | ---: | ---: |
| Kain | 13% | 10% | 8% | 3% | 5% |
| Lena | 15% | 11% | 7% | 2% | 4% |
| Erin | 10% | 10% | 5% | 4% | 5% |
| Garr | 10% | 3% | 4% | 11% | 8% |
| Lucian | 9% | 2% | 3% | 12% | 7% |
| Walter | 12% | 3% | 5% | 10% | 9% |

Formula remains linear and recomputed: `round(base * (1 + growth * (level - 1)))`. It is not compound growth. Small secondary stats can stay unchanged for several levels because the final stat is an integer. Kain ATK 28 -> 31 at level2 -> 53 at level10; MATK 6 -> 6 -> 8. Garr level10: HP219, ATK8, DEF22, MATK56, MDEF52. Full production-generated level1/2/5/10/20/30 tables: simulation/role_growth_20261021.json.

## Inspector

Open `data/units/allies/*.tres`. Base stats are explicit on every ally. Under Growth, Individual Stat Growth=true selects Physical Attack Growth, Magical Attack Growth, Physical Defense Growth and Magical Defense Growth. HP Growth is shared with the existing field. Legacy Offense Growth/Defense Growth are used only when Individual Stat Growth=false. Existing enemies retain that false default and their authored shared rates. New allied content should explicitly author its desired independent profile rather than assuming the role enum assigns numbers automatically.

## Evidence and limits

Matched legal-move heuristic, one seed1000, fixed recommended party levels1/3/6/7/9, same enemies/AI/XP disabled/turn limit100:

| Stage | Before | After | After survivors |
| --- | --- | --- | ---: |
| 1 | Clear, 28 actions | Clear, 34 actions | 4 |
| 2 | Clear, 28 actions | Clear, 27 actions | 6 |
| 3 | Clear, 27 actions | Clear, 21 actions | 6 |
| 4 | Defeat, 39 actions | Clear, 30 actions | 5 |
| 5 | Clear, 41 actions | Clear, 44 actions | 5 |

Sources: simulation/role_stats_before_20261021.json and role_stats_after_20261021.json. Changed stats alter the heuristic's move choices, so differences include different formations, not just arithmetic on the same hits. Stage1 fixed-level losses show that protecting fragile casters matters; this is not proof of ideal beginner difficulty.

Additional actual saved-XP/level-up continuation run (seed1000, isolated validation save): all five stages clear without retry, actions29/27/21/30/29, ending levels3/6/7/9/11, survivors6/6/6/5/6. Version1 save contains all five clear keys. Source: simulation/role_stats_progression_20261021.json. These are one-seed diagnostics, not measured player win rates or final release balance.

Nine selected regression scripts pass: progression_test, balance_test, campaign_balance_test, role_links_test, enemy_roster_test, content_test, role_growth_test, unit_reload_test, status_marks_test. New growth tests verify primary-stat identity through level30, monotonic stats, non-compounding recomputation, and unchanged enemy growth/slime hierarchy. Save/retry/KO safety checks remain active. Actual Korean inspection renders checked: previews/role-stats-kain-lv1.png and role-stats-guard-lv10.png. No Android export/device or broad human playtest.
