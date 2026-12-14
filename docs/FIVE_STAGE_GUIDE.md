# Five-stage campaign and growth — 2026-10-16

Character art revision: the user supplied two Pinterest collections and requested a new design pass. All 18 current characters now use assets/art/characters_v2; previous expansion illustrations remain as earlier versions. Portraits are individually adjusted editable crops of the same new full-body images used by cut-ins. Stage backgrounds are unchanged. See [Character Redesign](art/character_redesign/README.md) for prompts, sources, editing and actual validation.

| Stage | Environment | Waves | Entry level | Boss | Tactics |
|---|---|---|---|---|---|
| 1 | Ashen Ruins | 5 | 1 | Ember Dragon | Alternating flame rows/columns, knockback, low-HP meteor |
| 2 | Verdant Blight | 5 | 3 | Thorn Matron | Poison cross/ring and hunter summons |
| 3 | Sunken Sanctum | 4 | 5 | Tidemaw | Tidal rows/columns, two-cell knockback, healer summons |
| 4 | Storm Foundry | 4 | 7 | Storm Titan | Alternating lightning lanes/cross, push and mage summons |
| 5 | Eclipse Citadel | 5 | 9 | Eclipse Regent | Eclipse lanes, venom cross, gravity rows, two reinforcements |

There are 23 authored waves, six deployed heroes, seven ordinary enemy definitions and five bosses (18 managed units total), 26 skill resources and five stage backgrounds. Stage 1 retains its approved alpine backdrop; four new paintings cover stages 2-5. The production target remains 30 stages, with only 1-5 playable. No battle scenes were duplicated.

## Play and test

Update: Resume Campaign defaults to on. Startup reads existing version-1 clear keys and chooses the first uncleared authored stage in numeric order at wave 1. Clearing stages 1-2 resumes stage 3; a gap in clear records resumes the earliest gap. After all five are cleared, startup replays stage 5. EXP persists; incomplete waves, HP and positions are not restored. For explicit Inspector Stage Number / Start Wave entry with saved levels, disable Resume Campaign. Positive Test Party Level or disabled Progression Enabled also bypasses resume. Restore Resume Campaign on and Test Party Level 0 for normal play. These rules supersede the earlier startup wording below.

Open project.godot in Godot 4.7.2 standard and press F5. The saved scene now starts stage 1/wave 1 rather than the earlier temporary wave-5 test. Clear all waves and press Next Stage to continue. Stage 5 ends the campaign. Restart Battle returns to the Inspector entry stage/wave with fresh HP/positions and retained earned XP.

For direct testing, open scenes/battle/battle.tscn and select Battle. Campaign > Stage Number / Start Wave chooses authored content. Progression and Testing > Test Party Level: 0 uses saved levels, 1-30 supplies a test level and disables XP awards/saving for that encounter. For a late boss, select its stage, last wave, and level near the benchmark below. Set Test Party Level back to 0 for normal progression. Do not edit _restart(false). Advanced AI Enabled is normally on; old regression fixtures turn it off to isolate the original combat contracts, while new tests exercise production AI.

## Levels and rewards

ProgressionRules calculates cumulative EXP thresholds as 25 × (level-1) × level; cap 30. Level 2 needs 50 total EXP, level 3 150, level 4 300. UnitDefinition's base level and growth fields are shared authoring data. Effective HP grows 12%, offense 9%, defense 6% of the level-one base per level by default. These coefficients are editable per unit; growth recalculates from the base, never repeatedly multiplies a mutable stat.

Enemy defeat grants its editable XP Reward to every deployed hero, including currently defeated members; wave completion grants WaveDefinition.Reward Xp. EXP/levels persist after defeat/retry as requested. Runtime HP and positions are not saved. Level-ups add only the gained max HP to a living unit, and never revive a defeated one. One stable hero key currently represents one party hero's growth record; a general duplicate-owned-unit roster/equipment system is not implemented.

Systems/CampaignProgress stores version 1 data in user://campaign_progress_v1.json: per-key unit XP and cleared stage keys. Writes use a temporary file then rename. Definitions and the existing language/audio preferences are independent. Rewards are deduplicated within an encounter and commit an Undo boundary, preventing replaying a rewarded kill/wave through an older snapshot. Retrying begins another encounter and allows normal grinding. Summons use monotonically increasing battle IDs and do not reuse a slain unit's reward identity.

## Link skill 2

