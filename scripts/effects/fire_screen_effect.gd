extends CanvasLayer

@export var enabled: bool = true
@export_range(0.4, 1.5, 0.05) var duration: float = 1.05
@export_range(0.2, 0.7, 0.01) var contact_time: float = 0.48
@export_range(0.1, 0.9, 0.05) var coverage: float = 0.32
@export_range(0.0, 6.0, 0.25) var softness: float = 2.5
@export var fire_texture: Texture2D
@export var water_texture: Texture2D
@export var healing_texture: Texture2D
@export var sword_texture: Texture2D
@export var axe_texture: Texture2D
@export var bow_texture: Texture2D
var age: float = 0.0
var playing: bool = false
var used_in_sequence: bool = false
var play_count: int = 0
var used_kinds: Dictionary = {}
var current_kind: StringName = &"fire"
@onready var battle = get_parent()

func _ready():
	clear()

func reset_sequence():
	clear()
	used_in_sequence = false
	used_kinds.clear()

func play_fire() -> bool:
	return _play(&"fire",fire_texture,0)

func play_skill(caster: Dictionary, skill: SkillDefinition) -> bool:
	# Only a learned, authored third slot can request a large presentation.
	var skills: Array = caster.get("skills",[])
	if caster.get("enemy",false) or skills.size()<3 or skills[2].skill_key!=skill.skill_key: return false
	if skill.effect==SkillDefinition.Effect.HEAL: return _play(&"heal",healing_texture,5)
	if skill.effect==SkillDefinition.Effect.PHYSICAL_DAMAGE:
		match skill.weapon:
			SkillDefinition.Weapon.SWORD: return _play(&"sword",sword_texture,1)
			SkillDefinition.Weapon.AXE: return _play(&"axe",axe_texture,2)
			SkillDefinition.Weapon.BOW: return _play(&"bow",bow_texture,3)
	if skill.effect==SkillDefinition.Effect.MAGIC_DAMAGE:
		var element: int = caster.get("element",0) if skill.inherit_caster_element else skill.element
		if element==SkillDefinition.Element.FIRE: return _play(&"fire",fire_texture,0)
		if element==SkillDefinition.Element.WATER: return _play(&"water",water_texture,4)
	return false

func _play(kind: StringName, texture: Texture2D, motion: int) -> bool:
	if not enabled or used_kinds.has(kind) or texture==null: return false
	used_in_sequence = true
	used_kinds[kind] = true
	current_kind = kind
	play_count += 1
	age = 0.0
	playing = true
	var material := $Flames.material as ShaderMaterial
	material.set_shader_parameter("fire_texture",texture)
	material.set_shader_parameter("motion_kind",motion)
	$Flames.show()
	_update_material()
	return true

func _process(delta: float):
	if not playing: return
	age += delta * battle.battle_speed
	if age >= duration:
		clear()
	else:
		_update_material()

func _update_material():
	var material := $Flames.material as ShaderMaterial
	material.set_shader_parameter("progress",clampf(age/duration,0.0,1.0))
	material.set_shader_parameter("coverage",coverage)
	material.set_shader_parameter("softness",softness)
	material.set_shader_parameter("aspect",get_viewport().get_visible_rect().size.aspect())

func clear():
	playing = false
	age = 0.0
	$Flames.hide()
