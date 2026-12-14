extends SceneTree

var failures = 0
var checks = 0
var game

func check(condition: bool, label: String):
	checks += 1
	if condition:
		print("PASS: " + label)
	else:
		failures += 1
		printerr("FAIL: " + label)

func _initialize():
	call_deferred("run")

func setup(positions: Array, enemies: Array = [], obstacles: Array[Vector2i] = []):
	game._restart(false)
	# This fixture supplies its own obstacles, independent of authored random terrain.
	var empty_terrain: Array[TerrainPlacement] = []
	game.board.apply_terrain(empty_terrain)
	game.board.blocked_cells = obstacles
	game.units.clear()
	for i in range(positions.size()):
		game.units.append(game._unit(i, "Ally", positions[i], false, 500, 5, i))
	for i in range(enemies.size()):
		game.units.append(game._unit(100 + i, "Enemy", enemies[i], true, 1000, 0, 6))
	game._sync_views()
	for u in game.units:
		game._views[u.id].position = Vector2(u.p) * game.board.cell_size

func run():
	game = load("res://scenes/battle/battle.tscn").instantiate()
	game.progression_enabled = false
	game.advanced_ai_enabled = false
	root.add_child(game)
	game.cutins_enabled = false
	var cell: float = game.board.cell_size
	check(GridMovement.crossed_cells(Vector2(41, 41), Vector2(287, 41), cell) == [Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0)], "Fast horizontal pointer visits every crossed cell")
	check(GridMovement.crossed_cells(Vector2(41, 41), Vector2(287, 287), cell) == [Vector2i(1, 1), Vector2i(2, 2), Vector2i(3, 3)], "Diagonal pointer follows diagonal cells")
	check(GridMovement.crossed_cells(Vector2(287, 287), Vector2(41, 41), cell) == [Vector2i(2, 2), Vector2i(1, 1), Vector2i(0, 0)], "Reverse diagonal path follows same cells")
	check(GridMovement.crossed_cells(Vector2(41, 41), Vector2(70, 60), cell).is_empty(), "Movement inside a cell does not change grid occupancy")
	check(GridMovement.crossed_cells(Vector2(41, 41), Vector2(287, 205), cell) == [Vector2i(1, 0), Vector2i(1, 1), Vector2i(2, 1), Vector2i(2, 2), Vector2i(3, 2)], "Unequal-axis motion follows the real line rather than a Manhattan shortcut")
	setup([Vector2i(1, 5), Vector2i(4, 5)])
	var press_local = game._center(Vector2i(1, 5)) + Vector2(-15, 10)
	var press = game.battlefield.to_global(press_local)
	game._begin_pointer(press)
	check(game._grab_offset.distance_to(Vector2(15, -10)) < 0.001, "Grab offset is preserved under the authored board transform")
	game._drag_pointer(game.battlefield.to_global(press_local + Vector2(25, 6)))
	check(game.units[0].p == Vector2i(1, 5), "Small pointer motion keeps logical cell")
	var view = game._views[0]
	check(view.drag_target_position.distance_to(Vector2(107, 416)) < 0.001, "Selected card follows exact pixels within a cell")
	check(view.z_index == 20, "Dragged card renders above the other cards")
	var initial_position: Vector2 = view.position
	view._process(1.0 / 60)
	check(view.position.is_equal_approx(view.drag_target_position), "Held card follows the pointer without an extra interpolation frame")
	view.position = initial_position
	for i in range(3):
		view._process(1.0 / 30)
	var at_30: Vector2 = view.position
	view.position = initial_position
	for i in range(6):
		view._process(1.0 / 60)
	check(view.position.distance_to(at_30) < 0.001, "Pointer smoothing is consistent at 30 and 60 FPS")
	game._drag_to(Vector2i(4, 5))
	check(game.units[0].p == Vector2i(4, 5) and game.units[1].p == Vector2i(3, 5), "Fast drag swaps allies along its path")
	check(game._views[1].target_position == Vector2(246, 410), "Displaced ally animates toward its new cell")
	setup([Vector2i(1, 1), Vector2i(2, 2)], [Vector2i(2, 1)])
	game._begin(Vector2i(1, 1))
	game._drag_to(Vector2i(2, 2))
	check(game.units[0].p == Vector2i(2, 2) and game.units[1].p == Vector2i(1, 1), "Diagonal swaps work when one flank is open")
	setup([Vector2i(1, 1)], [Vector2i(2, 1), Vector2i(1, 2)])
	game._begin(Vector2i(1, 1))
	game._drag_to(Vector2i(2, 2))
	check(game.units[0].p == Vector2i(1, 1), "Two blocked flanks prevent diagonal corner cutting")
	setup([Vector2i(1, 3)], [Vector2i(3, 3)])
	game._begin(Vector2i(1, 3))
	game._drag_to(Vector2i(5, 3))
	check(game.units[0].p == Vector2i(2, 3), "Fast pointer does not tunnel through an enemy")
	check(game._drag_center.x <= game._center(Vector2i(2, 3)).x, "Visual card remains on near side of blocking enemy")
	game._drag_to(Vector2i(1, 3))
	check(game.units[0].p == Vector2i(1, 3), "Pointer can retreat after hitting a blocker")
	setup([Vector2i(1, 3)], [], [Vector2i(2, 3)])
	game._begin(Vector2i(1, 3))
	game._drag_to(Vector2i(4, 3))
	check(game.units[0].p == Vector2i(1, 3), "Obstacle blocks continuous drag")
	game._drag_pointer_local(Vector2(-1000, 287))
	check(game.units[0].p == Vector2i(0, 3) and game._drag_center.x >= cell / 2, "Pointer outside board is constrained to board bounds")
	setup([Vector2i(1, 5)])
	var touch = InputEventScreenTouch.new()
	touch.index = 0
	touch.pressed = true
	touch.position = game.battlefield.to_global(game._center(Vector2i(1, 5)))
	game._unhandled_input(touch)
	var other_finger = InputEventScreenDrag.new()
	other_finger.index = 1
	other_finger.position = game.battlefield.to_global(game._center(Vector2i(5, 5)))
	game._input(other_finger)
	check(game.units[0].p == Vector2i(1, 5), "Second finger cannot redirect the active drag")
	var active_finger = InputEventScreenDrag.new()
	active_finger.index = 0
	active_finger.position = game.battlefield.to_global(game._center(Vector2i(2, 5)))
	game._input(active_finger)
	check(game.units[0].p == Vector2i(2, 5), "Active finger drives continuous drag")
	setup([Vector2i(1, 5)], [Vector2i(5, 0)])
	game._begin(Vector2i(1, 5))
	game._drag_pointer_local(game._center(Vector2i(2, 5)) + Vector2(15, 8))
	game._release()
	check(game.busy and not game.dragging and not game._views[0].is_dragged, "Release starts settling before combat and clears drag mode")
	while game.busy:
		await process_frame
	check(game._views[0].position.distance_to(Vector2(2, 5) * cell) < 0.3, "Released card settles at the logical cell center")
	check(game._views[0].z_index == 0, "Released card restores normal draw order")
	setup([Vector2i(1, 5)], [Vector2i(5, 0)])
	game._begin(Vector2i(1, 5))
	var release = InputEventMouseButton.new()
	release.button_index = MOUSE_BUTTON_LEFT
	release.pressed = false
	release.position = Vector2(600, 40)
	game._input(release)
	check(not game.dragging and game.busy, "Release over the HUD ends the captured drag")
	while game.busy:
		await process_frame
	setup([Vector2i(1, 5)], [Vector2i(5, 0)])
	game._begin(Vector2i(1, 5))
	game._drag_to(Vector2i(2, 5))
	game.remaining = 0.001
	game._process(1.0 / 60)
	check(not game.dragging and game.busy, "Movement timer expiry also settles and releases the card")
	while game.busy:
		await process_frame
	game.queue_free()
	print("RESULT: %d checks, %d failures" % [checks, failures])
	await create_timer(0.25).timeout
	quit(1 if failures else 0)
