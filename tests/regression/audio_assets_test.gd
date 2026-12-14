extends SceneTree
var failures := 0
var heard: Array[StringName] = []
func check(ok: bool,label: String):
	if not ok: failures += 1; push_error(label)
func _initialize(): call_deferred("run")
func run():
	var game = load("res://scenes/battle/battle.tscn").instantiate()
	game.resume_campaign = false
	game.stage_number = 1
	game.start_wave = 1
	game.progression_enabled = false
	root.add_child(game)
	await process_frame
	var audio = game.get_node("Audio")
	audio.effect_requested.connect(func(key): heard.append(key))
	check(audio.battle_music_enabled,"Shipped battles enable the selected tactical BGM")
	var bgm = audio.get_node("Music").stream
	check(bgm is AudioStreamOggVorbis and bgm.resource_path.ends_with("chasing_daylight.ogg") and bgm.loop,"Tactical BGM is the actual looping scene stream")
	check(bgm.get_length()>20.0,"Full piano battle recording was imported")
	check(audio.get_node("Effects").get_child_count()==12,"All twelve effects are real Inspector-editable players")
	for player in audio.get_node("Effects").get_children():
		check(player.stream.resource_path.begins_with("res://assets/audio/sfx_v3/"),"Every SFX family uses the replacement library: "+player.name)
		check(player.stream != null and player.bus==&"SFX" and player.max_polyphony==3,"Effect stream/routing/polyphony: "+player.name)
		if player.stream is AudioStreamRandomizer:
			check(player.stream.streams_count==3,"Every SFX family provides three variants")
			for index in range(player.stream.streams_count):
				var sample: AudioStreamWAV = player.stream.get_stream(index)
				check(sample!=null and sample.loop_mode==AudioStreamWAV.LOOP_DISABLED,"Impact variants never loop")
		else:
			check(player.stream.loop_mode==AudioStreamWAV.LOOP_DISABLED,"Effects never loop")
	check(audio.effect_for({"weapon":SkillDefinition.Weapon.AXE})==&"axe_impact","Axe has its own sound")
	check(audio.effect_for({"element":SkillDefinition.Element.WATER})==&"water_pulse","Water has its own sound")
	game._begin(game.units[0].p)
	check(&"unit_pickup" in heard,"Real drag start requests the pickup sound")
	game._hurt(game.units[0].id,1,game.RED,{"sound":&"sword_slash"})
	check(&"sword_slash" in heard,"Actual damage requests the supplied attack sound")
	check(not audio.play_effect(&"sword_slash"),"Rapid multi-target duplicate sounds are limited")
	game.get_node("PauseMenu").open()
	check(not audio.play_effect(&"fire_burst"),"Combat sounds cannot start while paused")
	check(audio.play_effect(&"ui_confirm"),"UI sounds remain available while paused")
	check(audio.get_node("Effects/fire_burst").process_mode==Node.PROCESS_MODE_PAUSABLE,"Playing combat audio freezes with battle")
	game.get_node("PauseMenu").close()
	if DisplayServer.get_name() != "headless":
		var music_bus = AudioServer.get_bus_index("Music")
		var sfx_bus = AudioServer.get_bus_index("SFX")
		var music_muted = AudioServer.is_bus_mute(music_bus)
		var effects_muted = AudioServer.is_bus_mute(sfx_bus)
		AudioServer.set_bus_mute(music_bus,true)
		AudioServer.set_bus_mute(sfx_bus,false)
		var capture = AudioEffectCapture.new()
		capture.buffer_length = 1.0
		var effect_index = AudioServer.get_bus_effect_count(0)
		AudioServer.add_bus_effect(0,capture)
		await create_timer(0.5).timeout
		capture.clear_buffer()
		audio.play_effect(&"ui_confirm")
		await create_timer(0.15).timeout
		var peak = 0.0
		for frame in capture.get_buffer(capture.get_frames_available()): peak = maxf(peak,maxf(absf(frame.x),absf(frame.y)))
		check(peak > 0.0001,"Installed effect produces actual Master output samples")
		AudioServer.set_bus_mute(sfx_bus,true)
		await create_timer(0.2).timeout
		capture.clear_buffer()
		audio.play_effect(&"ui_cancel")
		await create_timer(0.15).timeout
		peak = 0.0
		for frame in capture.get_buffer(capture.get_frames_available()): peak = maxf(peak,maxf(absf(frame.x),absf(frame.y)))
		check(peak < 0.00001,"SFX mute silences actual installed effects")
		AudioServer.set_bus_mute(sfx_bus,false)
		for player in audio.get_node("Effects").get_children():
			for other in audio.get_node("Effects").get_children(): other.stop()
			await create_timer(0.12).timeout
			capture.clear_buffer()
			check(audio.play_effect(StringName(player.name)),"Replacement effect request succeeds: "+player.name)
			await create_timer(0.12).timeout
			peak = 0.0
			for frame in capture.get_buffer(capture.get_frames_available()): peak = maxf(peak,maxf(absf(frame.x),absf(frame.y)))
			check(peak > 0.0001 and peak < 0.999,"Each replacement family produces unclipped Master samples: "+player.name)
		AudioServer.remove_bus_effect(0,effect_index)
		AudioServer.set_bus_mute(music_bus,music_muted)
		AudioServer.set_bus_mute(sfx_bus,effects_muted)
	game.queue_free()
	await process_frame
	await create_timer(0.2).timeout
	print("INSTALLED BGM / EFFECT EVENTS: %d failures" % failures)
	quit(1 if failures else 0)
