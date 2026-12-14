# Godot Editor Guide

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


## 2026-10-19: Rocks disabled (latest)

All five authored stages now start without terrain placements or random rocks. Stage 1 fixed rock reference is removed and Random Rock Count is 0, so movement and links are no longer blocked by those rocks. Terrain assets and the generator remain available for later authoring; terrain regression uses a private optional-rock fixture. Earlier five-rock instructions are historical.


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


## 2026-10-18: Adjacent basics and unified Mage class (latest)

Supersedes the earlier two-tile allied basics. Every allied basic action reaches exactly one tile up/down/left/right, including Holy recovery (still no self-heal). Pincer leader eligibility and link skill ranges remain as authored.

UnitDefinition now exposes five roles: Sword, Axe, Bow, Mage and Holy. Mage uses value 8; all authored former Water/Lightning unit resources migrated from 9/10 to 8. Unit keys, growth saves, elements and learned skills are preserved. Basic magic takes its element from the unit's element field rather than an elemental class. Enemy basic patterns retain their previous ranges, selected using role plus element. Boss patterns remain separate.

All Mage cards and inspection icons use assets/ui/icons/roles/mage.svg, a matching ivory staff mark. Role names, Korean translation (법사), basic descriptions and English/Korean Help are updated. Fire/Water/Lightning symbols remain in the elemental affinity legend because those represent elements, not classes.

Validation: basic actions 308 checks, party roles/spell resolution, affinity 59 checks, combat sequence, content, range preview and localization all pass. Imported and inspected actual Korean battle render at docs/previews/preview-ko.png. Party spell tests clear stage terrain before placing their controlled link formation; the Holy sequence fixture now includes an adjacent recovery target. No APK built; physical-device testing remains pending.

## 2026-10-18: Readable cutscene text over illustrations (latest)

Cut captions now use a six-pixel near-black outline, a small dark shadow, and brighter owner text. Both Owner and Skill labels use absolute canvas Z 80 so either attacker illustration cannot cover the other caption. Battlefield brightness and large portrait sizes are unchanged.

Verified the actual Korean render at docs/previews/attacker-link-cuts-ko.png. Simultaneous attacker cuts and 816 viewport/list bounds checks pass; combat sequence validation also passes. No APK was built.

## Undimmed, bounded attacker cuts (latest)

Dimmer/Backdrop Opacity are removed. Safe Margin (12) now bounds full portrait/caption geometry during entrance and exit. Actual list height determines caption placement; two lists occupy separate vertical regions. Long lists can widen and reduce font size. Caption backgrounds draw below all portraits; outlined text draws above. Full-body size and top/bottom alignment remain independent of caption placement. Earlier dimmed-showcase instructions are historical.


## Illustration showcase (latest)

AttackerLinkCuts now uses 340x500 portraits plus a fading 0.82-opacity Dimmer. Portrait Top/Bottom are 12-unit field insets, independent of strip anchors. Text Column Offset keeps skill-list width independent of picture size. TextPlate and labels sit above artwork. Upper text anchor is 0.04; lower 0.70. Earlier negative offsets and smaller sizes are historical. The showcase fully exits before damage.


## Pincer-safe rock placement (latest)

Stage 1 fixed rock is now (2,3); random rocks cannot occupy the border or eliminate the last pincer pair for any remaining free cell. Real corner cells must retain both inward neighbors. Random placements retain connectivity and spawn reservations. Restart to generate a corrected layout. Custom fixed/manual obstacles still require sensible authoring. Earlier fixed (0,3) instructions are superseded.


## Large diagonal link portraits (latest)

AttackerLinkCuts now fixes attacker 1 upper-left and attacker 2 lower-right, with 230x320 full-body portraits. The second portrait sits right with text left. Tune Portrait Size/Top, Upper/Lower Anchor Ratio and panel height on Battlefield/AttackerLinkCuts. Slots remain stable when only attacker 2 links. Previous owner-position anchoring is superseded.


## Attacker portrait cuts (latest clarification, 2026-10-18)

Battlefield/AttackerLinkCuts owns two simultaneous attacker panels after basic attacks. One linked owner -> one panel; both -> both panels. Portrait is the actual attacker; text is Linker + skill. Edit scenes/effects/attacker_link_panel.tscn or AttackerLinkCuts root enter/slide/size properties. Cutins Enabled toggles this presentation. Earlier floating-label-only guidance below is superseded.


## Compact combat text (2026-10-18)

Allied pincer links now use scenes/effects/link_callout.tscn instead of portrait cut-ins. Owner is the assigned Attacker, Skill contains caster + skill name. Edit its root lifetime/width/rise and child labels/plate. Battle > Combat Text controls sequential basic interval, link text lead and link interval; Battlefield/Effects > Number Stack Gap controls separation of consecutive numbers on one recipient. All offensive basics precede offensive links, then recovery; Holy basics count as recovery. Existing post-action poison remains; new DoT mechanics are not implemented. Portrait cut-in scene remains for other uses.


## Typography A (2026-10-18)

