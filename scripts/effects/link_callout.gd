extends Node2D

@export_range(0.4, 3.0, 0.05) var lifetime: float = 1.15
@export_range(140.0, 320.0, 4.0) var width: float = 228.0
@export_range(0.0, 40.0, 1.0) var rise: float = 16.0
var age: float = 0.0
var playback_speed: float = 1.0
var anchor := Vector2.ZERO
var stack_slot: int = 0
var caster_name: String
var skill_name: String
var owner_name: String
var owner_id: int = -1

func configure(caster: Dictionary, skill: SkillDefinition, attacker: Dictionary, origin: Vector2):
	caster_name = caster.name
	skill_name = skill.display_name
	owner_name = attacker.name
	owner_id = attacker.id
	anchor = origin
	position = origin
	$Plate.size.x = width
	$Owner.size.x = width-16.0
	$Skill.size.x = width-16.0
	z_index = 60
	LanguageSettings.language_changed.connect(refresh_text)
	refresh_text()

func refresh_text():
	$Owner.text = GameText.text(owner_name)+" LINK"
	$Skill.text = GameText.text(caster_name)+" · "+GameText.text(skill_name)
	var size: int = 16
	var face: Font = $Skill.get_theme_font("font")
	while size>11 and face.get_string_size($Skill.text,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x>width-16.0: size-=1
	$Skill.add_theme_font_size_override("font_size",size)

func _process(delta: float):
	age+=delta*playback_speed
	position = anchor-Vector2(0,stack_slot*48.0+minf(age/lifetime,1.0)*rise)
	modulate.a = minf(1.0,age/0.07)*(1.0-clampf((age/lifetime-0.7)/0.3,0.0,1.0))
	if age>=lifetime: queue_free()
