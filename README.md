# Tarra Chronicle — Godot tactical RPG

Current active decisions: [docs/CURRENT_STATUS.md](docs/CURRENT_STATUS.md). Working procedure and validation runner: [docs/WORKFLOW.md](docs/WORKFLOW.md). Older dated sections below preserve history and may be superseded.

## 2026-10-19: Title, practical tutorial, human Garr and story interludes (latest)

Run F5 for New Game / Continue / Tutorial / Language / Quit. New Game starts the level-one practical prologue and then stage 1; Continue retains saved XP and resumes the first uncleared stage. F6 on the shared battle scene still uses Inspector stage/wave controls.

The campaign has five numbered stages / 23 combat waves, plus a separate three-lesson stage-0 tutorial. Combat speed supports 1x/2x/3x; later waves feature up to twelve enemies and adaptive level floors. Enemy inspection has a distinct dark encounter backdrop. The approved six base illustrations are integrated; Garr is an elf water mage, Walter a human grandfather and Lucian a silver-wolf fire mage. Ornate appearance variants are reserved for a future upgrade feature.

Each completed stage opens a localized illustrated-background story. Read docs/STORY.md, docs/story_ko_review.md and docs/PROJECT_HANDOFF.md for current authoring, validation and release limitations. No Android package/store upload is included; physical-device and human balance testing remain.

## 2026-10-19: Five themed stages implemented and balance simulation (latest)

All five stages / 23 waves are now playable with the authored teaching sequence. Stages 3-5 use Skeleton Mage King, Goblin King and Goblin Mage King, nine new ordinary teachers, and three new habitat backgrounds. Read docs/FIVE_STAGE_COMBAT.md for actual wave lessons, six-phase boss cycles, Inspector resource paths, control rules and tuning. Earlier design-only/pending/old-boss statements below are historical and superseded. Stage/wave keys, six-allied-party limit, saved XP/clears, smooth drag, wave-continuous positions and no-rock content remain.

New EncounterAction resources under data/encounter_actions and the real Systems/EncounterDirector node implement editable phase schedules, tracked fire, fire lanes, warned capped summons, Heavy Smash, Fear, Domination, self-heal, shove and marked magic. Fear permits one random legal step after one player turn; Domination permits one hostile ordinary basic. Direct allied damage interrupts pending/active Domination. Two uncontrolled allies remain; recovery grants two committed turns of control immunity. Battle-local intent/relationships/cancellation/immunity are in existing deep snapshots, not saves. Enemy link slots remain None. The three replaced later bosses remain retired catalog entries with stable keys/art.

Balance: Walter MATK 4 -> 22; active ordinary HP growth 12% -> 8%; stage-3 recommended/ordinary/boss levels 6/6/7; Goblin King/Goblin Mage King base HP 880/840. Summons no longer grant permanent XP; authored kills and wave rewards still do, and defeat retains earned XP. Fixed-level simulation reports are docs/simulation/campaign_after.json (45 trials) and enemy_level_sensitivity.json (10). Recommended-level ordinary neutral basic budgets are 4-5 pincers; stationary linked boss reference budgets at recommended +1 are 5/7/9/10/10. Read docs/SIMULATION_REPORT.md for actual results and limitations. Bot success is NOT human win rate or proof of teaching comprehension.

Original art: assets/art/campaign_20261019 (nine teachers, three kings, three backgrounds); full-body sources and editable portrait crops. Exact built-in image_gen prompts/provenance/hashes: docs/art/campaign_20261019_manifest.json. Real Korean board/details/control/cut-in previews: docs/previews/campaign-*.png. All project-bound images are copied into the workspace with real alpha and mipmaps; no APK built.


## 2026-10-19: Approved teaching waves implemented; stages 3-5 designed (latest)

