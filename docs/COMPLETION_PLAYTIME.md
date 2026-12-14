# Completion playtime experiment — 2026-10-22

Historical scope: these runs preceded the later2026-10-22 Mage Link3 additions, wider Kain/Lena Link3, all-party Cleric recovery and ultimate animations. Current completion requires36 fragments. These30-fragment results do not establish current playtime; see ALLY_LINK_SKILLS.md.

Current economy, all five stages and all six allies' purchasable skills were completed in two isolated fresh-save simulations. This is a reproducible bot workload, NOT measured human playtime, a confidence interval, or an optimal farming route. No gameplay prices, rewards, stats, stages or real player saves were changed.

## Results

| Scenario | Seed | Stage entries (wins / defeats) | Turns | First all-stage clear | End levels | Training gold | Fragment gold |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Level priority | 1000 | 51 (22 / 29) | 2,148 | Entry 41 / turn 1,574 | 9,9,9,8,8,8 | 20,075 | 9,630 |
| Fragment priority | 1001 | 49 (19 / 30) | 2,062 | Entry 49 / turn 2,062 | 9,8,8,8,8,8 | 17,875 | 6,480 |

Each final save has five distinct stage clears and exactly 30 fragments: six Link2 skills plus four Link3 skills, three pieces each. Mage Link3 None slots are excluded. Link1 is initially available. This goal does not include maximum character level. Final levels follow unit_catalog order (Kain, Lena, Walter, Lucian, Erin, Garr).

Level priority earned30,542G, spent29,705G, retained837G across127 purchases. Fragment priority earned25,844G, spent24,355G, retained1,489G across119 purchases. Offline JSON checks verified earned minus spent equals the final wallet, five clears,30 fragments and completion=true. Authored kill/wave/first-clear rewards, failed-attempt retained gold, current escalating prices and summon reward exclusion all use production code.

## Human-time conversion (assumptions)

| Playback speed | Estimated elapsed playtime across these two workloads |
| --- | --- |
| 1x | About8–17 hours |
| 2x | About6.5–15 hours |
| 3x | About6–14 hours |

For each turn: assume6–15 seconds planning plus2–4 seconds dragging. The instant battle adapter accumulates actual calls to production wait_for_battle:9,553.32 /9,634.37 seconds at1x. Add an illustrative0–3 seconds per turn at1x for omitted portrait/number presentation; this allowance is NOT a measured upper bound. Only presentation time scales with playback speed. Also allow10–20 seconds per purchase,5–15 seconds per stage entry, and10–20 minutes total for tutorial/story. Device loading and reading/decision time are assumed, not measured on Android. Long pauses, tutorials needing retries, interruptions, and deep inspection can exceed these estimates.

Do not describe3x as reducing total playtime to one third: player thinking/dragging does not scale. These ranges are arithmetic scenario estimates, not player-population predictions. A competent human may substantially outperform this greedy bot through healing, multi-step planning, smarter skill ordering and better farming-stage selection.

## Method and limits

tests/tools/completion_simulation.gd inherits the existing legal drag/swap heuristic and uses the shared battle scene through instant_battle.tscn. Production combat, AI, adaptive enemy levels, saved XP, prices and transactions remain active. Visual/audio effects are bypassed; the test adapter now records configured battle waits without sleeping. The bot evaluates damage and warnings but does not optimize healing or search beyond a single drag. Paths are at most ten cells.

The level-priority buyer targets the next stage's recommended level, increasing that target by one per two failures (cap15); it buys lowest-level allies'100XP training before fragments. Fragment priority completes Link2 then Link3 slots before training. After a failed progression attempt, one previous-stage farming entry precedes another progression attempt; after all stages clear, stage5 is replayed for remaining fragments. After all skills are owned, the fragment-priority buyer continues lowest-level training until campaign completion. Partial attempts retain actual rewards. Each entry has a150-turn safety cap and the run has a100-entry cap; neither run reached a cap.

The scenarios use different seeds and purchase policies, so their difference is not a controlled causal estimate of the best spending policy. Roughly30 defeats in both runs flag repeated farming/late-stage attrition for human balance review; they do not prove a softlock, player win rate, or satisfactory difficulty. No content tuning was performed in response to this test.

## Reproduction / evidence

Use a disposable APPDATA and LOCALAPPDATA under .godot/validation before invoking Godot; never the normal player profile. Example arguments:

```
Godot --headless --path . --script tests/tools/completion_simulation.gd -- --policy=balanced --seed-base=1000 --output=res://docs/simulation/completion_balanced_20261022.json
Godot --headless --path . --script tests/tools/completion_simulation.gd -- --policy=skills-first --seed-base=1001 --output=res://docs/simulation/completion_skills_20261022.json
```

Raw reports: simulation/completion_balanced_20261022.json, completion_skills_20261022.json; arithmetic summary: completion_summary_20261022.json. Process logs: .godot/validation/completion-balanced.log and completion-skills.log. Both exited0; only the exact known Windows root-certificate diagnostic occurred. Final editor import likewise had only that diagnostic. Applicable camp_economy_test and content_test passed with no diagnostics in .godot/validation/checks-20261022-095114-770/results.json. No Android build/device or human playtest performed.
