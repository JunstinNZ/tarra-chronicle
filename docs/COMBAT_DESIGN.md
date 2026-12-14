# Combat and Equipment Design Notes

## Current basics (2026-10-21)

Two allied Attackers enclosing a continuous enemy row/column each strike every surviving enclosed enemy once. Empty cells/obstacles still prevent initial formation; a death during resolution does not invalidate already-established victims. Off-line adjacency adds no extra targets. Existing per-target power/channel/affinity is unchanged. Clerics replace damaging basics with self-centered cardinal1 recovery whenever participating as Attacker or Linker, with MATKx1/normal variance, no self-heal/revival. Other Linkers have no basic. All damage precedes recovery. Basic recovery is immediate, while Cleric Link2 converts only link healing into regeneration. Enemy autonomous shapes and link skill areas are unchanged. See latest PROJECT_HANDOFF.md for tests and limits; older basic-offense/range descriptions below are historical.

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


## 2026-10-18: Adjacent basics and unified Mage class (latest)

Supersedes the earlier two-tile allied basics. Every allied basic action reaches exactly one tile up/down/left/right, including Holy recovery (still no self-heal). Pincer leader eligibility and link skill ranges remain as authored.

UnitDefinition now exposes five roles: Sword, Axe, Bow, Mage and Holy. Mage uses value 8; all authored former Water/Lightning unit resources migrated from 9/10 to 8. Unit keys, growth saves, elements and learned skills are preserved. Basic magic takes its element from the unit's element field rather than an elemental class. Enemy basic patterns retain their previous ranges, selected using role plus element. Boss patterns remain separate.

All Mage cards and inspection icons use assets/ui/icons/roles/mage.svg, a matching ivory staff mark. Role names, Korean translation (법사), basic descriptions and English/Korean Help are updated. Fire/Water/Lightning symbols remain in the elemental affinity legend because those represent elements, not classes.

Validation: basic actions 308 checks, party roles/spell resolution, affinity 59 checks, combat sequence, content, range preview and localization all pass. Imported and inspected actual Korean battle render at docs/previews/preview-ko.png. Party spell tests clear stage terrain before placing their controlled link formation; the Holy sequence fixture now includes an adjacent recovery target. No APK built; physical-device testing remains pending.

## 2026-10-18: Four-direction allied basic actions (latest)

Allied Sword, Axe, Fire and Water basics now cover up/down/left/right, two tiles per direction. Bow and Lightning retain one tile in all four directions; Holy retains two-tile cross healing without self-heal. Existing pincer eligibility, leader-only basic actions, link skills, damage channels and enemy role patterns remain unchanged. Shared targeting updates range previews and localized unit descriptions automatically.

Validation: basic_attack_test passes 436 checks, including horizontal Sword victims, vertical splash, one hit per 2x2 target and unchanged enemy patterns. Range preview, combat sequence and content tests pass. The range preview fixture now clears stage terrain before placing its own obstacle; its former coordinates overlapped the authored stage-one rock. No APK built.

## Link counts are per Attacker (2026-10-15)

User-confirmed correction: count only unique Linkers assigned to the casting unit's Attacker in this pincer. Exclude both Attackers and the opposite side. An Attacker uses its own count; a Linker uses its owning Attacker's count. Cumulative active slots remain 1 -> slot 1, 2 -> slots 1+2, 3+ -> all three. A side with zero Linkers unlocks no active slot even if the opposite side has several. Popup labels use this same count, never total pincer participants. Existing skill Minimum Participants still counts the entire pincer as its separately editable condition; target areas and Chain/All targets retain their existing meanings.

The user's example is Lucian(1,1), enemy(2,1), Garr(3,1), Kain(1,3), Lena(3,5), Erin(3,6), Sera(0,7). Garr's side has Lena+Erin: 2 LINK, slots 1+2; Lucian's side has Kain: 1 LINK, slot 1. Sera is disconnected. The former 5 LINK included both Attackers and both sides' Linkers, and the former gate incorrectly used the combined 3 Linkers. Both have been corrected. LinkRules ownership and blocker/extension behavior are preserved.