Body/buttons/numbers: assets/ui/themes/body_font.tres (bundled Pretendard). Headings: heading_font.tres (Cinzel 600 with Noto Serif KR 600 fallback). Edit a title Label > Theme Overrides > Fonts > Font to change a local role. Battle and details themes share the body resource. Fonts and original licenses live under assets/fonts; manual export preset includes licenses/*.txt. Old font study is a proposal snapshot, superseded by the approved runtime application.


## Random raised rocks (2026-10-18, latest)

Stage 1 now uses only rocks: one fixed placement plus Random Rock Count = 4. Edit stage_001/stage.tres > Random Rocks; Terrain Seed 0 randomizes on restart, positive values reproduce a layout. Waves keep the current layout. Party/all enemy spawn footprints are reserved and free cells remain connected. Edit scenes/board/terrain_piece.tscn and its root thickness/shadow/corner exports for raised styling. Other terrain samples are unreferenced. Earlier five-type instructions below are historical.


## Stage 1 terrain samples (2026-10-18)

Edit data/stages/stage_001/stage.tres > Terrain Preview > Terrain, then each placement's Kind, Cell (zero-based), Texture and Blocks Movement. Individual resources are in data/terrain/stage_001. F5 displays the configuration; scene-editor Board > Terrain can also be assigned placements for a local preview. Rock currently blocks movement/links; the other four are visual/passable samples only. See docs/art/terrain_samples/README.md for atlas/provenance. Stage changes clear only terrain-owned obstacles. No APK is generated automatically.


Unit details redesign: edit scenes/ui/unit_details.tscn > Screen/Sheet/Margin/Content. Header/Scenery supplies the separate sanctuary backdrop; Header/Portrait displays Full Body; Header/Identity shows actual identity/level/EXP; Stats contains selectable attribute rows; SkillsScroll lists actions/skills; SkillInfo holds the fixed explanation; Toolbar and Footer supply close controls. Theme/decorations live under assets/ui/themes/details_theme.tres and assets/ui/details. Root Design Size / Screen Margin control viewport fitting. See [Implementation Guide](ui/unit_details_implementation.md). Earlier vertical portrait/stacked-stats layout instructions are superseded.

Current chip colors: Thin Chip Surface > Ally Chip Tint / Ally Chip Edge Tint control ivory allies. Chip Tint / Chip Edge Tint retain dark enemies. Health Gauge > Health Groove Padding / Well / Lip controls the recessed capsule track in Visuals/HealthGroove beneath HealthBar. HP fill remains green for allies and red for enemies. The empty track remains visible as HP decreases. These settings supersede the earlier all-dark chip defaults below.

Thin unit chips (2026-10-16): scenes/units/unit.tscn > Thin Chip Surface controls Chip Tint (translucent slate backing), Chip Edge Tint, Chip Thickness, Chip Rim Opacity, Chip Sheen Opacity, Chip Shadow Size and Chip Shadow Offset. Card Appearance > Contact Shadow Opacity controls shadow strength. Visuals/ChipBase is beneath Portrait; ChipEdge supplies the thin lower lip and ChipSurface supplies an independent polished rim/sheen above the art. Frame Border Width stays 0. These nodes share the portrait's rounded bounds and follow smooth movement, including 2x2 bosses. Earlier transparent-cutout styling below is superseded; full-body/cut-in art is unchanged.

Character art update: current full-body illustrations are assets/art/characters_v2/<unit_key>.png. Select a UnitDefinition and edit Full Body for the skill cut-in; expand Portrait (AtlasTexture) and edit Atlas / Region for the board/inspection crop. Each current portrait shares its character's full-body source. Cut-in editor previews also show Full Body. See [Character Redesign](art/character_redesign/README.md) for the reference-based redesign and all 18 assets; older expansion-art paths below describe the previous version.

Campaign resume (2026-10-16): Battle > Campaign > Resume Campaign defaults to on and starts the first uncleared authored stage at wave 1 from saved clear records. Disable it to use Inspector Stage Number / Start Wave with saved levels. Positive Test Party Level or disabled Progression Enabled bypasses resume. After all authored stages are cleared, startup replays stage 5. This supersedes earlier unconditional stage/wave startup instructions.

Current expansion (2026-10-16): stages 1-5 / 23 waves, saved growth/XP, level-4 full-line link 2, seven ordinary enemies/five bosses, original portrait/full-body art and stage backgrounds are implemented. Player Battle Log is removed; Pause is Options (0) / Help (1). Read [Five-stage Guide](FIVE_STAGE_GUIDE.md) for authoritative rules, Inspector fields, source paths and limits. Earlier one-stage/no-growth/all-None/old-art statements below are historical and superseded. Recruitment/equipment/general owned-copy inventory remain unimplemented.

Language support: Pause > Options switches English, Korean, Traditional Chinese, Spanish and Brazilian Portuguese live. Edit assets/localization/ko.po for Korean translations; preserve English source strings and permanent content keys. LanguageSettings owns only user://preferences.cfg, independently of audio and future gameplay saves. The theme bundles Noto Sans KR as a fallback. See [Localization](LOCALIZATION.md).

Target animation: Battlefield/RangePreview > Target Pulse controls the hollow frame color, 0.8s cycle, min/max scale and width. Range rectangles are retained as targeting data but no translucent cells are drawn. Allied frames are blue; hostile frames red. Resting unit outlines are disabled (Unit > Border Width 0). Frames pause and follow 1x/2x playback.


Latest reference styling: Unit > Portrait Width 80 (82px template); Card Appearance > Corner Radius 6, Border Width 0, Portrait Opacity 1, Portrait Brightness 1.18, Portrait Softness 0.12, Edge Light 0.08. Frame/shadow/HP geometry follows Portrait Width. Role Mark > Mark Shadow Opacity 0.40, Mark Lift 0.5. Enemy Countdown exposes normal/urgent colors; Visuals/TurnBadge is an editable Label without a panel, with font/outline/shadow styling. Earlier values below are historical.


Unit tile appearance: scenes/units/unit.tscn > Card Appearance exposes Border Width (0 means no outline), Portrait Opacity (0.94), Edge Light (0.14), Contact Shadow Opacity (0.24), Corner Radius and Portrait Softness. Role Mark exposes Mark Shadow Opacity (0.65) and Mark Lift (1.25px). Visuals/RoleBadge has no panel fill; MarkShadow is an editable TextureRect beneath Icon. White role silhouettes live in assets/ui/icons/roles/*.svg. Team colors remain on HP bars; active selection/range outlines are independent.

The shared painted background is editable at Background (TextureRect/ShaderMaterial); Board > Landscape Mode switches between a thin scenic grid and legacy stone tiles. Unit cards expose Corner Radius / Portrait Softness, with a separate Shadow node below Portrait. See [Current State](CURRENT_STATE.md#continuous-landscape-and-softer-unit-cards-2026-10-15).


BattleRecorder formats the Pause Battle Log and Copy Battle Log as readable English. Edit `describe()` in `scripts/battle/systems/battle_recorder.gd` for wording. Structured diagnostic text files under user://battle_logs remain available separately.

The status row follows the scaled battlefield top: `Header/Counters` shows Turn then Wave on the left, while `MoveTimer` and `TimerText` sit on the right. BattleLayout controls these positions; top speed/pause controls follow Header independently of TimerText.

Range and link previews are editable at `Battlefield/RangePreview` (`scenes/board/range_preview.tscn`). Cyan/green previews follow current role/pincer/link rules; enemy attacks display red. Battle > Combat Pacing controls slower attack timing. PauseMenu/SpeedButton toggles 1x/2x combat playback without shortening the six-second drag budget. See [Current State](CURRENT_STATE.md#range-previews-and-combat-speed-2026-10-15) for timing and speed boundaries.


Current active link slots unlock cumulatively from Linkers owned by the same Attacker (excluding both Attackers and opposite-side Linkers): 1 -> slot 1; 2 -> slots 1-2; 3+ -> all three. Only direct leaders perform basic actions. See [Combat Design](COMBAT_DESIGN.md#cumulative-link-slot-activation-2026-10-15).


## Role basic actions (2026-10-15)

Role basics are separate from link slots and centered on the acting unit. Existing allies now equip their assigned-Attacker role skill in slot 1; other slots and enemies remain None. Blank new units start with three None slots. Sword/Axe/Bow use physical damage, Fire/Water/Lightning magic damage and Holy nearby healing (no self-heal). Ordinary enemies share these patterns and ratio damage; boss patterns retain fixed damage. See [Combat Design](COMBAT_DESIGN.md#role-basic-actions-2026-10-15) for exact ranges, timing, targeting and tuning limitations. Implemented in `scripts/battle/basic_attack_rules.gd`; tested in `tests/regression/basic_attack_test.gd`.


Open `project.godot`, then double-click `scenes/battle/battle.tscn`. Press **F5** to run the game.

For unit/skill authoring use the enabled **Units & Skills** dock and [Content Library Guide](CONTENT_LIBRARY.md). Select any ally/enemy/boss for Inspector editing. Three named Link Skill slots are required for each non-boss; the library contains selectable external Resources. Save All persists edits after validation. Enemy skill activation is deferred, not implied by storing three slots.

Unused slots can select `None` (`data/skills/none.tres`), including all three slots. None never activates and may repeat without a duplicate-slot error. To change a unit image, select its `.tres` and replace **Presentation > Portrait** with an imported PNG. Square portraits fit best; a sheet needs a private AtlasTexture and Region. Replace the outer Portrait reference to avoid changing shared art. A directly created unit file can be opened without catalog registration.

The project uses Godot's scene instances, resources, and signals. Reusable visual scenes and editable data replace the earlier single-node drawing approach.

Audio routing: assets/audio/battle_bus_layout.tres is the editable project default. Audio/Music uses Music; Audio/HitSound uses SFX. Both send to Master. Options sliders control their separate gain/mute; BattleAudio ensures the assignments after bus creation. Keep players off Master when adding sounds intended for these controls.

## Starting at a specific wave

Open scenes/battle/battle.tscn and select its root Battle node. In Inspector > Campaign set Stage Number and Start Wave, then press F5. Stage Number 1 / Start Wave 5 goes directly to the dragon. Start Wave is one-based and must exist in the selected authored stage; currently only stage 001 with five waves exists. Set Start Wave back to 1 for normal play. Restart Battle returns to this configured entry wave with a fresh party; later wave transitions retain the usual continuous allied positions. Do not edit _restart(false) or reorder/remove authored waves for testing.

## Main scene tree

```text
Battle                         Battle state, input, and turn resolution
├── Background                 Background ColorRect
├── Battlefield                Board position and screen shake
│   ├── Board                  board.tscn instance
│   │   ├── Tiles              48 TextureRect tiles
│   │   └── Telegraph          Boss warnings and obstacles
│   ├── Units
│   │   ├── Party              Six unit.tscn instances
│   │   └── Enemies            Enemy instances and wave spawning
│   ├── Effects                Spawns combat_effect.tscn
│   └── Flash                  Battlefield flash ColorRect
├── BattleHUD                  battle_hud.tscn instance
│   └── Layout
│       ├── Header             Title, counters, and phase labels
│       ├── MoveTimer          Top-right movement ProgressBar
│       ├── TimerText          Top-right remaining seconds
│       ├── Warning            Boss warning Label
│       └── Message            Battle-end message (no bottom controls)
├── SkillCutin                 skill_cutin.tscn instance
│   ├── Panel                  Portrait, name, skill, and link count
│   └── AnimationPlayer        burst animation
├── UnitDetails                unit_details.tscn instance
│   └── Screen/Sheet            Portrait, live stats, skills, and descriptions
├── Systems
│   ├── WaveController          Stage wave spawning and completion
│   └── EnemyAI                Enemy paths, attacks and boss patterns
└── Audio
    └── HitSound               AudioStreamPlayer
```

Edit the original `.tscn` to change every instance of a component. To override children of one instance in the main scene, right-click it and enable **Editable Children**. Scripts reference node names; update their paths if you rename nodes.

## Where to edit

| Change | File or node | Inspector properties |
|---|---|---|
| Character stats, portrait, and skills | Units & Skills → Units, or `data/units/allies/*.tres` / `data/units/enemies/*.tres` | Display Name, Max Hp, Attack, Defense, Magic Attack, Magic Defense, Portrait, Link Skill 1/2/3 |
| Skill conditions and effects | Units & Skills → Skills, or `data/skills/*.tres` | Trigger, Activation Chance, Minimum Participants, caster HP range, Effect, Target, Power, Heal Multiplier, Heal Cap |
| Unit affinity (independent of role icon) | UnitDefinition Resources | Weapon (None/Sword/Axe/Bow), Element (None/Fire/Water/Lightning/Holy) |
| Damage skill affinity | SkillDefinition Resources | Weapon overrides the caster for physical skills (None inherits); Element controls magic skills (None is non-elemental) |
| Equip chain extension | Unit resource → one Link Skill slot | Choose `data/skills/extend_chain.tres`; default party has none |
| Ally starting cell | `battle.tscn` → Battlefield/Units/Party → unit | Grid Position; x is column, y is row, both start at 0 |
| Replace a character | Same unit node | Definition |
| Unit appearance | `scenes/units/unit.tscn` | Portrait Width, Ally Border, Enemy Border; nodes under Visuals |
| Smooth pointer following and swaps | Same Unit root → Movement Feel | Drag Follow Speed (70), Settle Speed (24); higher values respond faster |
| Settle delay before attacking | `battle.tscn` → Battle | Drop Settle Time (0.14 seconds) |
| Health bar and number layout | Same scene → Visuals/HealthBar, HealthValue | Layout and Theme Overrides |
| Ally/enemy HP fill colors | Same Unit root → Card Appearance | Ally Health Color, Enemy Health Color (red); per-instance style copies |
| Battlefield location | `battle.tscn` → Battlefield | Position |
| Grid dimensions and surface | `scenes/board/board.tscn` → Board | Columns, Rows, Cell Size, Tile Texture |
| Warnings and obstacles | Same Board node | Danger Color, Blocked Cells |
| Individual tile tint | Same scene → Tiles/Tile_x_y | Modulate |
| Wave title, enemies, and spawns | `data/stages/stage_001/waves/wave_01.tres` to `wave_05.tres` | Title, Enemies, Positions, Bonus Hp, Bonus Attack |
| Campaign and test stage | `scenes/battle/battle.tscn` → Battle | Campaign and Stage Number |
| Wave order or additions | `data/stages/stage_001/stage.tres` | Waves array; Boss Practice uses the selected stage’s final wave |
| UI layout and font sizes | `scenes/ui/battle_hud.tscn` | Label, Button, HBoxContainer, VBoxContainer properties |
| Shared font and button styling | `assets/ui/themes/battle_theme.tres` | Theme resource |
| Card role and enemy countdown | `data/units/allies/*.tres` / `data/units/enemies/*.tres` | Role (Sword/Axe/Bow/Fire/Water/Lightning/Holy only), Action Interval |
| Portrait corner radius | `scenes/units/unit.tscn` → Unit → Card Appearance | Corner Radius |
| Portrait battlefield layout | `scenes/battle/battle.tscn` → BattleLayout | Screen Margin, Header Height, Vertical Alignment |
| Unit information layout | `scenes/ui/unit_details.tscn` | Header, Stats, SkillsScroll, SkillInfo, and Footer nodes |
| Skill list appearance | `scenes/ui/skill_row.tscn` | Button font, size, and theme overrides |
| Inspection gesture | `battle.tscn` → Battle → Unit Inspection | Inspect Hold Time (0.5 seconds), Inspect Motion Tolerance (12 pixels) |
| Cut-in artwork and text | Unit and skill resources | Unit Portrait, Display Name, Accent; skill Display Name |
| Cut-in layout | `scenes/effects/skill_cutin.tscn` → Panel and children | Layout |
| Cut-in timing | Same scene → AnimationPlayer | Keys and length of the burst animation |
| Cut-in speed and toggles | SkillCutin / Battle root | Playback Speed, Enabled / Cutins Enabled |
| Damage numbers and fire | `scenes/effects/combat_effect.tscn` | DamageNumber font and Fire CPUParticles2D settings |
| Impact effects | Same effect scene root | Ring Radius, Spark Count |
| Shake and flash | `battle.tscn` → Battlefield/Effects | Shake Strength, Flash Duration |
| Hit audio | `battle.tscn` → Audio/HitSound | Stream; an empty stream uses the default synthesized sound |
| Movement time and wave recovery | `battle.tscn` → Battle | Move Time, Wave Healing |

Use **Grid Position** instead of manually moving a unit's Transform. Grid coordinates control its position. When resizing the board, also keep ally and enemy placements within bounds and adjust the HUD separately.

During a drag, the selected card follows the exact pointer position and preserves the original grab offset. Grid occupancy updates along the pointer's actual line, including diagonals. Two blocked flanks prevent diagonal corner cutting. Other allies ease into their swapped cells. Releasing the card settles it at the cell center before attacks begin. An active drag captures releases over UI, and only the initiating finger controls a touch drag. Movement does not leave a path trail.

Allied Unit Id values must be unique; the current party uses 0–5. Enemy IDs start at 100. A wave's Enemies and Positions arrays should have equal lengths.

Grid Position applies when starting a new game or Boss Practice. Wave transitions preserve allied combat positions. Enemy Positions are preferred spawns: if occupied, only the arriving enemy moves to the nearest free location. Distance ties prefer the upper row and then the leftmost column. All four cells of a 2×2 boss must be free.

## Inspecting units in battle

Hold an ally or enemy on the board for 0.5 seconds without moving to open its information sheet. This follows Terra Battle's hold-to-inspect interaction. Moving the pointer cancels inspection and starts the existing continuous drag immediately; there is no delay before dragging.

On PC, right-click a board unit for the same sheet. The former bottom party portrait strip is removed. The inspection API still supports knocked-out allies for future roster screens. Select a skill in the sheet to read its real effect, activation condition, probability, target scope, and power or healing cap. Enemies show their current attack values, and bosses list their flame and meteor rules.

The sheet uses runtime HP and stats, including wave bonuses. It does not move units, consume a turn, run down the movement timer, or replace undo history. Inspection is unavailable while attacks are resolving or after a drag has changed cells. Use **Back to Battle** or **Esc** to close it.

The UI shows the stats and skills currently implemented by this project; it does not invent level, job, rank, or progression values. When manually editing a unit resource, keep its `script = ExtResource(...)` property before custom properties in the `[resource]` section so Godot loads the configured stats.

## Chain rules and skills

Current player damage uses `attack × 100 / (100 + defense) × power × variance × affinity`, not the historical Terra Battle exponent formula. Use ATK/DEF for physical hits and MATK/MDEF for magic damage skills. Role basics select physical, elemental magic or Holy healing as described above. `CombatRules.DEFENSE_SCALE` controls the shared constant. Ordinary enemies have HP 160 with no stage-one wave HP bonus; the boss has HP 240 and DEF/MDEF 48. See COMBAT_DESIGN.md for the four-pincer neutral reference and variance limitations. Level one is a base-stat assumption; leveling is not implemented. Ordinary enemy basics use the same ratio and defense channels; boss patterns retain fixed base damage.

Sword > Axe > Bow > Sword and Lightning > Water > Fire > Lightning. Each arrow points to the weaker defender type. Advantage x1.5, disadvantage x0.5, same/untyped/Holy x1.0. Healing is unaffected. Physical and elemental bonuses do not stack. Edit UnitDefinition's Weapon/Element for target classifications, rather than relying on its Role. SkillDefinition's Weapon overrides physical skill type; None inherits the caster. Magical skills always use their own Element, including None. Physical basic affinity comes from the role weapon; magical basic affinity comes from the role element. The current Sentinel uses Axe for both Role and Weapon; it is no longer neutral. The boss uses Fire for Role and Element.

A pincer surrounds one enemy or an uninterrupted line of enemies. Corner pincers use the two accessible sides. The two direct pincer leaders anchor the base chain.

Aligned allies can join across empty cells. Enemy footprints and Blocked Cells stop the line. Base chains do not turn corners or directly connect diagonals. A participant belongs to one side and is counted once per pincer.

**Extend Chain** is an Equip skill. Its side can use the holder and subsequent participants as new linking points. Earlier participants are not retroactively expanded, and participants already assigned to the other leader are not reassigned.

**Trigger** controls eligibility: Pincer requires a direct leader; Chain works for leaders and linked allies; Equip is passive. **Activation Chance** is 0–100%.

Healing **Target** values distinguish Chain participants, All living teammates, and Self. Offensive skills support Pincer, Pincer Area, Pincer Row, Pincer Column, and All targets.

Physical damage uses Attack/Defense; magic uses Magic Attack/Magic Defense. Healing uses Magic Attack × Heal Multiplier, a random factor, and Heal Cap. Character stats are original project data.

Chain lines appear during attacks. Dragging leaves no path trail. Cut-ins play only for skills that activate.

## Previewing a cut-in

Open `skill_cutin.tscn`, select AnimationPlayer, choose **burst**, and play it to inspect entry, flash, and exit. Preview Definition selects the character. Unit Skill Name is used for this standalone preview; gameplay shows the activated skill's Display Name.

At Playback Speed 1, the default cut-in lasts 1.4 seconds: 0.12 seconds to enter, 1.10 seconds holding the portrait still for reading, and 0.18 seconds to exit. The opening flash fades within 0.10 seconds. Edit the burst keys or Playback Speed to adjust the timing.

The cut-in layer is hidden in the main scene while editing so it does not cover the battlefield. Gameplay enables it when needed. Portrait resources can use separate full-body or transparent artwork.

## Script responsibilities

`scripts/battle/battle_controller.gd` manages battle state, input and turn orchestration. `Systems/WaveController` handles spawning and wave completion; `Systems/EnemyAI` handles enemy paths, attacks and boss patterns. `scripts/battle/link_rules.gd`, `pincer_rules.gd`, and `combat_rules.gd` handle chain geometry, pincers, and skill rules.

Board handles tiles and warnings; UnitView displays units; BattleHUD shows state and emits button signals; Effects handles hits and particles; SkillCutin controls AnimationPlayer. Visual nodes do not modify battle state. Runtime health and positions are stored separately from source `.tres` definitions.

UnitDetails is a separate CanvasLayer with a scrollable list of reusable SkillRow instances. It receives a snapshot of live unit data and displays it without changing the battle model. Skill descriptions are generated from the same SkillDefinition resources used during combat.

Reference: [Godot scene organization](https://docs.godotengine.org/en/stable/tutorials/best_practices/scene_organization.html).

## Project structure and campaign content

Read [Architecture](ARCHITECTURE.md) before adding roster, equipment, levels or saves. There is one reusable battle scene. CampaignDefinition lists StageDefinition resources; each stage owns an ordered WaveDefinition list. The planned count is 30; only stage 001 is authored. Battle exposes Campaign and Stage Number in the Inspector. Do not edit the runtime `waves` property or duplicate the battle scene for each new stage.

The original five waves are in `data/stages/stage_001/waves/`. Unit definitions are grouped into `data/units/allies/` and `data/units/enemies/`. Shared art, UI theme and icons are under `assets/art/` and `assets/ui/`. Tests and docs are intentionally hidden from the Godot FileSystem dock using `.gdignore`; open them with a text editor. Generated preview images are in `docs/previews/`.

Keep Unit Key, Skill Key, Wave Key, Stage Key and Campaign Key stable. Display names may change independently. The initial party still uses the six editable Unit instances in Battle; a future owned roster will feed those deployed slots rather than add every owned unit to the battle scene. No equipment or level UI is implemented yet.

## Current mobile battle UI

BattleLayout is an editable scene node. It scales the complete Battlefield together, preserving logical grid coordinates, effects, pointer conversion and drag smoothing. The reference viewport is 720×1280; taller displays expand the available area. Android top/bottom safe insets are accounted for, but real-device verification remains necessary.

The movement gauge and seconds sit in the upper right. The gauge remains full before moving, counts down under the existing first-cell-move rule, and shows WAIT during enemy resolution. The bottom party list and action buttons are removed. Unit inspection remains available through a board hold or PC right click. Restart is in the Pause menu; undo and boss practice remain controller/development entry points.

Role icons are small vector assets under `assets/ui/icons/roles/`. Only seven supported Role values appear in UnitDefinition's Inspector: Sword, Axe, Bow, Fire, Water, Lightning and Holy. Current assignments are Kain/Sword, Lena/Axe, Sera/Holy, Lucian/Fire, Erin/Bow, Garr/Water, soldier/Sword, sentinel/Axe and Argon/Fire. This does not add level/job progression. The Axe/Bow SVGs have bold silhouettes; the other five approved marks are unchanged.

Enemy action counters live in the battle model, not shared Resources. Every enemy phase decrements them; units act at zero and reset to their configured interval. Enemies do not perform pincer/link attacks. Ordinary wave spawns use intervals 2-4; the existing boss keeps interval 1. Countdown 0 may be visible during the actual action. Undo restores positions, HP, RNG and countdowns.

`Visuals/RoleBadge` and `Visuals/TurnBadge` are editable nodes in unit.tscn. `Card Appearance > Corner Radius` controls the border and portrait mask. The shader handles AtlasTexture UV regions and preserves the full artwork within the rounded edge. The enlarged board scales the existing portrait and all effects together.


Health bar styling: edit `scenes/units/unit.tscn` → Visuals/HealthBar. Current offsets are Left 11, Top 69, Right 71, Bottom 73 in the Unit's 82-pixel reference space. This creates a short 60×4 capsule inside the rounded card, keeping the bottom corners visible. Background/fill round their ends through Theme Overrides. Actual HP values remain controlled by the battle model.

## Current party and seven supported roles

Allied roles are Kain/Sword, Lena/Axe, Erin/Bow, Lucian/Fire, Garr/Water and Sera/Holy. Lightning is supported but does not add a seventh deployed ally. Retained role numbers are Sword=0, Axe=7, Bow=1, Fire=8, Water=9, Lightning=10, Holy=11. Retired numeric values are not exposed or rendered. Existing resource migrations changed Sera 3->11, Sentinel 2->7 and boss 6->8 while preserving unit names, UIDs and permanent keys. Use role_label() or the icon dictionary instead of indexing an array with a sparse role number.

The affinity legend is an editable scene at `scenes/ui/affinity_legend.tscn`, instanced under `PauseMenu/Overlay/Panel/Margin/Body/Tabs/Help/Content/AffinityLegend`. Key explains arrows and multipliers; Weapons/Elements contain named icon/label sequences and repeated starting types. Help is scrollable and pauses battle. Edit instruction Labels in `scenes/ui/pause_menu.tscn`. BattleLayout uses Header Height 176 and no longer reserves space for the removed phase/legend block.

Current skills include Axe Cleave, Flame Burst, Water Pulse and the existing sword/bow/healing skills. SkillDefinition Element controls spell affinity and hit colors; Weapon controls physical skill affinity. The top-right icon legend marks the completed weapon and element cycles, with Holy separately neutral. The six new portraits use `assets/art/characters/party_roles_v2.png` and 512×512 AtlasTexture regions; generated art details are in `docs/art/party_roles_v2_prompt.md`.

## Pause and combat diagnostics

- `scenes/ui/pause_menu.tscn`: editable pause button, modal panel, Battle Log / Audio tabs, sliders and Resume/Restart controls. CanvasLayer processes while paused. Battle callbacks and SceneTreeTimers remain pausable.
- `Battle/Audio`: Music and HitSound players. Music uses the Music bus; HitSound uses SFX. Initial volume exports are on Audio; saved user settings override them. Zero volume mutes. Music continues during pause, combat sounds freeze.
- `Systems/BattleRecorder`: appends session text to `user://battle_logs/`, independent of the deterministic per-resolution `combat_log` test API. Undo writes a rollback marker rather than deleting historical evidence.
- Enemy UnitDefinition → Action Interval accepts 1-99. WaveDefinition → Action Intervals overrides each corresponding spawn; zero/omitted entries inherit the unit definition. Current ordinary waves start 2, 3, 4 in repeating order. These values are also the repeat intervals.
- CombatEffect → Number Lift / Number Pop tune floating feedback. DamageNumber is a real Label with editable font, outline and color. EffectsLayer alternates offsets for consecutive hits.
- Keyboard Esc and the upper-right pause button open the same menu. Active drags are rolled back, not committed. Restart is unavailable while resolving a paused attack, preventing abandoned coroutines.


## Installed audio trial (2026-10-17)

Audio/Music now points to assets/audio/bgm/glassbound_march.wav with forward loop import. Old music is retained. Audio/Effects contains 12 named editable AudioStreamPlayer nodes; change Stream, Volume dB or Max Polyphony there. Music and effects use separate existing buses/sliders. Audio > Effect Cooldown limits rapid same-effect hits (0.09 seconds). Combat players pause; UI players continue. Sound selection uses weapon/element metadata; gameplay RNG is not used. Headless tests inspect event requests without playback; audio_assets_test and audio_routing_test also support graphic runs that verify actual output.


## Direct touch response (2026-10-17)

Unit > Movement Feel > Direct Drag Tracking defaults on: a held card moves on the input event, without exponential follow delay. Disable it for the former eased feel; Drag Follow Speed then applies. Settle Speed still controls displaced/resting movement. Android speed touches are handled in PauseMenu._input, with shared toggle deduplication. wait_for_battle uses live speed and pauses; combat interpolation scales during resolution only. Do not replace raw native touch handling with mouse-only GUI assumptions.


## Recessed time gauge (2026-10-17)

BattleHUD/Layout/TimerGroove and TimerDial are ColorRects using the shared health_groove.gdshader through separate local ShaderMaterials. Edit well/lip colors in their materials. MoveTimer remains the actual ProgressBar; TimerText is centered in the left dial. BattleLayout places/resizes all four nodes above the board and updates the groove-size uniform. BattleHUD.update_state formats whole-second text and continuous fill; actual move_time is unchanged. Earlier right-side decimal timer instructions are superseded.

## Teaching enemy Inspector controls

Open data/units/enemies/new_roster/*.tres. Enemy Tactics / Enemy Technique selects Basic, Charge, Split, Marked Fire or Directional; Basic Shape selects Cross/Vertical/Horizontal. Allied basic geometry ignores these enemy-only settings. Action Interval is the enemy-phase cooldown (wave Action Intervals may override it). Charge min/max can now be 1-4. Split uses Summon Groups, matching Summon Group Counts, positive Summon Interval (counted in own actions) and Summon Cap. Current Budding interval 3 and summon interval 1 mean one blue every three phases. Marked Fire uses Burn Duration/Ratio; its spell guarantees Burn. Directional strikes use Stun Chance/Duration. Three None link slots stay independently editable and inactive for enemies.

To test the lessons, select Battle's existing stage/start-wave Inspector fields: 1/2 charge, 1/3 budding, 1/4 mixed; 2/1 vertical, 2/2 horizontal, 2/3 fire, 2/4 mixed. Resume Campaign must be disabled for forced starts. Stage/wave keys and existing saves are preserved.

## Stages 3-5 action authoring

Read FIVE_STAGE_COMBAT.md before changing an encounter. In data/units/enemies/campaign open Encounter Actions; each entry is a real EncounterAction Resource under data/encounter_actions. First Phase/Repeat Phases refer to enemy phases since this unit spawned (not global turns and not Action Interval). Current authored-action units use only those schedules; no implicit basic action occurs between casts. Preview countdown is derived from the next due action. Modify target count, power, lane axis, burn/heal ratios, summoned definition/cap or reposition steps directly. Keep all boss mechanics on earlier visible ordinary teachers.

Stage 3 boss test: Stage Number=3 / Start Wave=4. Stage 4 boss: 4/4. Stage 5 boss: 5/5. Resume Campaign=false forces those starts; positive Test Party Level prevents XP awards and bypasses saved party levels. To test saved growth/Next Stage, restore Test Party Level=0 and enable progression in an isolated validation user-data directory. Existing saves keep their clear flags; use Inspector starts to revisit replaced bosses.


## Title, tutorial and story authoring (2026-10-19)

F5 opens scenes/flow/title_screen.tscn. New Game resets saved XP/clears only after its player confirmation; Continue keeps them. The Tutorial menu entry is a level-one practice sandbox and leaves the campaign save unchanged. Language switches immediately. Pause -> Title Screen exits to the menu. F6 on Battle keeps the existing Inspector test workflow: Resume Campaign=false, Stage Number=0 for guided tutorial or 1-5 for combat; Start Wave is one-based. Positive Test Party Level disables rewards and replaces saved levels for that test.

CampaignDefinition.tutorial_stage points to data/stages/stage_000/stage.tres. Lessons are WaveDefinitions with Tutorial Title/Text/Unit ID/Goal. The real TutorialDirector checks actual movement and production pincer/link damage. Its starter checkpoints are authored for IDs 0/1/5 (Kain/Lena/Garr); adjust the director if changing the tutorial party. It has no enemy phase, XP or numbered-stage clear reward. The 20-second timer is tutorial-specific. TutorialOverlay is a normal editable UI scene; TutorialMarkers draws the fixed destination only, never a movement trail.

StageDefinition -> Campaign Flow -> Story Pages is an exported multiline string array. Edit English text there and its exact Korean entries in assets/localization/ko.po together. Background comes from that same StageDefinition. StoryScreen uses real editable Chapter/Title/Text/Page/Next controls; pages wait for player input. The last page launches the following authored stage; stage 5 returns to title. Direct Battle F6 does not route tests into story scenes. A page cursor is not persisted across closing the game.

StageDefinition.scale_to_party controls the enemy level floor at wave spawn. It uses the higher of authored level, definition base level and median living party level. Existing spawned models do not rescale on a later party level-up. WaveDefinition.hp_multiplier applies before additive Bonus HP. Crowded waves 3/3, 4/3 and 5/4 use 0.80/0.65/0.55 and per-spawn Action Intervals to keep individual guards manageable. Shared UnitDefinitions are never edited at runtime.

EncounterAction -> Spawn Pattern selects Random, Row, Column or Flanks. Available cells are cached in the warning intent. Formations fill nearby available cells if a complete straight line is blocked. The existing Summon Cap applies, with an additional total ceiling of twelve living enemies including bosses. Teachers retain simple summons; later kings combine already taught actions. Do not add a boss-only surprise mechanic.

Enemy UnitDetails uses enemy_details_theme.tres and the active stage background, while allies keep details_theme.tres and the sanctuary. Empty enemy slots remain editable in the unit Resource but are hidden from player inspection. Garr's source is characters_v3/garr_human.png; edit the AtlasTexture Portrait region in data/units/allies/guard.tres to reframe the icon. Keep the stable key guard.


## Mobile New Game modal

TitleScreen/Confirm is an ordinary Control overlay, not an OS ConfirmationDialog. Edit Confirm/Center/Panel/Body Title, Message, Start and Cancel in the scene. Panel width adapts to the viewport; Message wraps. Buttons have a 96-unit minimum height at the 720-unit design width. Keep the modal above Margin so it captures touches before the menu. The title script connects Start/Cancel and Escape; no reset occurs on opening or cancellation.


## Link-2 attack stat selection

In a SkillDefinition Resource, Pincer Modifiers -> Attack Stat selects Physical (ATK only) or Magical (MATK only). Attack Bonus is the fractional increase. Sword/Axe link 2 use Physical 0.10, Bow uses Physical 0.05, Mage uses Magical 0.05. This affects only that caster during the current pincer, including its matching basic and link damage; no other attack channel or participant is boosted. Holy link 2 remains regeneration conversion.


## Campaign combat speed and view validation

Menu-launched campaign battles retain the selected 1x/2x/3x speed across story/stage scenes. Direct F6 Battle starts keep Inspector defaults. UnitView caches validated definition fields at runtime; reassign Definition or call _apply_definition when deliberately replacing presentation data. Editor instances continue live schema validation for partial reload safety.


## Continue loading UI

Edit scenes/flow/loading_overlay.tscn to change the loading panel, text, progress bar or error-return button. GameSession instantiates it above all screens. The bar represents the currently loading resource phase; initial disk loading still takes time. Battle resources are retained during the application session for fast reentry. Runtime script additions should also be included in GameSession.BATTLE_SCRIPT_PATHS to compile them on the main thread before worker resource loads. All normal menu campaign entries share this path; direct Inspector Battle testing remains available.


## Large painted texture imports (2026-10-20)

Existing large gameplay PNGs use Import > Compress > Mode = VRAM Compressed. Keep mipmaps enabled where already authored, the original dimensions (Size Limit=0), and alpha; portraits remain editable AtlasTexture regions. Small symbols/fonts remain unchanged. Project Settings already enables ETC2/ASTC imports for Android; desktop S3TC and mobile ETC2 files are regenerated on import. Preserve the PNG .import settings and resource UIDs when moving the project. GPU compression changes pixels slightly; inspect the actual board/cut-in/detail scale before accepting new art. For a visibly damaged image, choose Lossless for that individual asset and remeasure memory rather than blindly changing every asset. See docs/simulation/texture_import_changes.json for the exact previous settings and changed list. The .godot imported intermediates need not be treated as original source art.


## Pause menu styling

Edit assets/ui/themes/pause_theme.tres for pause-only Button/OptionButton/TabBar/PopupMenu typography and button border/padding states. Pause actions and the language selector are 80 units high with 28-unit labels; scene overrides are in scenes/ui/pause_menu.tscn. The language popup receives matching font/row spacing in pause_menu.gd because it is a separate popup window. Keep translated controls inside the panel padding when changing these values.


## Hit feedback

See COMBAT_FEEDBACK.md for numeric font, per-weapon/element contact shapes, UnitView Hit Feedback exports and the three-variant AudioStreamRandomizer resources under assets/audio/combat_v2. Keep numeric notices separate from translated status text; damage presentation must not modify combat stats or grid positions.


## Protagonist art direction (2026-10-20)

See docs/art/HERO_PARTY_STYLE_20261020.md for the current six-species/sex/role assignment and practical costume direction. Approved base illustrations are assets/art/party_20261020/*.png, assigned in data/units/allies/{kain,lena,erin,guard,sera,lucian}.tres. Edit Portrait > Region for the board crop and Full Body for inspection/cut-ins, keeping both on the same character. Garr retains permanent key guard. Ornate variants in docs/art/hero_party_ornate_20261020 are future upgrade candidates only; upgrade conditions/evolution are not implemented. Preserve keys, roles/stats and saved state. The comparison sheet is docs/previews/hero-party-20261020.png.

Approved active poses (2026-10-20): Kain and Erin retain the same full-body file paths/UIDs, with new editable portrait regions in their ally .tres Resources. Old standing sources are docs/art/party_base_previous_20261020; current source/prompt records are docs/art/pose_studies_20261020/manifest.json. Other four base poses are unchanged.


## Grouped link cut summaries (2026-10-20)

Battle > Presentation > AttackerLinkCuts exposes Summary Rows (1..3, default 3), Portrait Size (220x440) and text offset. Identical source skill names are grouped as Skill ×N; caster names are omitted. N is the number of planned activations, not a damage multiplier. Different groups use pages of at most three; the active skill switches to its containing page. Owner heading shows page position when needed. No 9px shrink or text/art overlap; skill font is 18. These display changes never combine or remove actual combat activations.

All six active protagonist poses are integrated. Sources/prompts/hashes: docs/art/pose_studies_20261020/manifest.json; prior standing art: docs/art/party_base_previous_20261020. Preserve active paths/import UIDs and adjust each ally Portrait > Region to crop faces. Garr's permanent Resource/key remains guard.

Healer rename (2026-10-20): displayed English name Walter, Korean 발터. Permanent unit_key, Resource filename and art basename remain sera for save/content compatibility. Edit Display Name rather than changing permanent keys. Historical art prompts retain the former name for provenance.


Piano BGM: TitleScreen > Music uses Forget Me Not; Battle > Audio > Music uses Pursuit. Both imported compressed streams loop; title honors the same saved Music volume/mute. Edit Stream in Inspector. Sources/CC0 notices: assets/audio/piano/SOURCES-CC0.txt; details: docs/PIANO_BGM.md.


Current BGM supersedes Pursuit: Battle > Audio > Music = Mystical Piano; Audio > Boss Music = Final Stand piano version. MusicDirector autoload scene owns actual playback and exported Fade Out Seconds (0.65) / Fade In Seconds (0.9). Local Music nodes are editable assignments, not additional players. Same-track waves continue without restart; boss, title/story and undo transitions fade automatically. See docs/PIANO_BGM.md.


Latest ordinary BGM: Battle > Audio > Music now uses in_this_moment.mp3 (Scott Buckley, In This Moment). CC-BY-4.0 attribution is REQUIRED and provided in Pause > Help and the exported ScottBuckley-CC-BY-4.0.txt notice. Do not remove credits while this track is used. Title/story/boss and persistent fades are unchanged. Mystical Piano is now unassigned.


Current user setting: Battle > Audio > Battle Music Enabled is FALSE. Ordinary/tutorial/boss battles play effects only; entering combat fades previous title/story music to silence. Do not re-enable until the user selects new music. Retained music files/assignments are review candidates, not active combat content.


Android export setup repaired (2026-10-20): read docs/ANDROID_EXPORT_SETUP.md. Exact 4.7.2 templates, JDK17 and SDK build/platform tools are installed and configured on this PC. Restart Godot before exporting. Default output is builds/Tarra Chronicle.apk; verified debug output is builds/TarraChronicle-debug.apk. These are debug tests, not store releases or device validation.


Fire screen prototype (2026-10-21): select Battle > FireScreenEffect to edit Enabled, Duration (0.85), Contact Time (0.48) and Coverage (0.75). Scene: scenes/effects/fire_screen_effect.tscn; material/shader: assets/shaders/fire_screen.gdshader; original texture assets/art/effects/fire_engulf_v1.png. It plays once per player resolution for Fire magic links, not basics/buffs/Burn. Playback respects pause and live combat speed; damage formulas are unchanged. Disable Enabled to compare against original presentation. Preview docs/previews/fire-screen-demo.mp4 is silent; Android device evaluation remains outstanding.


## 2026-10-21: Local Fire Link 1 (current)
Battlefield/Effects exposes Link Flames Enabled and Link Flame Duration (0.6 combat seconds). Fire role_mage_1 covers the attacker-centered clipped 3x3 with local flames. FireScreenEffect is disabled and disconnected from automatic links; retain it only as a future Link 3 candidate. Older full-screen setup notes are historical.


## Local Fire01 animation (current)
The CombatEffect scene exposes Local Link Fire: Link Flame Texture, Opacity (0.72), Size (0.95 cells). Battlefield/Effects still controls duration (0.6 combat seconds) and enable. The shared assets/ui/themes/local_fire.tres material exposes Alpha Curve (0.45) for faint-wisp visibility. Source sheet is 8x4, 128x256 per frame; use that layout when replacing it. Attribution/source record: assets/art/effects/soluna/SOURCE-CC0.txt. Previous polygon flame notes are superseded.


Local Fire width: open scenes/effects/combat_effect.tscn, select CombatEffect, Local Link Fire > Link Flame Width. Default 1.6 widens horizontally by 60%; Link Flame Size controls height and overall baseline size. Opacity remains separate.


## Water, lightning and healing Link presentation (current)
Open scenes/effects/combat_effect.tscn > CombatEffect > Local Link Magic for Water/Lightning/Holy Animation (editable SpriteFrames under data/effects), Link Magic Opacity (0.75), Size (0.95). Battlefield/Effects controls Link Magic Enabled and Duration (0.6). Fire retains its separate width/opacity controls. Attack magic visual cells skip both attacker footprints; damage area is unchanged. Healing uses the authored area without that exclusion. The large screen candidate remains disabled. Sources/licenses: docs/art/link_magic_20261021_manifest.json.


## Linked weapon presentation
CombatEffect > Local Link Weapons exposes Sword/Axe/Bow SpriteFrames, Opacity (0.85), Size (0.95). Battlefield/Effects > Link Weapons Enabled and Duration (0.55). Existing authored damage areas and current-pincer bonuses are unchanged. Status mark UI is only proposed in STATUS_MARK_PROPOSAL.md.


Weapon silhouette revision: CombatEffect > Local Link Weapons now exposes Sword Texture, Axe Texture and Arrow Texture, plus existing Opacity and Size. Source SVGs: assets/art/effects/weapons/. Prior Cethiel animation entries are historical; the current effect displays actual weapons.


## Colored unit status marks (implemented)
Open scenes/units/unit.tscn > Visuals/StatusMarks. Mark Size defaults20px, Cycle Seconds1.1, Minimum Opacity0.55. Position follows the HP groove right edge, above it, and stays the same apparent size across footprints. Colors/shapes are editable SVGs under assets/ui/icons/status. Multiple distinct active conditions rotate in one slot; identical effects share a mark. Incoming control warnings remain separate. Combat bonuses, durations and saves are unchanged. Colored overview: docs/previews/status-marks-v2.png; actual scene sample: status-marks-live.mp4.


## Allied stats and independent growth (2026-10-21)
Open data/units/allies/*.tres. Base HP, Attack, Defense, Magic Attack, Magic Defense are explicit. Growth > Individual Stat Growth=true enables four per-channel rates; HP Growth remains separate. Enemy definitions retain shared legacy Offense/Defense Growth when the flag is false. Values are base-relative per level, rounded, not compounded. Saved XP does not reset; stats recalculate at the earned level. Tables and simulation evidence: ALLY_STAT_GROWTH.md.


## Random wave arrival patterns
Open data/stages/stage_00N/waves/wave_XX.tres > Random Spawn Patterns. Check Corners/Left Flank/Right Flank/Top and Bottom/Surround Allies; checked patterns are sampled each wave. All23 combat waves enable all five; tutorial stays zero. Uncheck all to use Positions exactly with the existing occupied-cell fallback. Surround uses current living allies, and no pattern moves allies. Details: WAVE_FORMATIONS.md.



Localization expansion (2026-10-21): edit assets/localization/{ko,zh_TW,es,pt_BR}.po with unchanged English msgid keys. Indexed authoring data and offline rebuild instructions are in LOCALIZATION.md. Update all catalogs when adding stage/story/skill text; the source-key snapshot deliberately rejects unreviewed additions.


Difficulty tuning (2026-10-21): WaveDefinition now exports Offense Multiplier for both post-growth ATK and MATK of authored arrivals, alongside HP Multiplier. The 23 numbered encounters are harder; tutorial remains unchanged. Summon stats use their existing system. See DIFFICULTY_TUNING.md for values, scope and simulation limits.


## 2026-10-21: Camp and gold economy (current)

New Game/Continue enter the new editable camp; cleared-stage stories return there. Six-party inspection, selected-unit XP training, unit-specific link-fragment purchases, repeat-stage selection and persistent gold are connected. New games earn gold rather than direct kill XP; old XP/skills are preserved on migration. Read CAMP_SCREEN.md for actual flow, editable scenes/shop Resource, save compatibility, validation and unresolved economy balance. Earlier direct-XP flow/simulation statements are historical. No APK/device verification.


Basic action update (2026-10-21): offensive allied Attackers hit the whole enclosed enemy group; Cleric participants (Attacker or Linker) instead heal cardinal1 around themselves immediately, with no self-heal or enemy damage. Learned link skills retain their own areas and Link2 regeneration applies to link healing only. No stat/price/reward changes. Latest tests and economy simulation caveats: PROJECT_HANDOFF.md.


Camp pricing (2026-10-22): data/campaigns/camp_shop.tres now exposes Training Cost Per Level (25), Fragment Cost Per Level (0.10), Fragment Cost Per Owned (0.50) besides base100/120/180. Main cards say Buy with Gold; confirmations show current selected-unit prices. CAMP_SCREEN.md documents formulas, save-derived pricing and checks. Previous fixed-price claims are superseded.
