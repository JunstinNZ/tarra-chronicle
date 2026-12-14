extends SceneTree
var failures := 0
var enemy_finished := false
func check(ok: bool, label: String):
	if not ok: failures += 1; push_error(label)
func _initialize(): call_deferred("run")
func enemy_run(game):
	await game._enemy_turn()
	enemy_finished = true
func run():
	var game = load("res://scenes/battle/battle.tscn").instantiate()
	game.progression_enabled = false
	game.advanced_ai_enabled = false
	root.add_child(game)
	await process_frame
	game.cutins_enabled = false
	var menu = game.get_node("PauseMenu")
	for wave_index in range(4):
		game.wave = wave_index + 1
		game._spawn_wave()
		for unit in game.units:
			if not unit.enemy: continue
			var spawn_index = unit.id - 100
			var authored = game.waves[wave_index]
			var expected = authored.enemies[spawn_index].action_interval
			if spawn_index < authored.action_intervals.size() and authored.action_intervals[spawn_index] > 0:
				expected = authored.action_intervals[spawn_index]
			check(unit.action_in == expected, "Enemy countdown follows its authored override or definition")
	game._restart(false)
	var before = game.units.duplicate(true)
	game._begin(game.units[0].p)
	game._drag_to(Vector2i(2,5))
	menu.open()
	check(paused and not game.dragging and game.units[0].p == before[0].p, "Pause cancels uncommitted drag")
	var clock_before = game.clock
	await create_timer(0.2).timeout
	var rect = menu.get_node("Overlay/Panel").get_rect()
	check(rect.position.y >= 0 and rect.end.y <= root.get_visible_rect().size.y, "Pause panel and all actions fit the viewport")
	check(game.clock == clock_before, "Battle processing freezes during pause")
	check(not menu.body.has_node("Tabs/Battle Log"), "Player battle log is removed from pause menu")
	var audio = game.get_node("Audio")
	check(audio.get_node("Music").bus == &"Music", "BGM actually routes through the bus controlled by its slider")
	check(audio.get_node("HitSound").bus == &"SFX", "Hit sound routes separately through the effects slider")
	if DisplayServer.get_name() != "headless": check(audio.get_node("Music").playing, "Music continues during pause")
	check(audio.get_node("Music").stream.loop_mode == AudioStreamWAV.LOOP_FORWARD, "Music loops instead of stopping after one play")
	var old_music = audio.music_volume * 100
	var old_effects = audio.effects_volume * 100
	menu.body.get_node("Tabs/Audio/Music").value = 0
	check(AudioServer.is_bus_mute(AudioServer.get_bus_index("Music")), "Music slider works while paused")
	var config = ConfigFile.new()
	check(config.load("user://audio_settings.cfg") == OK and config.get_value("audio", "music") == 0, "Audio preferences persist")
	audio.set_volume(old_music, true)
	audio.set_volume(old_effects, false)
	var escape = InputEventKey.new()
	escape.keycode = KEY_ESCAPE
	escape.pressed = true
	menu._input(escape)
	check(not paused and not menu.overlay.visible, "Escape resumes")
	game.units = [game._unit(0,"Ally",Vector2i(5,7),false,100,20,0),game._unit(100,"Enemy",Vector2i(0,0),true,100,10,6)]
	game.units[0].def = 0
	game.units[1]["action_in"] = 1
	game.units[1]["action_interval"] = 3
	enemy_run(game)
	await create_timer(0.015).timeout
	game.busy = true
	menu.open()
	var frozen_position = game.units[1].p
	await create_timer(0.3).timeout
	check(not enemy_finished and game.units[1].p == frozen_position and game.units[0].hp == 100, "Awaited enemy movement/attack also freezes")
	check(menu.body.get_node("Restart").disabled, "Restart cannot invalidate a paused combat coroutine")
	menu.close()
	await create_timer(1.8).timeout
	check(enemy_finished and game.units[0].hp >= 89 and game.units[0].hp <= 91 and game.units[1].action_in == 3, "Enemy resumes once and resets interval")
	game.busy = false
	game.units = [game._unit(0,"Ally",Vector2i(2,2),false,100,20,0),game._unit(100,"Left",Vector2i(1,2),true,100,10,6),game._unit(101,"Right",Vector2i(3,2),true,100,10,6)]
	game.units[0].def = 0
	await game._enemy_turn()
	check(game.units[0].hp >= 78 and game.units[0].hp <= 82, "Enemies use only ordinary attacks, no pincer bonus")
	game.units[1]["action_in"] = 10
	game.units[2]["action_in"] = 10
	var hp = game.units[0].hp
	await game._enemy_turn()
	check(game.units[1].action_in == 9 and game.units[0].hp == hp, "Ten-turn intervals are supported")
	var before_overkill = game.units[0].hp
	game._hurt(0, 999, game.RED, {"caster":"Test", "action":"Overkill"})
	var text = FileAccess.get_file_as_string(game.recorder.log_path)
	check(text.contains('"actual_hp_loss":%d' % before_overkill) and text.contains('"hp_after":0') and text.contains('"caster":"Test"'), "Saved damage log contains source, actual damage and HP")
	var effect = game.effects_layer.get_child(game.effects_layer.get_child_count()-1)
	check(effect.get_node("DamageNumber").text == "999" and effect.z_index >= 50, "Actual damage numbers render above unit cards")
	game.queue_free()
	await process_frame
	await create_timer(0.15).timeout
	print("PAUSE / LOG / AUDIO / ENEMY CADENCE: %d failures" % failures)
	quit(1 if failures else 0)
