# Units & Skills Authoring

Current expansion (2026-10-16): stages 1-5 / 23 waves, saved growth/XP, level-4 full-line link 2, seven ordinary enemies/five bosses, original portrait/full-body art and stage backgrounds are implemented. Player Battle Log is removed; Pause is Options (0) / Help (1). Read [Five-stage Guide](FIVE_STAGE_GUIDE.md) for authoritative rules, Inspector fields, source paths and limits. Earlier one-stage/no-growth/all-None/old-art statements below are historical and superseded. Recruitment/equipment/general owned-copy inventory remain unimplemented.

## Link counts are per Attacker (2026-10-15)

User-confirmed correction: count only unique Linkers assigned to the casting unit's Attacker in this pincer. Exclude both Attackers and the opposite side. An Attacker uses its own count; a Linker uses its owning Attacker's count. Cumulative active slots remain 1 -> slot 1, 2 -> slots 1+2, 3+ -> all three. A side with zero Linkers unlocks no active slot even if the opposite side has several. Popup labels use this same count, never total pincer participants. Existing skill Minimum Participants still counts the entire pincer as its separately editable condition; target areas and Chain/All targets retain their existing meanings.

The user's example is Lucian(1,1), enemy(2,1), Garr(3,1), Kain(1,3), Lena(3,5), Erin(3,6), Sera(0,7). Garr's side has Lena+Erin: 2 LINK, slots 1+2; Lucian's side has Kain: 1 LINK, slot 1. Sera is disconnected. The former 5 LINK included both Attackers and both sides' Linkers, and the former gate incorrectly used the combined 3 Linkers. Both have been corrected. LinkRules ownership and blocker/extension behavior are preserved.


## Assigned Attacker link skill 1 (2026-10-15)

Existing skill keys, UIDs and names are preserved; these seven Resources now define ally-only slot-1 effects centered on the casting unit's assigned Attacker from LinkRules.owners. An Attacker casting its own skill uses its own location. A Linker uses its owning Attacker's location, not the Linker's position or both Attackers. Damage/healing use the skill caster's own ATK/MATK. Shared stat definitions remain immutable.

| Role | Existing name / file | New effect |
|---|---|---|
| Sword | Flash Slash / sword.tres | Physical, up/down 2 cells each from assigned Attacker |
| Axe | Axe Cleave / axe.tres | Physical, left/right 2 each |
| Bow | Wind Arrow / bow.tres | Physical, four cardinal directions 1 each |
| Fire | Flame Burst / fire.tres | Fire magic, up/down 2 each |
| Water | Water Pulse / water.tres | Water magic, left/right 2 each |
| Lightning | Thunderbolt / lightning.tres | Lightning magic, four directions 1 each |
| Holy | Healing Prayer / heal_chain.tres | Heal assigned Attacker itself + four directions 1 each, plus a separate caster-centered four-direction 1-cell healing zone |

The user explicitly corrected overlap: both Holy zones apply independently. A recipient in both receives two healing events, each capped by missing HP. Different casters' effects also stack separately. Each target (including a 2x2 boss) is affected once per zone, regardless of occupied-cell intersections. The caster-center cell is not automatically included by the added cross, but may be included if it lies in the Attacker zone. No revival was added.

Current tuning: Chain trigger, 100% chance, minimum 3 total participants (two Attackers plus at least one Linker), power 1.0; Holy heal multiplier 1.0 and existing cap 700. These remain Inspector-editable. Ordinary skill damage uses +/-10% variance and the corresponding ratio/affinity; skill healing retains the existing +/-25% variance. This initial power/heal coefficient is a tuning choice, not a finalized encounter rebalance. Slot gates remain cumulative and slots 2/3 remain None. Ally-only activation is guarded even if these Resources are manually assigned to an enemy. Enemy loadouts, AI and boss patterns were not changed.

Assigned slot 1 on the six existing allies: Kain/Flash Slash, Lena/Axe Cleave, Erin/Wind Arrow, Lucian/Flame Burst, Garr/Water Pulse, Sera/Healing Prayer. Thunderbolt is ready in the library; no Lightning ally or seventh party member was invented. Blank new units still start with None slots; direct Inspector role edits do not auto-replace authored loadouts.

New appended Target.LINKED_ATTACKER preserves old enum IDs. The Linked Attacker Area Inspector group exposes Area Pattern, Area Reach, Include Attacker, Add Caster Cross, Caster Cross Reach and Allies Only. These fields are validated and saved as Resources. Action-time highlights show actual skill cells, and inspection explains the source, range, stats and overlap. Basic attack rules and Linker-only participation are unchanged.


