extends SceneTree
var failures := 0
var wait_finished := false
func check(ok: bool,label: String):
	if not ok: failures += 1; push_error(label)
func _initialize(): call_deferred("run")
func timed_wait(game):
	await game.wait_for_battle(0.8)
	wait_finished = true
func run():
	var game = load("res://scenes/battle/battle.tscn").instantiate()
	game.resume_campaign = false
	game.start_wave = 1
	game.progression_enabled = false
	root.add_child(game)
	await process_frame
	var menu = game.get_node("PauseMenu")
	var button = menu.get_node("SpeedButton")
	var touch = InputEventScreenTouch.new()
	touch.pressed = true
	touch.position = button.get_global_rect().get_center()
	root.push_input(touch.duplicate(),true)
	check(game.battle_speed==2 and button.text=="2x","Native touchscreen press toggles speed without mouse emulation")
	touch.pressed = false
	root.push_input(touch.duplicate(),true)
	touch.pressed = true
	button.pressed.emit()
	check(game.battle_speed==2,"Duplicate synthetic mouse press does not undo the native touch")
	while Time.get_ticks_msec()-menu._last_speed_request < 200: await process_frame
	touch.position = button.get_global_rect().get_center()
	root.push_input(touch.duplicate(),true)
	check(game.battle_speed==3 and button.text=="3x","Next real tap enables 3x")
	touch.pressed = false
	root.push_input(touch.duplicate(),true)
	var prior = Input.use_accumulated_input
	var model = game.units[0]
	# Use an open central tile: authored edge positions legitimately clamp
	# positive same-cell motion and randomized arrivals can block a neighbor.
	game.units = [model]
	game.board.blocked_cells.clear()
	model.p = Vector2i(2,4)
	game._sync_views()
	game._begin(model.p)
	check(not Input.use_accumulated_input,"Active drag bypasses accumulated input")
	var destination = game._center(model.p)+Vector2(9,7)
	game._drag_pointer_local(destination)
	var view = game._views[model.id]
	check(view.position.is_equal_approx(destination-Vector2.ONE*game.board.cell_size/2.0),"Native drag updates visible card immediately, before a process tick")
	var emulated = InputEventMouseButton.new()
	emulated.device = InputEvent.DEVICE_ID_EMULATION
	emulated.button_index = MOUSE_BUTTON_LEFT
	emulated.pressed = false
	game._input(emulated)
	check(game.dragging,"Emulated mouse release cannot release a native touch drag")
	game.cancel_drag_for_pause()
	check(Input.use_accumulated_input==prior,"Cancel restores previous input accumulation policy")
	# Use native event routing, not the cell-based helper: both fingers and
	# same-cell motion must update before any process tick.
	touch.index = 3
	touch.position = game.battlefield.to_global(game._center(model.p))
	touch.pressed = true
	root.push_input(touch.duplicate(),true)
	check(game.dragging and game._touch_index==3,"Native touch owns its drag")
	var motion := InputEventScreenDrag.new()
	motion.index = 3
	motion.position = touch.position+Vector2(12,8)
	root.push_input(motion,true)
	var expected: Vector2 = game.battlefield.to_local(motion.position)+game._grab_offset-Vector2.ONE*game.board.cell_size/2.0
	check(view.position.is_equal_approx(expected),"Actual native motion follows finger before rendering")
	var before: Vector2 = view.position
	motion.index = 4
	motion.position += Vector2(9,8)
	root.push_input(motion,true)
	game._flush_touch_drag_input()
	check(view.position==before,"Other finger cannot move the selected card during late flush")
	game.cancel_drag_for_pause()
	timed_wait(game)
	await create_timer(0.1).timeout
	game.set_battle_speed(2)
	await create_timer(0.46).timeout
	check(wait_finished,"Speed switch affects a wait already in progress")
	check(game.move_time==6 and Engine.time_scale==1,"Combat speed does not alter movement time or global time")
	game._begin(game.units[0].p)
	game.queue_free()
	await process_frame
	check(Input.use_accumulated_input==prior,"Scene exit restores input state")
	print("MOBILE NATIVE TOUCH / DIRECT DRAG / LIVE SPEED: %d failures" % failures)
	quit(1 if failures else 0)
