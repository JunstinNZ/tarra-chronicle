# Project Architecture

## 2026-10-19: Five themed stages implemented and balance simulation (latest)

All five stages / 23 waves are now playable with the authored teaching sequence. Stages 3-5 use Skeleton Mage King, Goblin King and Goblin Mage King, nine new ordinary teachers, and three new habitat backgrounds. Read docs/FIVE_STAGE_COMBAT.md for actual wave lessons, six-phase boss cycles, Inspector resource paths, control rules and tuning. Earlier design-only/pending/old-boss statements below are historical and superseded. Stage/wave keys, six-allied-party limit, saved XP/clears, smooth drag, wave-continuous positions and no-rock content remain.

New EncounterAction resources under data/encounter_actions and the real Systems/EncounterDirector node implement editable phase schedules, tracked fire, fire lanes, warned capped summons, Heavy Smash, Fear, Domination, self-heal, shove and marked magic. Fear permits one random legal step after one player turn; Domination permits one hostile ordinary basic. Direct allied damage interrupts pending/active Domination. Two uncontrolled allies remain; recovery grants two committed turns of control immunity. Battle-local intent/relationships/cancellation/immunity are in existing deep snapshots, not saves. Enemy link slots remain None. The three replaced later bosses remain retired catalog entries with stable keys/art.

Balance: Sera MATK 4 -> 22; active ordinary HP growth 12% -> 8%; stage-3 recommended/ordinary/boss levels 6/6/7; Goblin King/Goblin Mage King base HP 880/840. Summons no longer grant permanent XP; authored kills and wave rewards still do, and defeat retains earned XP. Fixed-level simulation reports are docs/simulation/campaign_after.json (45 trials) and enemy_level_sensitivity.json (10). Recommended-level ordinary neutral basic budgets are 4-5 pincers; stationary linked boss reference budgets at recommended +1 are 5/7/9/10/10. Read docs/SIMULATION_REPORT.md for actual results and limitations. Bot success is NOT human win rate or proof of teaching comprehension.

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

Authoring: `data/skills/role_links/*.tres`, the six `data/units/allies/*.tres` loadouts and `data/catalogs/game_content.tres`. SkillDefinition exposes Attack Bonus, Regeneration Turns and Inherit Caster Element; Area Pattern adds Square. Existing skill keys/files are retained unequipped for editor compatibility. All skill names and effect explanations support English/Korean. Balance and device playthrough remain pending.


## 2026-10-19: Non-boss basic-only combat (latest)

All five non-boss roles on both teams now attack exactly one adjacent cell in each cardinal direction. Sword/Axe/Bow use ATK versus DEF; Mage/Holy use MATK versus MDEF. Holy basic attacks damage opponents and no longer heal. Allied pincer eligibility and Linker ownership are unchanged. All 13 non-boss definitions equip None in all three slots, including level-4 slot 2. Ordinary enemy poison and push exports are reset to zero. Boss patterns and summons remain; summoned ordinary units follow the new basics. Existing skill definitions are retained unequipped for future editing. Existing stats, affinities, growth and saves are unchanged; Holy currently has low MATK, so balance is not retuned.


Campaign resume: CampaignProgress.resume_stage sorts authored stages by number and selects the first permanent stage key absent from the existing version-1 cleared list, falling back to the final stage when all are cleared. Battle loads progress before resolving its starting stage. Resume Campaign defaults on; explicit Inspector testing disables it, while positive Test Party Level or disabled Progression Enabled also bypasses it. No mutable checkpoint fields were added to shared Resources or the save schema.

Current expansion (2026-10-16): stages 1-5 / 23 waves, saved growth/XP, level-4 full-line link 2, seven ordinary enemies/five bosses, original portrait/full-body art and stage backgrounds are implemented. Player Battle Log is removed; Pause is Options (0) / Help (1). Read [Five-stage Guide](FIVE_STAGE_GUIDE.md) for authoritative rules, Inspector fields, source paths and limits. Earlier one-stage/no-growth/all-None/old-art statements below are historical and superseded. Recruitment/equipment/general owned-copy inventory remain unimplemented.

