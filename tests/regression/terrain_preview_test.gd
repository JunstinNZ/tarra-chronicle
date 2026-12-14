extends SceneTree
var failures: int = 0
func check(ok: bool, label: String):
	if not ok: failures+=1; push_error(label)
func _initialize(): run.call_deferred()
func run():
	var game = load("res://scenes/battle/battle.tscn").instantiate()
	game.progression_enabled = false
	game.resume_campaign = false
	game.stage_number = 1
	root.add_child(game)
	await process_frame
	# Simulate a tool node retaining the previous string cache after a script reload.
	game.board._layout_signature = "old editor layout cache"
	game.board._process(0.0)
	check(game.board._layout_signature is Array, "Legacy string cache recovers without Array/String comparison")
	game.board._layout_signature = null
	game.board._process(0.0)
	check(game.board._layout_signature is Array, "Uninitialized reload cache recovers")
	for stage in game.campaign.stages:
		check(stage.terrain.is_empty() and stage.random_rock_count==0,"Authored stages deploy no rocks")
	check(game.board.terrain.is_empty() and game.board.get_node("Terrain").get_child_count()==0,"Real battle starts without terrain visuals")
	check(Vector2i(2,3) not in game.board.blocked_cells,"Former fixed rock no longer blocks movement or links")
	# Test the retained optional terrain system using a private resource only.
	game.active_stage = game.active_stage.duplicate()
	var optional_terrain: Array[TerrainPlacement] = [load("res://data/terrain/stage_001/rock.tres")]
	game.active_stage.terrain = optional_terrain
	game.active_stage.random_rock_count = 4
	game.active_stage.random_rock_template = load("res://data/terrain/stage_001/rock.tres")
	game._restart(false)
	check(game.board.terrain.size()==5,"five rocks in stage one")
	check(game.board.get_node("Terrain").get_child_count()==5,"five real terrain visuals")
	var rock := Vector2i(2,3)
	check(rock in game.board.blocked_cells,"rock blocks movement")
	check(not game._free(rock,1,-1),"AI and spawns cannot enter rock")
	game._begin(Vector2i(1,5))
	game._drag_to(Vector2i(0,5))
	game._drag_to(Vector2i(0,4))
	game._drag_to(rock)
	check(game.units[game._by_id(game.selected)].p!=rock,"drag cannot enter rock")
	game.cancel_drag_for_pause()
	check(game.board.terrain.all(func(tile): return tile.kind==TerrainPlacement.Kind.ROCK),"only rocks are deployed")
	check(TerrainLayout.connected(6,8,game.board.blocked_cells),"walkable field remains connected")
	for wave in range(1,6):
		game.start_wave = wave
		game._restart(false)
		check(game.board.terrain.size()==5,"terrain persists across wave entries")
		for unit in game.units:
			check(not Rect2i(unit.p,Vector2i.ONE*unit.size).has_point(rock),"spawn avoids rock including boss footprint")
	check(not TerrainLayout.pincer_safe(6,8,[Vector2i(4,0)]),"screenshot corner trap rejected")
	check(not TerrainLayout.pincer_safe(6,8,[Vector2i(2,3),Vector2i(3,2)]),"interior cross-blocked trap rejected")
	var layouts: Dictionary = {}
	for seed in range(1,101):
		var stage: StageDefinition = game.active_stage.duplicate()
		stage.terrain_seed = seed
		var rocks: Array[TerrainPlacement] = TerrainLayout.build(stage,game._party_setup,6,8)
		check(rocks.size()==5,"five rocks for test seed")
		var cells: Array = rocks.map(func(rock_tile): return rock_tile.cell)
		check(TerrainLayout.connected(6,8,cells),"connected layout for test seed")
		check(TerrainLayout.pincer_safe(6,8,cells),"all free cells keep pincer geometry")
		for cell in cells: check(cell.x>0 and cell.y>0 and cell.x<5 and cell.y<7,"no border rocks")
		# Validate every free tile against the actual PincerRules, not just the generator.
		for y in range(8):
			for x in range(6):
				var cell := Vector2i(x,y)
				if cell in cells: continue
				var defenders: Array = [{"id":100,"p":cell,"size":1,"hp":100,"enemy":true}]
				for side in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
					var neighbor: Vector2i = cell+side
					if Rect2i(Vector2i.ZERO,Vector2i(6,8)).has_point(neighbor) and neighbor not in cells:
						defenders.append({"id":defenders.size(),"p":neighbor,"size":1,"hp":100,"enemy":false})
				check(not PincerRules.build(defenders,false,6,8,cells).is_empty(),"actual pincer rules can attack each free cell")
		for entry in game._party_setup: check(entry.position not in cells,"party starts reserved")
		for data in stage.waves:
			for i in range(data.positions.size()):
				for y in range(data.enemies[i].footprint):
					for x in range(data.enemies[i].footprint): check(data.positions[i]+Vector2i(x,y) not in cells,"all authored enemy footprints reserved")
		var repeat: Array = TerrainLayout.build(stage,game._party_setup,6,8).map(func(tile): return tile.cell)
		check(cells==repeat,"seed reproduces layout")
		layouts[str(cells)] = true
	check(layouts.size()>1,"different seeds vary the layout")
	var piece = game.board.get_node("Terrain").get_child(0)
	check(piece.has_node("Side") and piece.has_node("Shadow") and piece.has_node("Surface"),"raised piece has editable layers")
	check(piece.get_node("Side").position.y>piece.get_node("Face").position.y,"side is below face")
	game.board.blocked_cells.append(Vector2i(5,7))
	game.active_stage = game.campaign.find_stage(2)
	game.stage_number = 2
	game.waves = game.active_stage.waves.duplicate()
	game.start_wave = 1
	game._restart(false)
	check(game.board.terrain.is_empty() and game.board.get_node("Terrain").get_child_count()==0,"no sample terrain on stage two")
	check(rock not in game.board.blocked_cells,"terrain rock clears on stage change")
	check(Vector2i(5,7) in game.board.blocked_cells,"manual obstacles preserved")
	game.queue_free()
	await process_frame
	print("TERRAIN PREVIEW: %d failures" % failures)
	quit(1 if failures else 0)
