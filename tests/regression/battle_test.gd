extends SceneTree

var failures = 0

func check(value, label):
	if not value:
		failures += 1
		printerr("FAIL: " + label)
	else:
		print("PASS: " + label)

func _initialize():
	call_deferred("run")

func run():
	var game = load("res://scenes/battle/battle.tscn").instantiate()
	game.progression_enabled = false
	game.advanced_ai_enabled = false
	root.add_child(game)
	await process_frame
	clear_terrain(game)
	check(game.units.size() == 6 + game.waves[0].enemies.size(), "Six allies and every authored first-wave enemy")
	check(game.has_node("Battlefield/Board/Tiles/Tile_5_7"), "Board tiles exist as editable scene nodes")
	check(game.has_node("Battlefield/Units/Party/Kain/Visuals/Portrait"), "Unit graphics exist as scene nodes")
	check(not game.has_node("BattleHUD/Layout/Actions"), "Battlefield has no bottom action buttons")
	check(game.cutin.get_node("AnimationPlayer").has_animation("burst"), "Cutin animation is editable in AnimationPlayer")
	game._begin(Vector2i(1, 5))
	game._drag_to(Vector2i(4, 5))
	check(game.units[0].p == Vector2i(4, 5), "Drag follows adjacent cells")
	check(game.units[1].p == Vector2i(3, 5), "Allies swap positions")
	game.dragging = false
	game._undo()
	check(game.units[0].p == Vector2i(1, 5), "Undo restores board")
	game.units = [game._unit(0, "A", Vector2i(1, 2), false, 100, 24, 0), game._unit(1, "B", Vector2i(3, 2), false, 100, 24, 1), game._unit(2, "C", Vector2i(1, 3), false, 100, 24, 2), game._unit(100, "E", Vector2i(2, 2), true, 40, 10, 6)]
	check(game._pairs(game.units[3], false).size() == 1, "Horizontal pincer")
	check(game._chain([0, 1], false).size() == 3, "Adjacent healer joins chain")
	var pincer_setup = game.units.duplicate(true)
	game.units = [game._unit(0, "A", Vector2i(0, 4), false, 100, 24, 0), game._unit(1, "B", Vector2i(5, 4), false, 100, 24, 1), game._unit(2, "C", Vector2i(5, 0), false, 100, 24, 2)]
	check(game._chain([0], false).size() == 2, "Remote straight link does not automatically turn a corner")
	check(game._chain([0, 1], false).size() == 3, "Linked participants are not double counted")
	game.units.append(game._unit(100, "Blocker", Vector2i(3, 4), true, 100, 10, 6))
	check(game._chain([0], false) == [0], "Enemy interrupts link and relay")
	game.units[3].hp = 0
	check(game._chain([0], false).size() == 2, "Defeated enemy no longer blocks links")
	game.units = [game._unit(0, "A", Vector2i(0, 0), false, 100, 24, 0), game._unit(1, "B", Vector2i(2, 2), false, 100, 24, 1)]
	check(game._chain([0], false).size() == 1, "Diagonal unit does not join link")
	game.units = [game._unit(0, "A", Vector2i(0, 3), false, 100, 24, 0), game._unit(1, "B", Vector2i(5, 3), false, 100, 24, 1), game._unit(100, "Boss", Vector2i(2, 2), true, 650, 28, 8, 2)]
	check(game._chain([0], false).size() == 1, "Every cell of 2x2 boss blocks links")
	game.units = pincer_setup
	game._begin(Vector2i(1, 2))
	game._drag_to(Vector2i(3, 2))
	check(game.units[0].p == Vector2i(1, 2), "Enemy blocks player movement")
	game.dragging = false
	game._restart(true)
	clear_terrain(game)
	# Retained legacy dragon telegraph behavior is tested independently of live boss content.
	game.units[6] = game._from_definition(100,game.unit_catalog[8],Vector2i(2,1),true)
	var boss = game.units[6]
	check(game._at(Vector2i(3, 2)) == 6, "Boss occupies all four cells")
	check(not game._free(Vector2i(5, 7), 2, 100), "Boss footprint remains in bounds")
	check(game._boss_cells(boss).size() == 16, "Vertical two-column telegraph")
	game.turn = 2
	check(game._boss_cells(boss).size() == 12, "Horizontal two-row telegraph")
	boss.hp = int(boss.max_hp / 2.0)
	game.turn = 3
	check(game._boss_cells(boss).size() == 48, "Enraged meteor telegraph")
	game.units = [game._unit(100, "Boss", Vector2i(2, 2), true, 650, 28, 8, 2), game._unit(0, "A", Vector2i(1, 2), false, 100, 24, 0), game._unit(1, "B", Vector2i(4, 2), false, 100, 24, 1), game._unit(2, "C", Vector2i(2, 1), false, 100, 24, 2), game._unit(3, "D", Vector2i(2, 4), false, 100, 24, 3)]
	check(game._pairs(game.units[0], false).size() == 2, "Boss horizontal and vertical pincers span footprint")
	game.units = game.units.filter(func(u): return not u.enemy)
	game.wave = 5
	check(game._check_end() and game.ended, "Final boss defeat ends in victory")
	game._restart(false)
	clear_terrain(game)
	game.units = game.units.filter(func(u): return u.enemy)
	check(game._check_end() and game.ended, "Party defeat ends battle")
	game._restart(false)
	clear_terrain(game)
	game.units = [game._unit(100, "Enemy", Vector2i(0, 0), true, 100, 20, 6), game._unit(0, "Ally", Vector2i(5, 7), false, 100, 20, 0)]
	var paths = game._reachable(game.units[0])
	check(paths.has(Vector2i(4, 7)) and paths[Vector2i(4, 7)].size() == 11, "Enemy can cross whole board without teleporting")
	check(not paths.has(Vector2i(5, 7)), "Enemy paths cannot occupy ally cell")
	check(game._ai_score(game.units[0], Vector2i(4, 7)) > game._ai_score(game.units[0], Vector2i(0, 0)), "Enemy prefers threatening an ally")
	game.units = [game._unit(0, "A", Vector2i(1, 2), false, 100, 60, 0), game._unit(1, "B", Vector2i(3, 2), false, 100, 60, 1), game._unit(100, "E", Vector2i(2, 2), true, 40, 10, 6)]
	game.units[0].role = UnitDefinition.Role.AXE
	game.wave = 1
	await game._resolve_turn()
	check(game.wave == 2, "Cleared wave advances")
	check(game.units[game._by_id(0)].p == Vector2i(1, 2) and game.units[game._by_id(1)].p == Vector2i(3, 2), "Wave transition preserves allied combat positions")
	check(game.units.filter(func(u): return u.enemy).size() == 3, "Occupied preferred spawn does not omit arriving enemies")
	for u in game.units:
		check(game._at(u.p) == game._by_id(u.id), "Wave spawns do not overlap")
	game._restart(false)
	clear_terrain(game)
	game.units = game.units.filter(func(u): return not u.enemy)
	var retained_positions = [Vector2i(1, 2), Vector2i(4, 2), Vector2i(2, 0), Vector2i(5, 0), Vector2i(0, 0), Vector2i(2, 1)]
	for i in range(game.units.size()):
		game.units[i].p = retained_positions[i]
		game.units[i].visual = Vector2(retained_positions[i])
		game.units[i].hp -= 30
	var prior_state = game.units.duplicate(true)
	game.snapshot = {"units": prior_state.duplicate(true), "wave": game.wave, "turn": game.turn}
	for next_wave in range(2, 6):
		game.units = game.units.filter(func(u): return not u.enemy)
		game._check_end()
		check(game.wave == next_wave, "Continuous campaign reaches wave %d" % next_wave)
		for ally in game.units.filter(func(u): return not u.enemy):
			check(ally.p == retained_positions[ally.id] and ally.visual == Vector2(retained_positions[ally.id]), "Wave %d preserves ally %d position and motion state" % [next_wave, ally.id])
		var enemies = game.units.filter(func(u): return u.enemy)
		check(enemies.size() == game.waves[next_wave - 1].enemies.size(), "Wave %d spawns entire enemy roster" % next_wave)
		for enemy in enemies:
			check(game._inside(enemy.p, enemy.size), "Arriving enemy footprint is in bounds")
			for y in range(enemy.size):
				for x in range(enemy.size):
					check(game._at(enemy.p + Vector2i(x, y)) == game._by_id(enemy.id), "Arriving enemy footprint does not overlap allies or enemies")
	game._undo()
	check(game.wave == 1 and game.units == prior_state, "Undo across wave transitions restores positions, health and roster")
	game._restart(false)
	clear_terrain(game)
	check(game.units[0].p == Vector2i(1, 5), "Restart still restores starting formation")
	game._restart(true)
	clear_terrain(game)
	await game._enemy_turn()
	check(game.units.size() > 0, "Boss movement and effects run")
	game._restart(false)
	clear_terrain(game)
	game.units = [game._unit(0, "A", Vector2i(1, 2), false, 100, 10, 0), game._unit(1, "B", Vector2i(3, 2), false, 100, 10, 1), game._unit(2, "C", Vector2i(1, 7), false, 60, 10, 2), game._unit(100, "E", Vector2i(2, 2), true, 1000, 0, 6)]
	game.units[2].hp = 20
	await game._resolve_turn()
	check(game.combat_log.filter(func(entry): return entry.kind == "attack" and entry.caster == 2).is_empty(), "Remote Holy participant does not deal a physical attack")
	check(game.units[game._by_id(2)].hp == 20, "Holy does not heal itself or units outside its pattern")
	check(not game.cutin.playing and not game.cutin.get_node("Panel").visible, "Cutin sequence completes and hides")
	var edited_game = load("res://scenes/battle/battle.tscn").instantiate()
	edited_game.progression_enabled = false
	edited_game.advanced_ai_enabled = false
	var edited_unit = edited_game.get_node("Battlefield/Units/Party/Kain")
	var edited_definition = edited_unit.definition.duplicate()
	edited_definition.max_hp = 240
	edited_definition.attack = 55
	edited_unit.definition = edited_definition
	edited_unit.grid_position = Vector2i(0, 5)
	edited_game.get_node("Battlefield/Board").cell_size = 64
	root.add_child(edited_game)
	await process_frame
	check(edited_game.units[0].max_hp == 240 and edited_game.units[0].atk == 55, "Inspector resource edits drive runtime stats")
	check(edited_game.units[0].p == Vector2i(0, 5), "Inspector grid position drives starting formation")
	check(edited_game.board.get_node("Tiles/Tile_5_7").position == Vector2(322, 450), "Inspector cell size updates real tile layout")
	check(edited_game._cell(edited_game.battlefield.to_global(edited_game._center(Vector2i(3, 4)))) == Vector2i(3, 4), "Input respects edited board transform and cell size")
	check(edited_game._views[0].get_node("Visuals/Portrait").texture == edited_definition.portrait, "Board portrait uses edited unit definition")
	edited_game.queue_free()
	print("RESULT: %d failures" % failures)
	game.queue_free()
	await create_timer(0.25).timeout
	quit(1 if failures else 0)

func clear_terrain(game):
	# Fixed geometry fixtures are independent of the authored random rock layout.
	var empty: Array[TerrainPlacement] = []
	game.board.apply_terrain(empty)
