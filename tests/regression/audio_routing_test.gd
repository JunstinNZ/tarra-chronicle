extends SceneTree
var failures := 0
func check(ok: bool,label: String):
	if not ok:
		failures += 1
		push_error(label)
func _initialize(): call_deferred("run")
func peak(capture: AudioEffectCapture) -> float:
	var result: float = 0.0
	for frame in capture.get_buffer(capture.get_frames_available()):
		result = maxf(result,maxf(absf(frame.x),absf(frame.y)))
	return result
func run():
	var existed := FileAccess.file_exists("user://audio_settings.cfg")
	var original := FileAccess.get_file_as_bytes("user://audio_settings.cfg") if existed else PackedByteArray()
	var game = load("res://scenes/battle/battle.tscn").instantiate()
	game.progression_enabled = false
	# Exercise the same music routing used by shipped battles.
	game.get_node("Audio").battle_music_enabled = true
	game.advanced_ai_enabled = false
	# Reproduce a player accidentally/defaulting to Master before initialization.
	game.get_node("Audio/Music").bus = &"Master"
	game.get_node("Audio/HitSound").bus = &"Master"
	root.add_child(game)
	await process_frame
	var audio = game.get_node("Audio")
	var menu = game.get_node("PauseMenu")
	var music = menu.body.get_node("Tabs/Audio/Music")
	var effects = menu.body.get_node("Tabs/Audio/Effects")
	var old_music: float = audio.music_volume * 100
	var old_effects: float = audio.effects_volume * 100
	menu.open()
	check(audio.get_node("Music").bus==&"Music" and audio.get_node("HitSound").bus==&"SFX","Initialization repairs actual player routes")
	music.value = 80
	effects.value = 30
	var music_bus := AudioServer.get_bus_index("Music")
	var effects_bus := AudioServer.get_bus_index("SFX")
	check(is_equal_approx(db_to_linear(AudioServer.get_bus_volume_db(music_bus)),0.8),"Music slider sets 80 percent linear gain while paused")
	check(is_equal_approx(db_to_linear(AudioServer.get_bus_volume_db(effects_bus)),0.3),"Effects slider has independent gain")
	if DisplayServer.get_name() != "headless":
		var capture := AudioEffectCapture.new()
		capture.buffer_length = 1.0
		var effect_index := AudioServer.get_bus_effect_count(0)
		AudioServer.add_bus_effect(0,capture)
		await create_timer(1.1).timeout
		# Compare the same phrase after the fade, not different piano transients.
		root.get_node("MusicDirector/Player").seek(12.0)
		await create_timer(0.05).timeout
		capture.clear_buffer()
		await create_timer(0.2).timeout
		var loud := peak(capture)
		check(loud>0.0001,"Actual Master output contains BGM while paused")
		music.value = 20
		await create_timer(0.2).timeout
		# Compare the same phrase after the fade, not different piano transients.
		root.get_node("MusicDirector/Player").seek(12.0)
		await create_timer(0.05).timeout
		capture.clear_buffer()
		await create_timer(0.2).timeout
		var quiet := peak(capture)
		check(quiet>0 and quiet<loud*0.65,"Lower slider audibly attenuates real output samples")
		music.value = 0
		await create_timer(0.2).timeout
		# Compare the same phrase after the fade, not different piano transients.
		root.get_node("MusicDirector/Player").seek(12.0)
		await create_timer(0.05).timeout
		capture.clear_buffer()
		await create_timer(0.2).timeout
		check(peak(capture)<0.00001,"Zero music slider silences actual Master output")
		AudioServer.remove_bus_effect(0,effect_index)
	music.value = 0
	check(AudioServer.is_bus_mute(music_bus) and not AudioServer.is_bus_mute(effects_bus),"Muting music preserves effect settings")
	var saved := ConfigFile.new()
	check(saved.load("user://audio_settings.cfg")==OK and saved.get_value("audio","music")==0.0,"Mute setting is saved")
	music.value = 55
	check(not AudioServer.is_bus_mute(music_bus),"Increasing volume unmutes music")
	audio.set_volume(old_music,true)
	audio.set_volume(old_effects,false)
	menu.close()
	game.queue_free()
	await process_frame
	await create_timer(0.25).timeout
	if existed:
		var file=FileAccess.open("user://audio_settings.cfg",FileAccess.WRITE)
		file.store_buffer(original)
		file.close()
	else: DirAccess.remove_absolute("user://audio_settings.cfg")
	print("AUDIO ROUTING / SLIDERS / OUTPUT: %d failures" % failures)
	quit(1 if failures else 0)
