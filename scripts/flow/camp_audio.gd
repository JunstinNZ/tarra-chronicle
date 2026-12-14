extends Node
var music_volume: float = 0.45
var effects_volume: float = 0.7
func _ready():
	var settings = ConfigFile.new()
	if settings.load("user://audio_settings.cfg")==OK:
		music_volume = clampf(float(settings.get_value("audio","music",0.45)),0.0,1.0)
		effects_volume = clampf(float(settings.get_value("audio","effects",0.7)),0.0,1.0)
	_apply()
func set_volume(value: float, music: bool):
	if music: music_volume = clampf(value/100.0,0.0,1.0)
	else: effects_volume = clampf(value/100.0,0.0,1.0)
	_apply()
	var settings = ConfigFile.new()
	settings.set_value("audio","music",music_volume)
	settings.set_value("audio","effects",effects_volume)
	settings.save("user://audio_settings.cfg")
func _apply():
	for bus_name in ["Music","SFX"]:
		var bus = AudioServer.get_bus_index(bus_name)
		if bus<0:
			AudioServer.add_bus()
			bus = AudioServer.bus_count-1
			AudioServer.set_bus_name(bus,bus_name)
		var volume = music_volume if bus_name=="Music" else effects_volume
		AudioServer.set_bus_volume_db(bus,linear_to_db(maxf(0.0001,volume)))
		AudioServer.set_bus_mute(bus,volume==0.0)
