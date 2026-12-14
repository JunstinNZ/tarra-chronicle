@tool
class_name SkillDefinition
extends Resource

@export var skill_key: StringName

enum Element { NONE, FIRE, WATER, LIGHTNING, HOLY }
@export var element: Element = Element.NONE
enum Weapon { NONE, SWORD, AXE, BOW }
@export var weapon: Weapon = Weapon.NONE

enum Trigger { PINCER, CHAIN, EQUIP }
enum Effect { PHYSICAL_DAMAGE, MAGIC_DAMAGE, HEAL, EXTEND_CHAIN, NONE, ATTACK_BOOST, REGEN_CONVERSION }
enum Target { PINCER, CHAIN, ALL, SELF, PINCER_AREA, PINCER_ROW, PINCER_COLUMN, LINKED_ATTACKER }
enum AreaPattern { VERTICAL, HORIZONTAL, CROSS, SQUARE }

@export var display_name: String = "Skill"
@export_group("Activation")
@export var trigger: Trigger = Trigger.CHAIN
@export_group("Effect")
@export var effect: Effect = Effect.PHYSICAL_DAMAGE
@export var target: Target = Target.PINCER
@export_group("Linked Attacker Area")
@export var area_pattern: AreaPattern = AreaPattern.VERTICAL
@export_range(1, 8) var area_reach: int = 2
@export var include_attacker: bool = false
## Adds a separate caster-centered cross. Overlapping recipients are affected twice.
@export var add_caster_cross: bool = false
@export_range(1, 8) var caster_cross_reach: int = 1
@export var allies_only: bool = false
## Extends the chosen pattern to both board edges; origin remains the assigned Attacker.
@export var full_line: bool = false
## Odd number of parallel lanes for vertical/horizontal linked areas.
@export_range(1, 5, 2) var line_width: int = 1
## Magic damage follows the caster's element instead of a fixed skill element.
@export var inherit_caster_element: bool = false
@export_group("Pincer Modifiers")
enum AttackStat { PHYSICAL, MAGICAL }
## Only the selected attack stat is modified during this pincer.
@export var attack_stat: AttackStat = AttackStat.PHYSICAL
@export_range(0.0, 1.0, 0.01) var attack_bonus: float = 0.0
## Converts this caster's link healing into independent, equal-total recovery pools.
@export_range(1, 8) var regeneration_turns: int = 3
@export_group("Activation Conditions")
@export_range(0, 100) var activation_chance: float = 100.0
## Includes both direct pincer leaders and additional linked participants.
@export_range(1, 6) var minimum_participants: int = 1
@export_range(1, 30) var minimum_level: int = 1
@export_range(0, 100) var minimum_caster_hp_percent: float = 0.0
@export_range(0, 100) var maximum_caster_hp_percent: float = 100.0
@export_group("Damage")
@export_range(0, 20) var power: float = 1.0
@export_group("Healing")
@export_range(0, 30) var heal_multiplier: float = 8.0
@export_range(1, 9999) var heal_cap: int = 700

