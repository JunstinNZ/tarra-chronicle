# Stage design principles

This is a required authoring reference for future stages, ordinary enemies, bosses and environments. It records the user's design direction from 2026-10-19.

## Theme and learning contract

1. Ordinary enemies, the boss, environment, naming and effects form one coherent stage theme. A slime stage culminates in a stronger slime boss; a skeleton stage culminates in a skeleton boss. Backgrounds must plausibly belong to that faction's habitat.
2. Use an introduce -> rehearse -> combine -> assess progression. Ordinary waves first demonstrate each combat rule in a readable, lower-pressure form. Later mixed waves let the player practice responding to combinations. The boss tests the same learned rules.
3. A boss must NEVER introduce a combat rule the player has not encountered before that boss. Every boss mechanic needs a named prerequisite enemy/encounter in an earlier ordinary wave. A warning or inspection description alone does not replace practical teaching.
4. Increase boss difficulty through familiar mechanics: greater range, more targets, higher frequency, stronger damage, simultaneous combinations and positioning pressure. Do not create an unexpected difficulty spike through unfamiliar rules.
5. Keep telegraphs, target selection, elemental effects, control loss, displacement and summon behavior consistent between the teaching enemy and boss. Specify what changes in the boss version.
6. Do not call a stage design-complete just because its code or technical tests pass. Check the mechanic-to-prerequisite mapping and then human difficulty/readability.
7. Slime color communicates strength: at the SAME level, Blue < Green < Red. Preserve a clear increase in HP/offense and consistent supporting stats after growth. This is independent of which color appears first in an individual wave.

## Required stage review

Document the faction/habitat, each ordinary-wave lesson, every boss mechanic's earlier teaching encounter, the boss escalation, the telegraph/counterplay and the difficulty curve. Reject unintroduced boss mechanics before calling the stage ready. Reuse the battle scene and author these encounters in existing Resources.

## Implemented stage-1/2 teaching sequence (approved 2026-10-19)

The user approved the supplementation and it is now authored. This replaces the earlier unapproved proposal. Human difficulty/readability testing remains required before claiming design completion.

| Stage / wave | Playable encounter / lesson |
| --- | --- |
| 1 / 1 | Dewdrop Marsh: plain blue/green slimes, positioning and color hierarchy |
| 1 / 2 | Ripples of Charge: distinct Charging Blue Slime plus plain slimes |
| 1 / 3 | The Budding Colony: distinct Budding Green Slime plus plain slimes |
| 1 / 4 | Colony in Motion: both teachers plus plain blue/green slimes |
| 1 / 5 | Slime King: familiar charge and summons at greater range/count |
| 2 / 1 | Crypt Threshold: blue/green/red review and the first vertical Sword skeleton |
| 2 / 2 | Crossed Blades: horizontal Axe skeleton with Sword/Bow support |
| 2 / 3 | Embers of the Crypt: marked Fire Mage with Sword/Bow support |
| 2 / 4 | The Royal Guard: Sword, Axe, Fire Mage and Bow rehearsal |
| 2 / 5 | Skeleton King: full-length two-wide physical lanes and familiar marked fire |

## Mechanic-to-prerequisite mapping

| Boss rule | Earlier practical teacher | Identical rule / escalation |
| --- | --- | --- |
| Slime King charge / push / blocked relocation / 20% Stun | Stage 1 wave 2 Charging Blue Slime | Same cached random cardinal intent, physical hit, one-turn Stun and nearest-empty fallback. Teacher moves 1 cell every 2 phases; king moves 2-4 every phase. |
| Random-position summons / delayed newborn action | Stage 1 wave 3 Budding Green Slime | Same random-empty grouped summon function and phase snapshot. Teacher summons one blue every 3 phases (cap 8); king summons blue 2 + green 1 every 2 phases. |
| Skeleton King vertical/horizontal Stun strikes | Stage 2 waves 1/2 Sword/Axe skeletons | Same ATK/DEF damage and guaranteed one-turn Stun. Teachers attack 2 cells each way, one-wide; king alternates full-length two-wide lanes every 2 phases. |
| Tracked 3x3 fire / guaranteed Burn | Stage 2 wave 3 Skeleton Fire Mage | Same target-ID cache, following square, MATK/MDEF hit, guaranteed one-turn Burn at 4% max HP. Teacher every 3 phases; king every phase. |

Teacher attacks resolve from the warned position; directional skeletons and Budding Slime reposition only after attacking. Plain opening slimes and Skeleton Archer retain their cross basics. The Fire Mage replaces its prior cross-2/20% Burn basic with the marked spell and starts in stage 2. Shared Sword/Axe/Mage definitions carry these behaviors into their existing later-stage appearances; stage-3/4/5 BOSSES remain unchanged. No enemy link activation is added; all three ordinary slots remain None.

