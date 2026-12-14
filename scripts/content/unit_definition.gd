@tool
class_name UnitDefinition
extends Resource

# Role and elemental affinity are separate; Mage skills may use different elements.
enum Role { NONE = -1, SWORD = 0, AXE = 7, BOW = 1, MAGE = 8, HOLY = 11 }

static func role_label(value: int) -> String:
	return {Role.NONE: "None", Role.SWORD: "Sword", Role.AXE: "Axe", Role.BOW: "Bow", Role.MAGE: "Mage", Role.HOLY: "Holy"}.get(value, "Unknown")

static func role_display_label(value: int) -> String:
	return "Cleric" if value==Role.HOLY else role_label(value)

@export var role: Role = Role.SWORD
enum Allegiance { ALLY, ENEMY }
@export var allegiance: Allegiance = Allegiance.ALLY
@export var weapon: SkillDefinition.Weapon = SkillDefinition.Weapon.NONE
@export var element: SkillDefinition.Element = SkillDefinition.Element.NONE
## Enemy phases between actions. Ordinary enemy spawns use 2-4 by default.
@export_range(1, 99) var action_interval: int = 1
@export var unit_key: StringName

@export var display_name: String = "Unit"
@export_range(1, 9999) var max_hp: int = 110
@export_range(0, 999) var attack: int = 24
@export_range(1, 999) var defense: int = 24
@export_range(0, 999) var magic_attack: int = 24
@export_range(1, 999) var magic_defense: int = 24
@export_range(1, 2) var footprint: int = 1
@export_group("Link Skills")
@export var is_boss: bool = false
@export var link_skill_1: SkillDefinition
@export var link_skill_2: SkillDefinition
@export var link_skill_3: SkillDefinition
## Bosses are exempt from the three-slot rule; their existing patterns remain separate.
@export var boss_skills: Array[SkillDefinition] = []
@export_group("Presentation")
var skills: Array[SkillDefinition]:
	get:
		if is_boss: return boss_skills
		var result: Array[SkillDefinition] = []
		for skill in [link_skill_1, link_skill_2, link_skill_3]:
			if skill != null: result.append(skill)
		return result
	set(value):
		if is_boss:
			boss_skills = value
		else:
			link_skill_1 = value[0] if value.size() > 0 else null
			link_skill_2 = value[1] if value.size() > 1 else null
			link_skill_3 = value[2] if value.size() > 2 else null
@export var skill_name: String = "Pincer"
@export var portrait: Texture2D
@export var full_body: Texture2D
@export var accent: Color = Color("8acbd2")
@export_group("Growth")
@export_range(1, 30) var base_level: int = 1
@export_range(0, 999) var xp_reward: int = 5
@export_range(0.0, 0.3, 0.01) var hp_growth: float = 0.12
@export_range(0.0, 0.3, 0.01) var offense_growth: float = 0.09
@export_range(0.0, 0.3, 0.01) var defense_growth: float = 0.06
## Existing enemy definitions retain shared growth unless explicitly enabled.
@export var individual_stat_growth: bool = false
@export_range(0.0, 0.3, 0.01) var physical_attack_growth: float = 0.09
@export_range(0.0, 0.3, 0.01) var magical_attack_growth: float = 0.09
@export_range(0.0, 0.3, 0.01) var physical_defense_growth: float = 0.06
@export_range(0.0, 0.3, 0.01) var magical_defense_growth: float = 0.06
@export_group("Enemy Tactics")
enum BasicAction { ROLE_DAMAGE, PHYSICAL, MAGIC, HEAL }
## Enemy-only overrides. Allied basics always keep their authored combat rules.
@export var basic_action: BasicAction = BasicAction.ROLE_DAMAGE
@export_range(1, 2) var basic_reach: int = 1
enum EnemyTechnique { BASIC, CHARGE, SPLIT, MARKED_FIRE, DIRECTIONAL }
## Teaching techniques share the kings' targeting, displacement and summon implementations.
@export var enemy_technique: EnemyTechnique = EnemyTechnique.BASIC
enum BasicShape { CROSS, VERTICAL, HORIZONTAL }
@export var basic_shape: BasicShape = BasicShape.CROSS
@export var allowed_stages: Array[int] = []
## Retains legacy content keys while preventing authored encounters from using them.
@export var encounter_enabled: bool = true
@export_range(0.0, 100.0, 1.0) var burn_chance: float = 0.0
@export_range(1, 8) var burn_duration: int = 1
@export_range(0.0, 0.2, 0.01) var burn_ratio: float = 0.04
@export_range(0.0, 100.0, 1.0) var stun_chance: float = 0.0
@export_range(1, 8) var stun_duration: int = 1
enum Tactic { HUNTER, RANGED, HEALER, DISRUPTOR }
@export var tactic: Tactic = Tactic.HUNTER
@export_range(1, 12) var move_steps: int = 3
@export_range(0, 8) var poison_turns: int = 0
@export_range(0.0, 0.2, 0.01) var poison_ratio: float = 0.04
@export_range(0, 3) var push_distance: int = 0
@export_group("Boss Pattern")
enum BossStyle { EMBER, THORN, TIDE, TEMPEST, ECLIPSE, SLIME_KING, SKELETON_KING }
@export var boss_style: BossStyle = BossStyle.EMBER
@export var summon: UnitDefinition
@export_range(0, 8) var summon_interval: int = 0
@export_range(1, 4) var summon_count: int = 1
@export_range(1, 48) var summon_cap: int = 6
## Resource array avoids a self-typed array retaining this GDScript at shutdown.
## Content validation restricts every entry to UnitDefinition.
@export var summon_groups: Array[Resource] = []
@export var summon_group_counts: Array[int] = []
@export_range(1, 4) var charge_min_distance: int = 2
@export_range(1, 4) var charge_max_distance: int = 4
@export_range(0.0, 100.0, 1.0) var charge_stun_chance: float = 20.0
@export_range(1, 8) var physical_interval: int = 2


@export_group("Authored Encounter Actions")
## Immutable EncounterAction resources; phase/intent/control state is battle-local.
@export var encounter_actions: Array[Resource] = []
