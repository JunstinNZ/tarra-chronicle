# Terra Battle Rule Implementation

## Current basics (2026-10-21)

Two allied Attackers enclosing a continuous enemy row/column each strike every surviving enclosed enemy once. Empty cells/obstacles still prevent initial formation; a death during resolution does not invalidate already-established victims. Off-line adjacency adds no extra targets. Existing per-target power/channel/affinity is unchanged. Clerics replace damaging basics with self-centered cardinal1 recovery whenever participating as Attacker or Linker, with MATKx1/normal variance, no self-heal/revival. Other Linkers have no basic. All damage precedes recovery. Basic recovery is immediate, while Cleric Link2 converts only link healing into regeneration. Enemy autonomous shapes and link skill areas are unchanged. See latest PROJECT_HANDOFF.md for tests and limits; older basic-offense/range descriptions below are historical.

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


## 2026-10-18: Adjacent basics and unified Mage class (latest)

Supersedes the earlier two-tile allied basics. Every allied basic action reaches exactly one tile up/down/left/right, including Holy recovery (still no self-heal). Pincer leader eligibility and link skill ranges remain as authored.

UnitDefinition now exposes five roles: Sword, Axe, Bow, Mage and Holy. Mage uses value 8; all authored former Water/Lightning unit resources migrated from 9/10 to 8. Unit keys, growth saves, elements and learned skills are preserved. Basic magic takes its element from the unit's element field rather than an elemental class. Enemy basic patterns retain their previous ranges, selected using role plus element. Boss patterns remain separate.

All Mage cards and inspection icons use assets/ui/icons/roles/mage.svg, a matching ivory staff mark. Role names, Korean translation (법사), basic descriptions and English/Korean Help are updated. Fire/Water/Lightning symbols remain in the elemental affinity legend because those represent elements, not classes.

Validation: basic actions 308 checks, party roles/spell resolution, affinity 59 checks, combat sequence, content, range preview and localization all pass. Imported and inspected actual Korean battle render at docs/previews/preview-ko.png. Party spell tests clear stage terrain before placing their controlled link formation; the Holy sequence fixture now includes an adjacent recovery target. No APK built; physical-device testing remains pending.

## 2026-10-18: Four-direction allied basic actions (latest)

Allied Sword, Axe, Fire and Water basics now cover up/down/left/right, two tiles per direction. Bow and Lightning retain one tile in all four directions; Holy retains two-tile cross healing without self-heal. Existing pincer eligibility, leader-only basic actions, link skills, damage channels and enemy role patterns remain unchanged. Shared targeting updates range previews and localized unit descriptions automatically.

Validation: basic_attack_test passes 436 checks, including horizontal Sword victims, vertical splash, one hit per 2x2 target and unchanged enemy patterns. Range preview, combat sequence and content tests pass. The range preview fixture now clears stage terrain before placing its own obstacle; its former coordinates overlapped the authored stage-one rock. No APK built.

Current expansion (2026-10-16): stages 1-5 / 23 waves, saved growth/XP, level-4 full-line link 2, seven ordinary enemies/five bosses, original portrait/full-body art and stage backgrounds are implemented. Player Battle Log is removed; Pause is Options (0) / Help (1). Read [Five-stage Guide](FIVE_STAGE_GUIDE.md) for authoritative rules, Inspector fields, source paths and limits. Earlier one-stage/no-growth/all-None/old-art statements below are historical and superseded. Recruitment/equipment/general owned-copy inventory remain unimplemented.