Current active link slots unlock cumulatively from extra participants (excluding pincer leaders): 1 -> slot 1; 2 -> slots 1-2; 3+ -> all three. Only direct leaders perform basic actions. See [Combat Design](COMBAT_DESIGN.md#cumulative-link-slot-activation-2026-10-15).


## Role basic actions (2026-10-15)

Role basics are separate from link slots and centered on the acting unit. Existing allies now equip their assigned-Attacker role skill in slot 1; other slots and enemies remain None. Blank new units start with three None slots. Sword/Axe/Bow use physical damage, Fire/Water/Lightning magic damage and Holy nearby healing (no self-heal). Ordinary enemies share these patterns and ratio damage; boss patterns retain fixed damage. See [Combat Design](COMBAT_DESIGN.md#role-basic-actions-2026-10-15) for exact ranges, timing, targeting and tuning limitations. Implemented in `scripts/battle/basic_attack_rules.gd`; tested in `tests/regression/basic_attack_test.gd`.


The Godot editor's **Units & Skills** dock manages all shared unit definitions and the link-skill library. It edits real `.tres` Resources, not runtime save data. Reopen the project after installing this update. The plugin is enabled in `project.godot`; if hidden, check Project > Project Settings > Plugins and enable **Units & Skills**, then select its dock tab. The dock can be moved using Godot's normal dock controls.

## Edit any unit

1. Open **Units & Skills > Units**. Search by display name or permanent key if needed.
2. Select an ally, enemy or boss. Its Resource opens in the normal Inspector.
3. Edit Display Name, Role, Allegiance, Weapon, Element, HP, ATK, DEF, MATK, MDEF, Action Interval, Footprint, Portrait or other exported fields.
4. For a non-boss, select **Link Skill 1**, **2** and **3** in the dock, or edit the same fields under the Inspector's Link Skills group. Use **None** for an unused slot; all three slots may use None. Actual skills must be distinct and registered. Slot order is skill order.
5. Press **Edit** beside a slot to inspect that skill. Press **Save All** when finished. Refresh rebuilds names and list labels after Inspector edits.

The current catalog includes six allies, two ordinary enemy types and one boss. Enemy definitions affect every wave that references them. Wave HP/ATK bonuses and action-interval overrides still apply after base stats are loaded. Current ordinary wave HP bonuses are zero.

Bosses are exempt from three slots. Their optional Boss Skills array can be authored in Inspector, but the existing boss currently executes its scripted flame/meteor patterns, not this array. Editing boss base stats affects its battle model; this update does not add a boss-pattern designer. Is Boss controls the slot exemption; it does not generate new AI behavior.

## Empty slots and portrait images

**None** is the registered no-effect skill at `data/skills/none.tres`. Choose it in a slot dropdown, or drag that Resource into a Link Skill field in Inspector. Unlike clearing the Resource to null, it satisfies the three-slot requirement. Repeated None entries are allowed. It never rolls/activates, consumes no skill RNG, displays no cut-in, deals no skill damage, heals nothing and does not change basic attacks. The reserved None library entry cannot be unlisted.

For a new unit image:

1. Copy your PNG into `assets/art/characters/` and let Godot import it. Square portraits such as 512x512 fit the current card layout.
2. Select the unit in Units & Skills, or directly open its `.tres` in FileSystem (for example `data/units/enemies/ruins_archer.tres`).
3. In Inspector, expand **Presentation** and replace **Portrait** by dragging the new PNG onto the outer Portrait field. This replaces only that unit's texture reference.
4. Save. The same Portrait is used for the card, unit details and skill cut-in.

An AtlasTexture is a crop from a larger sheet. If using a sheet, assign a new/private AtlasTexture, set its Atlas to the sheet and edit Region to the character rectangle. Do not change a shared atlas's crop when you intend to change just one unit; replace the outer Portrait or make the AtlasTexture unique first. Copying a unit may intentionally share existing art/skill Resources.

A unit created directly in FileSystem can be placed in a wave without automatically appearing in the managed list. To manage it in the dock, register its external `.tres` in Catalog > Units, assign valid skills/None, and Save All. Adding the None option does not overwrite your custom unit loadout, portrait or wave placement.

## Edit skill conditions and effects

Open **Skills**, select a skill, and edit its Inspector fields:

| Field | Behavior |
|---|---|
| Display Name | English name in lists, details and cut-ins |
| Trigger: Pincer | Active only when this unit directly leads the pincer |
| Trigger: Chain | Active for direct leaders and additional linked participants |
| Trigger: Equip | Passive Extend Chain; not an active damage/healing cast |
| Activation Chance | 0–100%; zero disables the active cast |
| Minimum Participants | Required total allied participants in this pincer, including both leaders; 1–6 |
| Minimum / Maximum Caster HP Percent | Inclusive HP range checked when the pincer rolls skills; defaults 0–100% |
| Effect | Physical damage, magic damage, healing or chain extension |
| Target | Pincer, Chain, All, Self, Pincer Area/Row/Column; choose a scope appropriate to the effect |
| Power | Multiplier for a damage skill; basic attacks are separate |
| Weapon | Physical skill affinity; None inherits the caster's Weapon |
| Element | Magic skill affinity; None stays non-elemental |
| Heal Multiplier / Heal Cap | MATK-based healing scale and per-target cap |

Example: **Chain**, **50%**, **Minimum Participants 4**, and **Maximum Caster HP Percent 50** means the active skill rolls at 50% only when this unit is at half HP or lower and at least four allies participate. These conditions are checked once per skill per pincer, before damage/healing resolution. They do not require four extra links: the two leaders count.

Equip currently supports only Extend Chain, which is unconditional while equipped/alive. Active HP/participation gates do not apply to Equip; unsupported conditional Equip setups are rejected on validation. Cooldowns, turn-number conditions, status effects, custom scripting and progression unlock conditions were not added.

Unit inspection generates effect/condition descriptions from these same Resources. Longer descriptions scroll. A displayed activation chance does not enable enemy AI: see the enemy rule below.

## Add, duplicate and manage the list

- **New** creates a new external `.tres` and registers it in the in-memory catalog. Enter a unique lowercase key such as `flame_burst_02` and an English display name. Save All persists catalog registration.
- **Duplicate** creates a separate Resource with a new key. Unit duplication intentionally shares its existing skill Resources. Duplicate a skill and assign that variant when only one unit should change.
- **Unlist** removes an unused skill from the library, preserving its source file. A skill assigned to any registered unit cannot be unlisted; replace all references first.
- **Catalog** opens `data/catalogs/game_content.tres` in Inspector. Its typed Units and Link Skills arrays can register an existing external `.tres` by dragging it from FileSystem. Remove a stale list entry only after removing all references. Keep catalog unit order stable; append new definitions rather than reorder existing entries.
- New units are definitions only. They do not automatically appear in the six-unit deployed party, owned roster or any enemy wave. Assign allies to Party scene slots and enemies to authored Wave Resources separately.
- Save All validates before writing. Missing slots, duplicate keys, duplicate slots, unregistered skills and invalid HP ranges are reported in the dock. A multi-file save is not a progression/save-game transaction.

**Shared skill edits affect every unit using that Resource.** The dock labels this behavior. Do not rename permanent keys to change displayed names; use Display Name. Keep UIDs and content keys when moving existing files.

## Enemy activation rule

By explicit user choice, ordinary enemies have three editable stored skills, but **enemy skill activation remains disabled**. Their countdowns remain; movement now considers role range and ordinary actions use the shared role patterns. Enemy inspection labels the stored skills accordingly. Enemy pincer/link attacks are not enabled. Bosses retain their existing special patterns. Do not report stored enemy skills or Boss Skills as active AI.

## Current loadouts

Existing allies use their role skill / None / None. Every existing ordinary enemy, including Ruins Archer, still uses None / None / None. Blank new units start the same way; duplicated units retain source choices. Role basics operate separately. The 19-skill library remains editable and available to equip later. Enemy link activation remains disabled. The former four-pincer estimate needs playtesting with role patterns.

## Files and validation

- Catalog: `data/catalogs/game_content.tres` (initial 9 registered units, now 19 library skills including None; user-created files may require registration).
- Unit definitions: `data/units/allies/`, `data/units/enemies/`.
- Skill definitions: `data/skills/`.
- Schemas: `scripts/content/unit_definition.gd`, `skill_definition.gd`, `game_content_catalog.gd`.
- Editor plugin and storage helpers: `addons/content_library/`.
- Regression: `tests/regression/content_library_test.gd`, `content_test.gd`, plus the affected battle/rules/inspection tests.

The battle consumes the same catalog. Its old unit_catalog array is retained as a hidden compatibility lookup, not a second editable roster. Three named slot Resources are the source of each non-boss's runtime skills list. Shared definitions stay separate from encounter HP and future owned-unit progression.
