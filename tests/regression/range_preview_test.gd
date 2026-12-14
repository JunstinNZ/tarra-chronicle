extends SceneTree
var failures := 0
var basic_complete := false
func perform_enemy(game, caster):
	await game._perform_basic(caster)
	basic_complete = true
func check(ok: bool, label: String):
	if not ok:
		failures += 1
		push_error(label)
func _initialize(): call_deferred("run")
func run():
	var game = load("res://scenes/battle/battle.tscn").instantiate()

	game.progression_enabled = false

	game.advanced_ai_enabled = false
	root.add_child(game)
	await process_frame
	# This fixture authors its own obstacle after establishing a clear pincer.
	var no_terrain: Array[TerrainPlacement] = []
	game.board.apply_terrain(no_terrain)
	game.board.blocked_cells.clear()
	var preview = game.range_preview
	var a = game._unit(0,"A",Vector2i(2,1),false,100,0,0)
	var b = game._unit(1,"B",Vector2i(2,3),false,100,0,1)
	var linker = game._unit(2,"Linker",Vector2i(0,1),false,100,0,2)
	var enemy = game._unit(100,"Enemy",Vector2i(2,2),true,1000,0,6)
	game.units = [a,b,linker,enemy]
	game._begin(a.p)
	preview.refresh()
	check(preview.connections.size() == 1, "Preview uses the real straight-link context")
	check(preview.markers.size() == 3 and preview.markers.filter(func(m): return m.attacker).size() == 2, "Two Attackers and one Linker marked")
	check(preview.areas.size() == 3, "Attackers preview hits and a Cleric Linker previews recovery")
	check(preview.areas.any(func(area): return enemy.p in area.cells), "Preview includes the pincered victim")
	check(preview.pulse_targets.size() >= 3, "Real participants and recipients receive hollow target pulses")
	preview._process(0.016)
	var builds: int = preview.geometry_rebuilds
	var pulse_before: float = preview.pulse_elapsed
	for frame in range(60): preview._process(0.016)
	check(preview.geometry_rebuilds == builds, "Unchanged formation reuses targeting while dragging")
	check(preview.pulse_elapsed > pulse_before, "Cached targets still animate every frame")
	linker.dominated = true
	preview._process(0.016)
	check(preview.connections.is_empty(), "Domination invalidates cached linker eligibility")
	linker.dominated = false
	preview._process(0.016)
	check(preview.connections.size() == 1, "Released linker reconnects without a manual refresh")
	linker.p = Vector2i(0,0)
	preview._process(0.016)
	check(preview.connections.is_empty(), "Moving a linker invalidates targeting")
	linker.p = Vector2i(0,1)
	preview._process(0.016)
	game.board.blocked_cells.append(Vector2i(1,1))
	preview._process(0.016)
	check(preview.connections.is_empty(), "Obstacles interrupt preview links exactly like real links")
	game.board.blocked_cells.clear()
	game.dragging = false
	preview.refresh()
	check(preview.areas.is_empty() and preview.connections.is_empty(), "Dropping clears the preview without a movement trail")
	enemy.atk = 20
	perform_enemy(game, enemy)
	check(preview.areas.size() == 1 and preview.action_color == preview.enemy_color, "Enemy action displays a red range")
	check(preview.action_cells == BasicAttackRules.cells(enemy,6,8), "Enemy range matches its own role")
	check(a.hp == 100 and not basic_complete, "Red warning is visible before actual damage")
	game.get_node("PauseMenu").open()
	await create_timer(0.2).timeout
	check(a.hp == 100 and not basic_complete and not preview.action_cells.is_empty(), "Pause freezes the actual enemy warning and damage")
	game.get_node("PauseMenu").close()
	await create_timer(0.7).timeout
	check(a.hp < 100 and basic_complete, "Enemy damage follows the readable warning after resume")
	check(preview.areas.is_empty(), "Completed enemy action clears its overlay")
	preview.begin_action(linker)
	check(preview.action_color == preview.heal_color, "Allied Cleric range uses recovery color")
	preview.clear_action()
	var speed_button = game.get_node("PauseMenu/SpeedButton")
	speed_button.pressed.emit()
	check(game.battle_speed == 2 and speed_button.text == "2x", "Visible speed button enables 2x")
	check(Engine.time_scale == 1.0 and game.move_time == 6.0, "Speed does not alter global time or drag budget")
	check(game.cutin.combat_speed == 2 and game.effects_layer.playback_speed == 2, "Speed reaches cut-ins and combat effects")
	var start = Time.get_ticks_msec()
	await game.wait_for_battle(0.4)
	var fast = Time.get_ticks_msec()-start
	speed_button.pressed.emit()
	check(game.battle_speed==3 and speed_button.text=="3x", "Third combat speed is available")
	await game.wait_for_battle(0.6)
	speed_button.pressed.emit()
	start = Time.get_ticks_msec()
	await game.wait_for_battle(0.4)
	var normal = Time.get_ticks_msec()-start
	check(normal > fast * 1.4 and speed_button.text == "1x", "Combat waits run faster at 2x and toggle back")
	game._begin(a.p)
	game.moved = true
	game.set_battle_speed(2)
	game.remaining = 6
	game._process(0.5)
	check(is_equal_approx(game.remaining,5.5), "At 2x, movement still consumes actual elapsed time")
	game.get_node("PauseMenu").open()
	preview.refresh()
	check(not game.dragging and preview.connections.is_empty(), "Pause cancels drag and stale links")
	game.get_node("PauseMenu").close()
	game.queue_free()
	await process_frame
	print("RANGE PREVIEW / COMBAT SPEED: %d failures" % failures)
	quit(1 if failures else 0)