Language support: Pause > Options switches English/Korean live. Edit assets/localization/ko.po for Korean translations; preserve English source strings and permanent content keys. LanguageSettings owns only user://preferences.cfg, independently of audio and future gameplay saves. The theme bundles Noto Sans KR as a fallback. See [Localization](LOCALIZATION.md).

The shared painted background is editable at Background (TextureRect/ShaderMaterial); Board > Landscape Mode switches between a thin scenic grid and legacy stone tiles. Unit cards expose Corner Radius / Portrait Softness, with a separate Shadow node below Portrait. See [Current State](CURRENT_STATE.md#continuous-landscape-and-softer-unit-cards-2026-10-15).


Range and link previews are editable at `Battlefield/RangePreview` (`scenes/board/range_preview.tscn`). Cyan/green previews follow current role/pincer/link rules; enemy attacks display red. Battle > Combat Pacing controls slower attack timing. PauseMenu/SpeedButton toggles 1x/2x combat playback without shortening the six-second drag budget. See [Current State](CURRENT_STATE.md#range-previews-and-combat-speed-2026-10-15) for timing and speed boundaries.


Current active link slots unlock cumulatively from Linkers owned by the same Attacker (excluding both Attackers and opposite-side Linkers): 1 -> slot 1; 2 -> slots 1-2; 3+ -> all three. Only direct leaders perform basic actions. See [Combat Design](COMBAT_DESIGN.md#cumulative-link-slot-activation-2026-10-15).


## Role basic actions (2026-10-15)

Role basics are separate from link slots and centered on the acting unit. Existing allies now equip their assigned-Attacker role skill in slot 1; other slots and enemies remain None. Blank new units start with three None slots. Sword/Axe/Bow use physical damage, Fire/Water/Lightning magic damage and Holy nearby healing (no self-heal). Ordinary enemies share these patterns and ratio damage; boss patterns retain fixed damage. See [Combat Design](COMBAT_DESIGN.md#role-basic-actions-2026-10-15) for exact ranges, timing, targeting and tuning limitations. Implemented in `scripts/battle/basic_attack_rules.gd`; tested in `tests/regression/basic_attack_test.gd`.


Updated: 2026-10-14. Target: 30 stages, variable waves per stage, a growing owned roster, at most six deployed allies, equipment and unit levels.

## Implemented foundation

The authoring entry point for units/skills is now `data/catalogs/game_content.tres` (GameContentCatalog). The reusable battle references it and builds its compatibility unit lookup from it. The enabled `addons/content_library` Godot editor plugin edits these same Resources through Units & Skills; it does not own gameplay state. UnitDefinition uses three named SkillDefinition references for every non-boss, an explicit Is Boss exemption, and separate optional Boss Skills. Its computed `skills` property is the runtime ordered list. See CONTENT_LIBRARY.md. Adding definitions does not instantiate more party members or implement an owned roster.

The current playable content is **stage 001 with five waves**, not 30 completed stages. `main_campaign.tres` declares a target of 30 and lists only authored stages. One reusable Battle scene runs all authored stages. On Battle, select Campaign and Stage Number in the Inspector. Selecting a number without authored data reports a content error instead of silently reusing stage 1.

```text
scenes/
  battle/battle.tscn          Reusable battle, not one copied scene per stage
  board/                     Board and telegraph visuals
  units/                     Reusable unit presentation
  ui/                        HUD, party cards and unit inspection
  effects/                   Combat effects and skill cut-ins
scripts/
  battle/battle_controller.gd Input and turn orchestration, battle-local state
  battle/systems/            WaveController and EnemyAI scene nodes
  battle/*_rules.gd          Pure pincer, chain and damage calculations
  content/                   Inspector-editable Resource schemas and validators
  board/, units/, ui/, effects/ Presentation scripts
data/
  campaigns/main_campaign.tres
  stages/stage_001/stage.tres
  stages/stage_001/waves/wave_01.tres ... wave_05.tres
  units/allies/, units/enemies/
  skills/
assets/
  art/characters/, art/boards/
  ui/themes/, ui/icons/
docs/                        Guides, handoff, architecture and art provenance
  previews/                  Generated screenshots, ignored by Godot
tests/
  regression/                Battle, rules, drag, inspection, telegraph, content
  tools/preview.gd           Screenshot generation
```

Tests and docs have `.gdignore`: they are available on disk and to direct test commands but do not clutter the Godot asset browser. Preview generation writes into `docs/previews`. `.godot` is regenerable cache. Existing `android/build` is retained and ignored; it is not gameplay source. Four verified empty editor-support folders were removed.

## Scene responsibilities

Skill eligibility is evaluated by CombatRules with the live caster HP and total pincer participants before skill rolls. Editor/catalog storage validates configuration; it never performs battle actions. Normal enemies carry editable three-slot data, but their activation remains deferred by explicit user choice. Boss AI continues its existing scripted patterns, separate from optional authored Boss Skills. Resource creation/saving helpers live under addons/content_library and are regression-tested using cache-only copies, never production-resource mutations.

Battle owns live units, the RNG and undo snapshots. `Systems/WaveController` handles arriving enemies, free spawning, wave recovery and battle completion. `Systems/EnemyAI` handles enemy paths, movement, attacks and boss patterns. Both are battle-local systems and currently receive state through their parent Battle; this is a deliberate intermediate boundary, not a global singleton. The controller keeps small forwarding methods for its existing test/tool entry points.

HUD, Board, Unit, UnitDetails and SkillCutin remain reusable scenes. They display state or emit intent; they must not become the owners of campaign progress, inventory or unit progression. No global singleton is required for this structural update.

## Content identity

UnitDefinition Weapon/Element are shared content classifications independent of presentation Role. SkillDefinition Weapon/Element classify a particular damage skill. Battle copies unit affinity values into encounter-local models; it does not mutate shared definitions when applying matchup bonuses. Weapon enum None supports untyped/out-of-cycle units; Holy is excluded from the elemental cycle. CombatRules owns the two cyclic tables and multipliers. These fields do not introduce equipment, owned gear, jobs or progression.

The active Role enum is limited to Sword=0, Axe=7, Bow=1, Fire=8, Water=9, Lightning=10, Holy=11. Values are deliberately sparse to preserve retained content identities; use dictionary membership and role_label(), not role-array indexing. Explicitly migrated resources: Sera 3->11, Sentinel 2->7 plus Axe Weapon, boss 6->8. No permanent unit/skill keys or UIDs changed. ContentValidator rejects retired/unknown roles.

Campaigns, stages, waves, units and skills have permanent keys. Keys are separate from editable display names, array positions, Godot UIDs and file paths. Once saves refer to a key, changing it requires a migration. Battle-local ally IDs (currently 0–5) and enemy IDs (100+) are temporary encounter identifiers, not persistent roster identity. Validation rejects duplicate stage/unit/skill keys, missing stage/wave data, mismatched enemy/spawn counts and parties larger than six.

## Progression boundary for future features

These are design boundaries, **not implemented features or finalized balancing rules**:

| Layer | Responsibility | Expected location when implemented |
|---|---|---|
| UnitDefinition | Shared base stats, art, skill references, permanent unit key | `data/units/`, `scripts/content/` |
| Owned unit instance | Unique owned-unit ID, definition key, level, XP, equipped item instance IDs | `scripts/progression/` |
| ItemDefinition | Shared item identity, art, allowed equipment rules and stat effects | `data/items/`, `scripts/content/` |
| Owned item instance | Unique owned-item ID and rolled/upgrade state, if required | `scripts/progression/` |
| Party selection | References to up to six owned-unit IDs; independent of total owned roster | `scripts/progression/`, `scenes/party/` |
| Effective stats | Base definition + level growth + equipped effects, computed for battle entry | `scripts/progression/` |
| Battle model | HP, grid position and temporary effects copied for one encounter | `scripts/battle/` |
| Save repository | Explicit versioned data and migrations; save keys/values rather than scene paths | `scripts/persistence/` |
| Campaign progress | Cleared stage keys, unlocks and awarded rewards, separate from wave index | `scripts/progression/` |

Never store a player's current HP, XP, level or equipped items directly on a shared UnitDefinition. Two owned copies of the same unit may have different levels and equipment. Recomputing effective stats must start from base values, so re-equipping does not repeatedly stack bonuses. Saves must not serialize Nodes, Resources, runtime dictionary indices or whole scene trees. Rewards should be awarded once under a stage-clear transaction; battle undo must not duplicate inventory or progression.

Equipment slots, experience curves, growth coefficients, reward tables, recruiting and save implementation still require gameplay decisions. Do not introduce arbitrary slot counts or placeholder systems under the name of organization.

## Adding a real stage

1. Create `data/stages/stage_002/` with its own `stage.tres` and `waves/`.
2. Use StageDefinition and WaveDefinition resources with distinct permanent keys and correct stage number.
3. Add authored wave resources in stage order; enemy and position arrays must match.
4. Add the stage reference to `data/campaigns/main_campaign.tres`.
5. Choose that stage number on Battle to test. Reuse existing unit/skill Resources instead of copying their stats into wave files.
6. Validate encounters and add stage-specific checks. An extra entry or copied wave is not a finished stage.

Do not pre-create 29 empty playable stages, duplicate battle scenes by stage number, or preload all future owned units into the battle tree. The current editor party is the initial six-person formation; roster selection will populate those battle slots when implemented. Stage selection/completion UI, automatic stage-to-stage campaign progression, equipment, levels and saves are not implemented by this update.

## Change checklist

- Move `.uid` companions with scripts; update resource paths, previews, tests and guides together.
- Preserve drag smoothness, no drag trail, wave-continuous ally positions, chain rules, long-press inspection and readable cut-ins.
- Keep game text and documentation English; conversation with the user is Korean.
- Keep tuning values in exported properties and content in `.tres` Resources.
- Run affected regression suites and the content validator; use the graphical preview after visual or path changes.
- Update PROJECT_HANDOFF after meaningful changes and distinguish tested behavior from future scope.

## Mobile presentation update

BattleLayout now fits the whole Battlefield to portrait displays. The HUD has only top information/time controls and conditional battle-end text; no bottom party/action strip remains. PartyCard is retained as a reusable asset for a future roster screen, not an instantiated battle HUD dependency.

UnitDefinition exports Role (presentation category) and Action Interval (enemy phases). Live action countdowns are copied into battle models and included in undo snapshots. These fields do not introduce RPG job progression. Role SVGs are in `assets/ui/icons/roles`, and atlas-aware portrait clipping is in `assets/shaders/rounded_portrait.gdshader`.

## Authored encounter architecture

EncounterAction is an immutable Resource with a permanent action key, kind, first/repeat enemy phase, power/count/axis/status/heal/summon/reposition tuning. UnitDefinition.encounter_actions is a validated Resource array to avoid definition self-array cycles. Boss and teacher schedules share the same executor. Legacy kings/ordinary AI remain in EnemyAI; both AI-mode entry points dispatch authored encounters to Systems/EncounterDirector before legacy logic. BossRules.plan delegates to the cached encounter intent for compatibility.

Enemy models store encounter_phase, encounter_intent and encounter_acting. Cached action records contain immutable resource references plus target IDs, lane choices, advertised summon cells and cancellation flags. Continuous preview updates only tracked target positions, never RNG selection. Summon cells and control targets never silently retarget after invalidation. Begin/end action lock/unlock and post-action reposition prepare the next intent. All current state is covered by existing unit/RNG deep undo snapshots.

Allied owned allegiance remains false even during Domination; PincerRules and LinkRules exclude dominated allies and block rays through them. A temporary copy with enemy=true is used only for its one forced ordinary basic. Direct source IDs in basic/link damage feed interruption; statuses lack source IDs and cannot interrupt. Cleanup/wave boundaries release relationships. Two-turn immunity decreases only on committed player resolution. Summoned model tags prevent renewable XP awards in CampaignProgress; source Resources/save schema remain unchanged.


## Campaign flow and practical tutorial

GameSession is a local scene-flow autoload. It loads version-1 save summaries and passes an explicit one-shot launch request to the shared Battle scene. It does not own combat models or mutate shared content. With no request, Battle follows its existing Inspector behavior. New Game writes an atomic replacement save; Continue resolves the first uncleared stage; Tutorial practice bypasses progression. CampaignProgress owns XP/clear commits and the optional tutorial_completed flag.

TitleScreen and StoryScreen are ordinary editable Control scenes. A StageDefinition owns localized source story pages and background. Story completion returns through GameSession to the next authored stage, or title after stage 5. No battle-scene copies were created. Scene-driven story flow is enabled only for menu launches so direct regression and Inspector battle entry remain stable.

Stage 000 is a separate CampaignDefinition.tutorial_stage. TutorialDirector is a real battle-local system with checkpoint state. TutorialOverlay and TutorialMarkers are separate editable nodes. It executes the production pincer/link functions for lessons but bypasses enemy phases and permanent rewards. Preparing party positions happens before enemy spawn placement; normal lesson transitions preserve them.

Enemy growth is applied to mutable models during WaveController spawn. Enemy definitions and authored levels remain immutable. EncounterAction spawn patterns choose and cache warned cells once, then honor occupancy at execution. The total spawn ceiling is twelve living enemy models, in addition to content-specific caps.


## Resource loading transitions

GameSession owns an app-session campaign/PackedScene cache and a frame-polled threaded-load state machine. LoadingOverlay is a real CanvasLayer scene, shown before requests begin. ResourceLoader status is polled until loaded; only then is the result obtained. Battle nodes are instantiated on the main thread and the overlay dismisses only after the new current scene is ready. Duplicate requests are ignored while loading. Main-thread script warmup precedes background resource decoding; keep BATTLE_SCRIPT_PATHS in sync when adding runtime scripts. No runtime filesystem discovery is required in exported builds.


## Frame-work caching (2026-10-19)

RangePreview separates targeting geometry invalidation from animated pulse drawing. Explicit refresh rebuilds on demand; automatic state checks include board blockers, positions, living/team/control status and targeting metadata. BattleHUD includes locale in its display-state cache. Board grid and tutorial markers redraw only on relevant changes; danger cells continue pulsing. The board layout cache accepts legacy string/null values during editor hot reload and validates types before comparing arrays. See the latest handoff checkpoint for measured limits and pending load-dependency work.


## GPU texture storage (2026-10-20)

Large painted assets use platform-native GPU-compressed import variants, preserving the existing Resource dependency graph and source artwork. This reduces measured desktop texture residency from about 412MiB to 103MiB and accelerates decoding/upload, but does not implement per-stage streaming or bound the existing app-session cache. The catalog remains the editable source of definitions, including retired entries. Texture-memory measurements exclude CPU/process totals. Android ETC2 intermediates are generated; physical-device performance remains unverified.

## 2026-10-21: Independent allied stat growth
ProgressionRules.apply recomputes immutable-definition-based runtime stats using HP Growth and, when Individual Stat Growth is enabled, separate physical/magical offense/defense rates. All six current ally Resources opt in. Existing enemies retain shared rates. Version1 saves still store XP and clears, not frozen stats. See ALLY_STAT_GROWTH.md for authored tables and diagnostics.



Difficulty tuning (2026-10-21): WaveDefinition now exports Offense Multiplier for both post-growth ATK and MATK of authored arrivals, alongside HP Multiplier. The 23 numbered encounters are harder; tutorial remains unchanged. Summon stats use their existing system. See DIFFICULTY_TUNING.md for values, scope and simulation limits.


## 2026-10-21: Camp and gold economy (current)

New Game/Continue enter the new editable camp; cleared-stage stories return there. Six-party inspection, selected-unit XP training, unit-specific link-fragment purchases, repeat-stage selection and persistent gold are connected. New games earn gold rather than direct kill XP; old XP/skills are preserved on migration. Read CAMP_SCREEN.md for actual flow, editable scenes/shop Resource, save compatibility, validation and unresolved economy balance. Earlier direct-XP flow/simulation statements are historical. No APK/device verification.
