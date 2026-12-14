extends Node

signal effect_requested(key: StringName)

@export var battle_music_enabled: bool = true
@export var boss_music: AudioStream

@export_range(0.03, 0.3, 0.01) var effect_cooldown: float = 0.09
var _effect_times: Dictionary = {}

@export_range(0.0, 1.0) var music_volume: float = 0.45
@export_range(0.0, 1.0) var effects_volume: float = 0.7

func _ready():
	for bus in ["Music", "SFX"]:
		if AudioServer.get_bus_index(bus) < 0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, bus)
	# Bind after ensuring the buses exist; a missing bus otherwise falls back to Master.
	$Music.bus = &"Music"
	$HitSound.bus = &"SFX"
	for player in $Effects.get_children(): player.bus = &"SFX"
	_connect_ui.call_deferred()
	var settings = ConfigFile.new()
	if settings.load("user://audio_settings.cfg") == OK:
		music_volume = clampf(settings.get_value("audio", "music", music_volume), 0, 1)
		effects_volume = clampf(settings.get_value("audio", "effects", effects_volume), 0, 1)
	apply_volumes()
	# Headless regression runs have no audio device to preview.
	MusicDirector.play_track($Music.stream if battle_music_enabled else null)

func apply_volumes():
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Music"), linear_to_db(maxf(0.0001, music_volume)))
	AudioServer.set_bus_mute(AudioServer.get_bus_index("Music"), music_volume == 0)
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("SFX"), linear_to_db(maxf(0.0001, effects_volume)))
	AudioServer.set_bus_mute(AudioServer.get_bus_index("SFX"), effects_volume == 0)

func set_volume(value: float, music: bool):
	if music: music_volume = value / 100.0
	else: effects_volume = value / 100.0
	apply_volumes()
	var settings = ConfigFile.new()
	settings.set_value("audio", "music", music_volume)
	settings.set_value("audio", "effects", effects_volume)
	settings.save("user://audio_settings.cfg")

func _exit_tree():
	$Music.stop()
	$HitSound.stop()
	for player in $Effects.get_children(): player.stop()

func play_effect(key: StringName) -> bool:
	var player = get_node_or_null("Effects/" + String(key)) as AudioStreamPlayer
	if player == null or player.stream == null or not player.can_process(): return false
	var now = Time.get_ticks_msec()
	if now - int(_effect_times.get(key, -10000)) < effect_cooldown * 1000: return false
	_effect_times[key] = now
	effect_requested.emit(key)
	# Tests inspect requests without opening a nonexistent headless audio device.
	if DisplayServer.get_name() != "headless": player.play()
	return true

func effect_for(caster: Dictionary, skill: SkillDefinition = null) -> StringName:
	if skill != null and skill.effect == SkillDefinition.Effect.HEAL: return &"holy_heal"
	var element = skill.element if skill != null else SkillDefinition.Element.NONE
	var weapon = skill.weapon if skill != null else SkillDefinition.Weapon.NONE
	if element == SkillDefinition.Element.NONE: element = caster.get("element", SkillDefinition.Element.NONE)
	if weapon == SkillDefinition.Weapon.NONE: weapon = caster.get("weapon", SkillDefinition.Weapon.NONE)
	match element:
		SkillDefinition.Element.FIRE: return &"fire_burst"
		SkillDefinition.Element.WATER: return &"water_pulse"
		SkillDefinition.Element.LIGHTNING: return &"lightning_crack"
		SkillDefinition.Element.HOLY: return &"holy_heal"
	match weapon:
		SkillDefinition.Weapon.AXE: return &"axe_impact"
		SkillDefinition.Weapon.BOW: return &"arrow_release"
	return &"sword_slash"

func _connect_ui():
	for button in get_parent().find_children("*", "BaseButton", true, false):
		button.pressed.connect(_ui_pressed.bind(String(button.name)))

func _ui_pressed(button_name: String):
	play_effect(&"ui_cancel" if button_name in ["Resume", "Close", "Back", "BackToBattle"] else &"ui_confirm")

func select_wave_music():
	if not battle_music_enabled:
		MusicDirector.play_track(null)
		return
	var boss := false
	for definition in get_parent().waves[get_parent().wave-1].enemies:
		if definition.is_boss: boss = true
	MusicDirector.play_track(boss_music if boss and boss_music != null else $Music.stream)