Every existing hero equips its matching new skill in slot 2, learned at level 4. Lightning's skill is library-ready; no seventh deployed hero was invented. Slot 3 remains None. The existing cumulative per-Attacker Linker gates remain: 1 enables slot 1, 2 slots 1+2, 3+ all slots, subject to conditions and learning level. Remote Linkers still do not use basic actions.

| Role | Slot 2 | Pattern from assigned Attacker |
|---|---|---|
| Sword | Blade Horizon | Entire vertical line, physical |
| Axe | Earth Splitter | Entire horizontal line, physical |
| Bow | Wind Compass | Entire row and column, physical |
| Fire | Inferno Column | Entire vertical line, fire magic |
| Water | Tidal Horizon | Entire horizontal line, water magic |
| Lightning | Thunder Cross | Entire row and column, lightning magic |
| Holy | Sanctuary Cross | Entire row and column including the Attacker, healing |

Damage power defaults to 1.35; Holy healing multiplier 1.6. SkillDefinition.Full Line and Minimum Level are editable. Origins and caster stats follow the existing assigned-Attacker rules, and clipping uses the actual board bounds. The separate overlapping zones of Holy slot 1 continue to stack independently.

## Enemies and boss rules

Ordinary enemies act alone on their countdown. AI searches reachable positions within Move Steps, scores expected damage/finishing hits, values vulnerable healers, penalizes open opposing-side pincers, and accounts for ranged/healer spacing. The Tide Acolyte prioritizes healing injured enemies. Thorn Stalkers apply poison; Iron Breakers push targets. No enemy Linker system was introduced.

BossRules builds the exact next telegraph from current position and boss action step. A boss attacks those cells before moving, then selects a new reachable position that pressures the party and changes the next warning. Each style has distinct geometry. Poison lasts a finite number of player resolutions and deals 4% of max HP at application by default; a fresh application refreshes duration/strongest damage instead of accumulating unbounded stacks. Push stops at occupied/blocked/out-of-bounds cells and never overwrites or swaps another unit. Summons respect the enemy cap, use unique IDs, and are excluded from the current phase's action snapshot so they cannot attack immediately. All timings respect pause and battle speed.

## Art and editing

assets/art/expansion contains 18 original transparent full-body illustrations and four new landscapes. Original character art resources remain on disk but production definitions use the new images. Each UnitDefinition has separate Portrait and Full Body fields; portraits are editable AtlasTexture crops of the same image. Boss and hero cut-ins use Full Body with a larger unframed figure; ordinary cards keep ivory role marks, no resting outline, smooth pointer following and readable countdowns. Skill cuts do not replace combat targeting. Exact built-in image_gen prompts, output paths and source provenance are in docs/art/expansion/manifest.json. No external generated-image path is referenced at runtime.

The requested Fandom category was blocked by robots.txt in the browser fetch. Existing user screenshots and publicly discoverable character-art references guided the ink/watercolor, layered-costume, full-body presentation. Characters were generated as original designs, not copied game characters. The previously approved background remains stage 1.

The player Battle Log tab and Copy Battle Log button are removed. Developer diagnostic recording remains available internally for regression/debugging; it is not a menu screen. Pause now contains Options (index 0) and Help (index 1). Both English/Korean cover new names, patterns, growth guidance and descriptions.

## Balance evidence

| Stage | Benchmark party level | Boss HP | Optimized pincers (3 seeds) | Expected clear level |
|---|---|---|---|---|
| 1 | 2 | 538 | 6/6/6 | 3 |
| 2 | 4 | 979 | 5/5/5 | 6 |
| 3 | 6 | 1248 | 6/6/6 | 7 |
| 4 | 8 | 1582 | 6/7/6 | 9 |
| 5 | 10 | 1997 | 8/8/7 | 11 |

This controlled benchmark executes real pincer resolution at stated levels against each authored boss, with a fixed valid vertical formation and four Linkers, neutralized target affinity and three RNG seeds. It excludes enemy turns so it measures the offense budget rather than proving a human playthrough. Actual battles require avoiding telegraphs and restoring links after disruption. Expected clear levels sum authored enemy rewards and wave bonuses, excluding repeat grinding and extra summons. Separate real-AI tests execute each boss attack/summon and check damage, poison, cap, delayed actions and collision safety. The ratio damage and affinity rules remain unchanged. Ordinary stage-one neutral two-basic-hit reference remains approximately four pincers; role geometry/skills alter actual encounters.

Balance has been tuned and automatically checked across all five stages; human play feedback is still needed for fine tuning. No Android-device or exported APK performance certification is claimed. No recruitment, equipment, new 30-stage campaign, or complete Terra Battle combat reproduction was added.