## Theme, editing and limits

Stage 1 is Dewdrop Marsh (pond-side meadow/marsh); stage 2 is Crownless Crypt (ruined burial grounds). Both use new original backgrounds across screen and board. Charging/Budding slimes have original, visibly different blue/green illustrations and preserve their color's base stats/growth. Blue < Green < Red at equal levels remains mandatory. No rocks return.

Resources: data/stages/stage_001 and stage_002; data/units/enemies/new_roster. UnitDefinition exposes Enemy Technique, Basic Shape, reach, cooldown, statuses, charge and summon fields. Directional shapes change enemy basics only. New art/provenance: docs/art/stage_teaching_20261019_manifest.json. Native transparent unit images and portrait crops remain editable.

Twenty-one applicable suites pass, including real teacher actions in both AI modes, all king mechanics, content, bilingual UI and growth/resume fixtures. Human playtests must still confirm teachers live long enough to demonstrate their rules, warning density is readable, and party survival/XP create the intended difficulty curve. Passing technical tests does not establish those outcomes.

## Implemented stage-3/4/5 prerequisite map

The user's later-stage design is implemented in the same battle scene. Read FIVE_STAGE_COMBAT.md for actual rosters/periods and STAGES_003_005_DESIGN.md for the phase-by-phase contract.

| Stage | Boss mechanic | Earlier practical encounter |
| --- | --- | --- |
| 3 | Marked 3x3 Fireburst / Burn | Wave 1 Fire Mage, already familiar from stage 2 |
| 3 | Full-length fire lanes | Wave 2 Flame Warden, rehearsed in wave 3 |
| 3 | Skeleton summons | Wave 3 Bone Caller; summoned Sword/Bow skeletons appeared earlier |
| 4 | Heavy physical cross | Wave 1 Brute, rehearsed in wave 2 |
| 4 | Fear / random free step / recovery immunity | Wave 2 War Drummer, rehearsed in wave 3 |
| 4 | Goblin summons | Wave 3 Rally Caller; armed goblins appeared in waves 1/2 |
| 5 | Self-heal | Wave 1 Self-Mender, rehearsed in wave 4 |
| 5 | Marked neutral magic | Wave 1 Caster Guard |
| 5 | Interruptible Domination / recovery immunity | Wave 2 Hexbinder, rehearsed in wave 4 |
| 5 | Physical cross shove / blocked relocation | Wave 3 Formation Breaker, rehearsed in wave 4; relocation already familiar from stage 1 |
| 5 | Familiar goblin summons | Wave 3 Rally Caller |

Themes are charred skeleton burial hall, goblin war camp and goblin ritual forest sanctuary. All have original habitat backgrounds and visibly distinct teachers/kings. Every boss action kind has a same-stage earlier teacher, checked by encounter_actions_test. This mapping does not prove an individual player saw a technique before killing its teacher; verify actual learning and readability in human playtests. Technical and automated-bot results alone are insufficient to call the design complete.


## Final crowd formations and story arc (2026-10-19)

Ordinary teaching waves precede the kings' combined patterns. The later mixed waves now use 6 enemies (3/3), 8 (4/3) and 12 (5/4). Stage 5's three staggered rows leave two approach columns; avoid a fully packed blocking wall without testing how players can reach both pincer sides. Crowded guards have lower per-wave HP and slower added-guard countdowns; shared base definitions are preserved. Enemy spawn levels follow at least median living party level. Detailed diagnostics and unresolved stage-4/5 human balance checks are in SIMULATION_REPORT.md.

Story pages after clears follow the same habitat/faction sequence: marsh shard, bound crypt guardians, the stolen furnace seal, a fearful goblin tribe, then the mage's failed attempt to save it through control. Read STORY.md. The final valley resolution does not introduce a surprise combat mechanic or pretend stages 6-30 exist. Stage 000 separately teaches real movement, pincer and remote Linker actions before numbered stage 1.

## 2026-10-21: Random formation rehearsal
All numbered waves now use editable random arrival patterns (corners, flanks, split fronts, party-centered surround); ordinary waves rehearse these spatial arrangements before bosses use the same pool. No combat technique, enemy roster or prerequisite order changed. Tutorial placements remain authored. Prefer near-corners with pincer access; never relocate allies for arrivals. Current one-seed diagnostics identify stage1 attrition as a human-playtest priority; see WAVE_FORMATIONS.md.