Stages 1/2 now teach their bosses in ordinary waves. Dewdrop Marsh introduces Charging Blue Slime (one-cell physical charge, push/nearest-empty relocation, 20% one-turn Stun) in wave 2 and Budding Green Slime (one random Blue summon every 3 phases) in wave 3; wave 4 combines both. Both have new original transparent art and keep their color tier stats. Crownless Crypt introduces vertical Sword strikes with guaranteed Stun, horizontal Axe strikes, then the tracked 3x3 Fire Mage with guaranteed one-turn 4% Burn. Both stages have new habitat backgrounds and localized wave names. Read docs/STAGE_DESIGN.md for actual mappings. Earlier pending/unapproved statements below are historical and superseded.

All ordinary enemy link slots stay None. New Enemy Technique and Basic Shape exports are editable in UnitDefinition. Teachers share the kings' charge/target-cache/group-summon code, work with both AI modes, and resolve warned attacks before repositioning. Shared skeleton definitions also change their existing later-stage appearances; current stage-3/4/5 bosses remain untouched. No rocks, APK, progression or save-format changes.

The user's new stage-3 Skeleton Mage King, stage-4 Goblin King and stage-5 Goblin Mage King directions now have a concrete DESIGN-ONLY specification in docs/STAGES_003_005_DESIGN.md: teacher encounters, repeating boss phases, Fear/Domination rules, release/counterplay and immunity. Those new bosses/statuses/art are NOT implemented yet.


## 2026-10-19: Two kings, slime tiers and required stage philosophy (latest)

Stages 1/2 now use Slime King and Skeleton King, with original full-body/portrait art. Their specified charge/displacement/group summons and dual-cadence physical/magic attacks are implemented; see `docs/BOSSES_001_002.md`. Stages 3-5 retain their existing mechanics. All bosses are classless; Argon/Veyra remain retired definitions. Boss turn choices are cached and included in existing undo state.

At equal levels, Blue < Green < Red Slime: base HP 160/180/200, ATK 10/12/14, MATK 8/9/10, DEF/MDEF 24/26/28. This hierarchy must survive level growth.

MANDATORY design reference: `docs/STAGE_DESIGN.md` (also linked in AGENTS.md). Keep ordinary enemies, boss and habitat coherent. Every boss rule must be practiced in an earlier ordinary encounter; increase familiar range/frequency/combinations rather than surprising players with new rules. Current stages 1-2 still have teaching/theme gaps and are NOT design-complete. The user chose to approve a supplementation proposal before ordinary-enemy ability, wave or background changes. Those proposals are documented but NOT implemented. Do not mistake them for completed content. No APK built.


## 2026-10-19: New ordinary enemy roster (latest)

Eleven new enemies now replace all ordinary wave spawns and boss summon references in stages 1-5; stage/wave keys, counts/positions and progression remain. See `docs/ENEMY_ROSTER.md` and `docs/new_enemy_roster.json` for the exact roster and wave assignments. Slimes are classless physical cross-1 attackers; skeletons use cross-2 physical/fire magic; armed goblins use physical cross-1 with 20% one-turn control-only Stun. Holy staff goblins are Mage/Holy cross-1 healers. Fire skeletons inflict 20% one-turn Burn at 4% max HP. These enemy-specific basics supersede the older statement that every enemy has one-cell damage basics. Allied basics and role links remain unchanged.

Editable definitions: `data/units/enemies/new_roster/`. Eleven generated transparent full-body images and portrait sources: `assets/art/enemies_20261019/`. Exact prompts/provenance/crops: `docs/art/enemy_roster_20261019_manifest.json`. Seven old ordinary definitions are retained with Encounter Enabled=false and cannot be used in validated waves/summons. Five bosses remain active with new summon types. No APK built.

Stun blocks only direct dragging for the next player turn; swaps/pincers/links still work. All-stunned parties auto-pass once through paced resolution. Burn ticks after the next committed player action, not on application. Existing poison and allied regeneration remain separate. Runtime statuses use the existing deep undo state and do not change saved progression. Initial stat tuning and device balance still need human playtesting.


## 2026-10-19: Allied role links (latest)