Current active link slots unlock cumulatively from Linkers owned by the same Attacker (excluding both Attackers and opposite-side Linkers): 1 -> slot 1; 2 -> slots 1-2; 3+ -> all three. Only direct leaders perform basic actions. See [Combat Design](COMBAT_DESIGN.md#cumulative-link-slot-activation-2026-10-15).


## Role basic actions (2026-10-15)

Role basics are separate from link slots and centered on the acting unit. Existing allies now equip their assigned-Attacker role skill in slot 1; other slots and enemies remain None. Blank new units start with three None slots. Sword/Axe/Bow use physical damage, Fire/Water/Lightning magic damage and Holy nearby healing (no self-heal). Ordinary enemies share these patterns and ratio damage; boss patterns retain fixed damage. See [Combat Design](COMBAT_DESIGN.md#role-basic-actions-2026-10-15) for exact ranges, timing, targeting and tuning limitations. Implemented in `scripts/battle/basic_attack_rules.gd`; tested in `tests/regression/basic_attack_test.gd`.


Researched and applied on 2026-10-14. Base chain geometry and skill eligibility follow publicly documented Terra Battle mechanics. The references below are community guides and observations; the original client code and internal data were not obtained.

## Documented rules

Allies aligned with either pincer leader join a chain if no enemy or obstacle lies between them. Empty cells do not block it. Each unit belongs to one chain side per pincer. Base chains do not turn corners or connect diagonally.

Leaders act first: left leader for horizontal pincers, bottom leader for vertical pincers. Chain participants are considered right, left, up, and down from the first leader, then the second; the next participants in each branch follow. Pincers involving the dragged unit have priority, with horizontal, vertical, and corner pincers resolved in that order.

**Extend Chain** is a separate Equip skill. On the holder's side, the holder and subsequent participants can become additional linking points. Earlier participants are not retroactively expanded or reassigned from the other side.

Pincer leaders can activate Pincer and Chain skills; linked participants can activate Chain skills only. Each eligible skill rolls once per pincer. A pincer containing several enemies does not repeat the same activation roll for every target. Independent pincers roll separately.

Project authoring now provides three named configurable skill slots per non-boss and a registered skill library. Active skills can also require a minimum total participant count (leaders included) and an inclusive caster-HP range before the activation-chance roll. These are project configuration features, not claims of original Terra Battle skill equivalence. Enemy slots are stored/editable but activation is deferred; existing ordinary attacks and boss patterns remain. See CONTENT_LIBRARY.md.

Healing distinguishes Chain, All, and Self targets. Individual attacks precede damage skills and healing. Only activated skills display cut-ins.

## Calculations and project data

Since 2026-10-15, this project deliberately uses a simpler ratio formula for player basic hits, linked hits and damage skills:

- Physical: `ATK × 100 / (100 + DEF) × power × variance × weapon affinity`
- Magical: `MATK × 100 / (100 + MDEF) × power × variance × elemental affinity`

Variance remains 0.9–1.1; round the final hit to an integer. Defense is clamped to zero or higher. `CombatRules.DEFENSE_SCALE` controls the shared 100 constant. Healing remains separate. Ordinary enemy basics now use the same ratio and corresponding defense as allied basics. Boss patterns retain fixed base damage with elemental affinity.

The project's approved affinity rules are custom: Sword > Axe > Bow > Sword and Lightning > Water > Fire > Lightning, x1.5 advantage / x0.5 disadvantage / x1 neutral. Holy and healing are excluded. Physical skills use their weapon (None inherits the caster); magic skills use their own element. Role basics use the weapon/element implied by their role, independently of slotted skill metadata. Only one affinity channel applies per hit. These are not claims of original Terra Battle multiplier equivalence. Stage-one ordinary HP is 160. Four pincers remains a physical-hit formula benchmark, not a guarantee after role-pattern targeting.

The historical Terra Battle formulas below are research references, no longer the project's damage calculation:

- Physical: `1.1 × power × (ATK × 1.15)^1.7 / DEF^0.7`
- Magical: `1.5 × power × MATK^1.7 / MDEF^0.7`

The project sets basic power to 1 and gives each direct pincer leader its role-pattern basic action; additional participants cast only unlocked link skills. Original assist-damage restrictions and link-count attack-stat bonuses are not reproduced. Character stats, names, and skill loadouts are original project data.

Healing coefficients follow the Japanese guide's measurements: Mega Heal uses MATK × 8; ordinary Heal All uses MATK × 2. The implementation applies ±25% variation and skill-specific caps. That guide identifies some coefficients and variation bounds as estimates, so exact internal numerical equivalence is not guaranteed.

All current non-boss slots use None. The managed library retains the former damage/healing skills and Extend Chain for later authoring; they are not equipped by default.

## Scope

Implemented: straight chains, extension ownership and participant order, Pincer/Chain eligibility, skill probabilities and targets, uninterrupted enemy-line pincers, corner pincers, and multiple pincers against 2×2 bosses.

Powered Points, capsules, Skill Boost progression, buffs/debuffs/status effects, companions, and the complete original skill catalog are not implemented yet. Custom cyclic weapon/element affinities are implemented, but this does not reproduce the original full battle system or assist-damage calculations.

## Sources

- [Battles: chains, action order, and damage formulas](https://terrabattle.fandom.com/wiki/Battles)
- [Skills: eligibility and target scopes](https://terrabattle.fandom.com/wiki/Skills)
- [A'misandra Λ: Extend Chain and Chain/All healing](https://terrabattle.fandom.com/wiki/A%27misandra_%CE%9B)
- [Japanese practical guide: skill effects and chain extension](https://seesaawiki.jp/terrabattle/d/%EF%BF%BD%EF%BF%BD%EF%BF%BD%EF%BF%BD%EF%BF%BD%EF%BF%BD%EF%BF%BD%EF%BF%BD%CC%BE%DC%BA%EF%BF%BD)
- [Japanese practical guide: measured healing coefficients](https://seesaawiki.jp/terrabattle/d/%EF%BF%BD%D2%A1%EF%BF%BD%EF%BF%BD%EF%BF%BD%CE%B2%EF%BF%BD%EF%BF%BD%EF%BF%BD%EF%BF%BD%EF%BF%BD)

Implementation: `scripts/battle/link_rules.gd`, `pincer_rules.gd`, `combat_rules.gd`, and `data/skills/`.

Validation: `tests/regression/terra_rules_test.gd` and `tests/regression/battle_test.gd`.

## Enemy countdown and pause revision (2026-10-14)

Ordinary enemies start with authored 2-4 phase countdowns. Each player resolution is followed by one enemy phase; each living enemy decrements once, waits above zero, and moves/attacks at zero before resetting to its own interval. Larger configured values, including 10, are supported. Enemies have ordinary attacks and existing boss patterns, without allied pincer/link bonus damage. Future status skills remain unimplemented.

Pause freezes simulation, animation and awaiting attack/movement timers. Uncommitted drags cancel to their snapshot without a turn. Audio volume changes remain interactive; music continues. Combat records persist separately from undo state, with explicit rollback markers and actual HP deltas.