Existing allies now equip their role-specific assigned-Attacker skill in slot 1. Slots 2/3 and enemy slots remain None. Holy zones stack on overlap as explicitly requested. See [Units & Skills Authoring](CONTENT_LIBRARY.md#assigned-attacker-link-skill-1-2026-10-15) for the seven preserved names, exact ranges, stat source and editable fields.


## Cumulative link-slot activation (2026-10-15)

Only direct pincer leaders perform role basic actions. Additional linked participants never perform basic damage or basic Holy healing, even if targets are inside their pattern. They participate through equipped link skills.

Count unique additional participants in this pincer, excluding both direct leaders. Zero extra links unlocks no active slot. One unlocks slot 1; two unlock slots 1 and 2; three or more unlock all three. This is cumulative, not exclusive selection of a single slot. Gates apply to each participant's own slots, including the leaders. A locked slot is not rolled; None never activates and never falls forward to another slot. Unlocked skills still check Pincer/Chain eligibility, chance, participant minimum and caster HP. Existing Minimum Participants fields count the whole pincer, including leaders; the new slot gate counts only extra links. Skill activations remain once per eligible slot per pincer, not per target or link path. Passive Equip/Extend Chain still builds the chain before active gates; enemy link activation remains deferred.

Current non-boss loadouts remain None / None / None. Author a real skill in the library and assign it to the intended slot to see activation. Logs include slot and extra-link count; inspection, editor slot labels and Help explain thresholds. This is a custom project rule, not a claim of original Terra Battle equivalence.


## Role basic actions (2026-10-15)

Basic actions use the unit's own cell as their center, as explicitly confirmed by the user. Sword: up/down 2 cells each; Axe: left/right 2 each; Bow: four cardinal directions 1 each; Fire: up/down 2 each; Water: left/right 2 each; Lightning: four directions 1 each; Holy: four directions 2 each. Fire's downward range was explicitly confirmed. No diagonal cells or self cell are included. A multi-cell target is affected once if any occupied cell intersects the pattern. Area hits pass through units; board edges clip rather than wrap.

Only direct allied pincer leaders perform one basic action per pincer; ordinary enemies perform theirs after moving on their countdown. Additional linked participants perform only equipped link skills, with no basic action. A pincered enemy outside that pattern takes no fallback hit. Targets need not belong to the pincer. Sword/Axe/Bow use ATK/DEF with their role weapon affinity; Fire/Water/Lightning use MATK/MDEF with their role element. Both teams use the ratio formula and +/-10% damage variation. Holy restores same-team living units in range using MATK x1.0 with +/-10% variation, capped at missing HP, without self-healing or affinity. This initial healing coefficient is an implementation tuning choice, not a user-specified balance target. Boss patterns retain their existing fixed damage.

All nine existing non-boss unit files, including the user's Ruins Archer, now equip None in all three slots. Stats, portraits, content keys, UIDs and wave placements are preserved. The 19-entry link library remains available for later authoring; enemy link skill activation remains deferred. New blank units also start with three None slots; duplication preserves source choices. Basics are derived by scripts/battle/basic_attack_rules.gd, occupy no slot, roll no skill chance and show no skill cut-in. Inspection exposes Basic Action (No Slot) separately, and Pause > Help explains the patterns.

The old four-pincer calculation remains a physical damage benchmark, not a guarantee for the new role patterns, magic channels or Holy healing. Encounter pacing now needs playtesting; enemy DEF/MDEF mitigation has changed because ordinary enemies share the ratio calculation. No enemy pincer/link AI, progression, revival or status rules were added.


Updated: 2026-10-14. User-supplied planning direction. These notes distinguish confirmed categories from unresolved calculations; they do not claim implementation.

## Weapon relationships

Confirmed cycle: `Sword -> Axe -> Bow -> Sword`. An arrow points to the type the attacker defeats. Advantage is x1.5, disadvantage x0.5, and same/untyped categories x1.0. Only Sword, Axe, Bow, Fire, Water, Lightning and Holy are supported roles. The former spear Sentinel was explicitly migrated to Axe with Axe weapon affinity; no permanent key changed. UnitDefinition.Weapon remains separate from its presentation Role.

## Element relationships

Confirmed cycle: `Lightning -> Water -> Fire -> Lightning`, with x1.5 advantage and x0.5 disadvantage. Same elements, None and Holy are neutral. Healing never uses affinity. UnitDefinition.Element describes the defender; SkillDefinition.Element describes a damage spell. Magic damage uses elemental affinity only; physical damage uses weapon affinity only. Do not multiply both bonuses on one hit.

Weapon skills use their explicit Weapon; None inherits the caster's Weapon. Physical role basics use their role weapon; mage role basics use their role element and magical damage. A spell with Element None remains non-elemental even when the caster has an element. Ordinary enemy basics use the same ratio/defense and role affinity as allies. Boss patterns retain fixed base damage with the boss element. Battle records include the multiplier.

## Equipment and acquisition

Confirmed slot categories:

- Main weapon
- Clothes (body equipment)
- Accessory

Items are intended to drop randomly from enemies. Drop chances, loot tables, rarity, item stats, per-instance variation, equip restrictions, and reward delivery timing are not yet specified. Future implementation must distinguish enemy loot rolls from one-time stage-clear rewards, and battle undo/restarts must not create duplicate items.

Equipment and owned inventory are not implemented yet. Follow the shared-definition / owned-instance / effective-battle-stat boundaries in ARCHITECTURE.md.

## Core stats

- Physical Attack
- Physical Defense
- Magic Attack
- Magic Defense
- HP

The current UnitDefinition already has corresponding base fields. Level and equipment contributions must be computed separately, without mutating shared base definitions. No additional core stat is requested by these notes.

## Basic attacks and link scaling

Non-bosses now have three authored skill slots and a managed library, with editable trigger/chance/participant/HP conditions. See CONTENT_LIBRARY.md for defaults and authoring. This adds skill choices, not a new automatic link-count damage multiplier. Enemy skills are currently stored only by explicit user choice. Three ally skills can increase damage/healing compared with the old loadouts; the four-pincer reference remains basic-only.

The proposed calculation table is intentionally incomplete:

| Attack participation | Calculation |
|---|---|
| Basic attack | TBD |
| 1 link | TBD |
| 2 links | TBD |
| 3 links | TBD |
| 4 links | TBD |

Link-count scaling beyond the existing individual hits still needs confirmation: whether counts include direct leaders, which effects receive bonuses, coefficients, and caps. No new link-count multiplier has been added. The approved ratio formula below replaces historical damage formulas while preserving pincer/chain eligibility and geometry.

## Approved level-one balance baseline (2026-10-15)

Player damage is now `attack × 100 / (100 + defense) × skill power × variance × affinity`, rounded once per hit. Select ATK/DEF for physical damage or MATK/MDEF for magical damage. Variance remains ±10%; healing remains independent. The 100 constant is `CombatRules.DEFENSE_SCALE`.

Level one means the current base definitions without progression bonuses, not an implemented leveling system. Preserve the owned-unit/definition boundary. All six allies retain their existing stats; current link loadouts are three None slots. Role basics now choose physical damage, elemental magic or Holy healing as described above.

Ordinary stage-one enemies have HP 160 and DEF/MDEF 24; waves 1–4 have no extra HP. Against a neutral target, Kain ATK 24 and Lena ATK 26 deal rounded hits of 19 and 21: HP 160 -> 120 -> 80 -> 40 -> 0 over four basic-only pincers. The former all-pair physical-hit benchmark takes four pincers with neutral affinity and variance; role patterns no longer guarantee two such hits. Extreme random damage across all pairs can take three to five pincers. Skills/links and affinity intentionally change this baseline. For an illustrative neutral pair dealing 40 total damage, advantage gives about 60 (three pincers), disadvantage about 20 (eight pincers); mixed-type pairs apply the multiplier separately, not to the whole pincer.

The user confirmed that bosses should last longer. The boss retains HP 240, DEF/MDEF 48: Kain/Lena deal 16 + 18 neutral damage, requiring eight basic-only pincers. Skills, links, affinity and multiple boss pincers make it faster. Countdown intervals, enemy base attack bonuses and 25 HP wave recovery are retained. Full encounter difficulty still needs playtesting.

Validation: `tests/regression/balance_test.gd` checks the formula, all authored ordinary spawns and allied pairs against neutral affinity, extreme variance bounds and actual pincer resolution. `affinity_test.gd` covers both full matchup tables, skill overrides, Holy/heal exclusions, real physical/spell resolution, enemy ordinary/boss attacks and battle records. `mobile_cards_test.gd` checks separate red enemy and green ally HP styles.

## Confirmed deployed party revision

The deployed six remain Kain/Sword, Lena/Axe, Erin/Bow, Lucian/Fire, Garr/Water and Sera/Holy. Holy keeps the healing loadout and is excluded from elemental affinity. Lightning is available as a supported role without inventing an additional deployed ally. No spear, guardian, generic mage or dragon role is available in the role enum. Dragon remains the boss's name/species, with Fire as its combat role. Legacy unused skill/art files do not define active jobs.

The full-width affinity legend shows icon/name cycles Sword -> Axe -> Bow -> Sword and Lightning -> Water -> Fire -> Lightning. Its visible key explains strong x1.5 and reverse weak x0.5; Holy neutrality is visible without hovering. Unit inspection shows supported role, Weapon and Element. Ashen Soldier is Sword, Undead Sentinel is Axe, and Ember Dragon is Fire. These matchups intentionally change the neutral four-pincer benchmark. Axe and Bow marks were redrawn as heavier, recognizable SVG silhouettes; the other five approved marks are unchanged.