Supersedes the earlier basic-only ally loadouts and old level-4 Link 2 progression. Non-boss enemies remain basic-only; boss patterns are unchanged. All six allies equip role links, with cumulative per-Attacker Linker gates 1 / 2 / 3+, at level 1. Mage slot 3 remains None. Basic attacks are still one adjacent cardinal cell and Holy basics still deal magic damage.

| Role | Slot 1 | Slot 2 | Slot 3 |
| --- | --- | --- | --- |
| Sword | Rising Slash: vertical 2 cells each | Sword Mastery: caster ATK/MATK +10% | Blade Column: full vertical line |
| Axe | Cleave: horizontal 2 cells each | Axe Mastery: caster ATK/MATK +10% | Axe Horizon: full horizontal line |
| Bow | Cross Shot: cardinal 1 cell each | Bow Mastery: caster ATK/MATK +5% | Crossfire: full cardinal cross |
| Mage | Arcane Field: complete 3x3 square | Arcane Mastery: caster ATK/MATK +5% | None |
| Holy | Cross Mend: cardinal 1-cell allied heal | Renewal: convert own link healing to 3 ticks | Radiant Cross: full cardinal allied heal |

Offensive/healing areas are centered on the assigned Attacker and use the caster's stats. Physical skills use their role weapon; Mage skill inherits the caster's element; Holy recovery is neutral. Line/cross skills exclude the center Attacker cell, while Mage's square includes its center geometrically. Damage power and Holy healing multiplier are 1.0; previous unit stats and damage affinities remain unchanged.

Approved clarification: slot 2 modifies only the skill holder for this pincer, including a direct Attacker's own basic if its side unlocks slot 2. It never boosts the owning Attacker on behalf of a remote Linker. Modifiers are rolled with other slots before basics and applied using transient stat copies, with no mutation of content, saved growth or later pincers. They appear in the attacker cut skill list and do not inflict a separate hit.

Approved Holy clarification: basic magic damage remains unchanged. When Renewal activates, each of the holder's healing links creates an independent recipient recovery pool with exactly the rolled healing total, split over three ticks. Tick 1 occurs at the end of the current committed player resolution, before enemy actions/wave transitions; the next two occur at subsequent player resolution ends. Integer remainders are preserved. Full-HP recovery is wasted normally. Multiple casters, reapplications and overlapping slots 1/3 stack as separate pools. Dead recipients cannot revive; pools carry across waves, reset on restart, and are included in existing deep undo snapshots. These are battle statuses, not persistent save additions.

Authoring: `data/skills/role_links/*.tres`, the six `data/units/allies/*.tres` loadouts and `data/catalogs/game_content.tres`. SkillDefinition exposes Attack Bonus, Regeneration Turns and Inherit Caster Element; Area Pattern adds Square. Existing skill keys/files are retained unequipped for editor compatibility. All skill names and effect explanations support English, Korean, Traditional Chinese, Spanish and Brazilian Portuguese. Balance and device playthrough remain pending.


## 2026-10-19: Non-boss basic-only combat (latest)

All five non-boss roles on both teams now attack exactly one adjacent cell in each cardinal direction. Sword/Axe/Bow use ATK versus DEF; Mage/Holy use MATK versus MDEF. Holy basic attacks damage opponents and no longer heal. Allied pincer eligibility and Linker ownership are unchanged. All 13 non-boss definitions equip None in all three slots, including level-4 slot 2. Ordinary enemy poison and push exports are reset to zero. Boss patterns and summons remain; summoned ordinary units follow the new basics. Existing skill definitions are retained unequipped for future editing. Existing stats, affinities, growth and saves are unchanged; Holy currently has low MATK, so balance is not retuned.


Open project.godot in Godot 4.7.2 standard and press F5. Read [Continue Here](CONTINUE_HERE.md) for handoff and the [Five-stage Guide](docs/FIVE_STAGE_GUIDE.md) for content, authoring and balance.

All 18 characters now use a new Pinterest-referenced design pass, with individually adjusted portraits and matching full-body cut-ins. See [Character Redesign](docs/art/character_redesign/README.md) for editable asset paths, reference provenance and previews.

