@tool
extends CanvasLayer

@export var enabled: bool = true
@export_range(0.5, 3.0) var playback_speed: float = 1.0
@export var preview_definition: UnitDefinition
var playing: bool = false
var combat_speed: float = 1.0
var current_definition: UnitDefinition
var current_skill_label: String = ""
var current_link_count: int = 0

func _ready():
	if Engine.is_editor_hint():
		if preview_definition != null:
			$Panel/Portrait.texture = preview_definition.full_body if preview_definition.full_body != null else preview_definition.portrait
		return
	LanguageSettings.language_changed.connect(_refresh_language)
	show()
	$Panel.visible = false

func play_unit(definition: UnitDefinition, link_count: int, skill_label: String = ""):
	if not enabled or definition == null:
		return
	current_definition = definition
	current_skill_label = skill_label
	current_link_count = link_count
	$Panel/Portrait.texture = definition.full_body if definition.full_body != null else definition.portrait
	$Panel/Name.text = tr(definition.display_name)
	$Panel/Skill.text = tr(skill_label if not skill_label.is_empty() else definition.skill_name)
	$Panel/Links.text = tr("Boss Skill") if definition.is_boss else tr("%d LINK") % link_count
	$Panel/Accent.color = definition.accent
	$Panel.visible = true
	playing = true
	$AnimationPlayer.speed_scale = playback_speed * combat_speed
	$AnimationPlayer.play("burst")
	await $AnimationPlayer.animation_finished
	$Panel.visible = false
	playing = false

func _refresh_language():
	if current_definition == null: return
	$Panel/Name.text = tr(current_definition.display_name)
	$Panel/Skill.text = tr(current_skill_label if not current_skill_label.is_empty() else current_definition.skill_name)
	$Panel/Links.text = tr("Boss Skill") if current_definition.is_boss else tr("%d LINK") % current_link_count

func clear():
	$AnimationPlayer.stop()
	$Panel.visible = false
	playing = false