Five authored stages contain 23 continuous waves. Six heroes earn saved EXP, grow stronger and learn full-line link skills at level 4. Seven ordinary enemy types and five bosses use role-aware movement/healing, poison, knockback and capped summons. Clear a stage and press Next Stage. Target 30 is future scope; only stages 1-5 are playable.

Drag an ally within six seconds to form a pincer. Attackers perform their own role basics; Linkers cast unlocked skills. Count Linkers separately for each Attacker: 1 / 2 / 3+ unlock cumulative slots. Straight links cross empty cells; enemies block them. Holy/healing is neutral; Sword > Axe > Bow > Sword and Lightning > Water > Fire > Lightning apply x1.5/x0.5 damage. Learned slot 2 reaches both board edges from the assigned Attacker.

Kill/wave EXP remains after defeat. Inspect by holding/right-clicking to see level/EXP/stats and skill conditions. Pause offers English, Korean, Traditional Chinese, Spanish and Brazilian Portuguese, working music/effects sliders and Help; player Battle Log is removed. 1x/2x does not shorten movement. Art uses editable portrait crops and full-body cut-ins with a different background per stage. Allies keep positions between waves.

## Inspector testing

Normal startup uses saved clear keys to resume the first uncleared stage at wave 1. A fresh save starts stage 1; clearing all five stages makes startup replay stage 5. EXP is retained, but incomplete waves, HP and positions are not restored.

Select Battle in scenes/battle/battle.tscn. Disable Campaign > Resume Campaign to use Stage Number / Start Wave with saved levels. Boss entries: 1/5, 2/5, 3/4, 4/4, 5/5. Test Party Level 0 uses saved growth; a positive level bypasses resume and is an isolated no-reward override. Restart uses the current encounter entry point. No script edits or Options stage selector are needed.

## Authoring and validation

Units & Skills edits shared Resources. Stage/wave files live under data/stages; reuse the same Battle scene. UnitDefinition exposes growth, Full Body and Enemy Tactics/Boss Pattern; waves expose Enemy Level and Reward Xp. See [Editor Guide](docs/EDITOR_GUIDE.md), [Content Library](docs/CONTENT_LIBRARY.md), [Architecture](docs/ARCHITECTURE.md) and [Localization](docs/LOCALIZATION.md).

All 29 regressions passed, followed by targeted UI/help reruns. [Balance evidence](docs/campaign_balance_results.json) is a controlled real-pincer benchmark, not a human playthrough. Player feedback and Android/exported-APK tests remain necessary. No equipment, recruitment, general duplicate-owned-unit roster or all-30-stage campaign is implemented.


## Current audio

The user-requested audio trial installs Glassbound March, a 64-second original synthetic loop, and 12 event-based effects for movement, physical/magic attacks, healing, links and UI. Edit Battle > Audio > Music/Effects; adjust volume under Pause > Options. Existing music is retained for rollback. This is a newly synthesized listening/gameplay draft, not copied reference audio. Technical playback and volume/mute checks passed; Android and listening-quality review remain separate.


## 2026-10-21: Camp and gold economy (current)

New Game/Continue enter the new editable camp; cleared-stage stories return there. Six-party inspection, selected-unit XP training, unit-specific link-fragment purchases, repeat-stage selection and persistent gold are connected. New games earn gold rather than direct kill XP; old XP/skills are preserved on migration. Read docs/CAMP_SCREEN.md for actual flow, editable scenes/shop Resource, save compatibility, validation and unresolved economy balance. Earlier direct-XP flow/simulation statements are historical. No APK/device verification.


Basic action update (2026-10-21): offensive allied Attackers hit the whole enclosed enemy group; Cleric participants (Attacker or Linker) instead heal cardinal1 around themselves immediately, with no self-heal or enemy damage. Learned link skills retain their own areas and Link2 regeneration applies to link healing only. No stat/price/reward changes. Latest tests and economy simulation caveats: docs/PROJECT_HANDOFF.md.
