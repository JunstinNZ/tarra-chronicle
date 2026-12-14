extends SceneTree

var game
var failures = 0
var checks = 0

func check(value: bool, label: String):
	checks += 1
	if value:
		print("PASS: " + label)
	else:
		failures += 1
		printerr("FAIL: " + label)

func _initialize():
	call_deferred("run")

func run():
	game = load("res://scenes/battle/battle.tscn").instantiate()
	game.progression_enabled = false
	game.advanced_ai_enabled = false
	root.add_child(game)
	await process_frame
	check(game.unit_catalog[2].magic_attack == 24, "Unit resource loads current role-aligned MATK after attaching its script")
	check(game.unit_catalog[8].defense == 48, "Boss resource loads configured DEF")
	game.snapshot = {"units": game.units.duplicate(true), "wave": 1, "turn": 1, "rng_state": game.rng.state}
	var old_snapshot = game.snapshot.duplicate(true)
	var old_units = game.units.duplicate(true)
	var old_turn = game.turn
	var old_time = game.remaining
	var press = game.battlefield.to_global(game._center(game.units[0].p))
	game._begin_pointer(press)
	game._update_inspection(game.inspect_hold_time - 0.01)
	check(not game.unit_details.is_open(), "Short hold does not open details")
	game._update_inspection(0.02)
	check(game.unit_details.is_open() and game.unit_details.current_model.id == 0, "Long hold opens allied details")
	check(not game.dragging and game.selected == -1 and not game.busy, "Inspection cancels selection without resolving a turn")
	check(game.units == old_units and game.turn == old_turn, "Inspection does not change positions, HP, or turn")
	check(game.snapshot == old_snapshot, "Long hold preserves previous undo history")
	game._process(1.0)
	check(game.remaining == old_time, "Movement timer does not advance during inspection")
	var input = InputEventMouseButton.new()
	input.button_index = MOUSE_BUTTON_LEFT
	input.pressed = false
	input.position = press
	game._input(input)
	check(game.unit_details.is_open() and not game.busy, "Original hold release does not dismiss details or execute a move")
	var escape = InputEventKey.new()
	escape.keycode = KEY_ESCAPE
	escape.pressed = true
	game.unit_details._input(escape)
	check(not game.unit_details.is_open() and not game.hud.inspection_open, "Escape returns to battle")
	game._begin_pointer(press)
	game._drag_pointer(press + Vector2(20, 0))
	game._update_inspection(1.0)
	check(not game.unit_details.is_open(), "Pointer movement cancels long-press inspection without delaying drag")
	game._release()
	check(game.snapshot == old_snapshot, "Non-moving short drag also preserves undo history")
	var enemy = game.units[game._by_id(100)]
	game._begin_pointer(game.battlefield.to_global(game._center(enemy.p)))
	game._touch_index = 0
	game._update_inspection(game.inspect_hold_time)
	check(game.unit_details.is_open() and game.unit_details.current_model.enemy, "Enemy touch hold opens details")
	check(not game.unit_details.current_model.special_actions.is_empty(), "Enemy movement and attack abilities are listed")
	var finger = InputEventScreenTouch.new()
	finger.index = 0
	finger.pressed = false
	game._input(finger)
	game.unit_details.close()
	game._show_unit_details(2)
	check(game.unit_details.is_open() and game.unit_details.current_model.id == 2, "Inspection API still supports knocked-out unit details")
	var content = game.unit_details.content
	check(content.get_node("Stats/HP").text == "130 / 130" and content.get_node("Stats/MATK").text == "24", "Sheet displays current role-aligned runtime HP and MATK")
	check(content.get_node("SkillsScroll/Skills").get_child_count() == 4, "Sheet lists three skill slots and a separate basic action")
	var row = content.get_node("SkillsScroll/Skills").get_child(0)
	row.pressed.emit()
	check(content.get_node("SkillInfo/Margin/Text/Name").text == "Basic Action (No Slot)", "Tapping a skill changes the detail description")
	check("MATK x1.0" in content.get_node("SkillInfo/Margin/Text/Description").text and "Attacker or Linker" in content.get_node("SkillInfo/Margin/Text/Description").text, "Cleric description states actual recovery power and participation")
	game.unit_details.close()
	game.busy = true
	game._show_unit_details(2)
	check(not game.unit_details.is_open(), "Inspection cannot interrupt resolving combat")
	game.busy = false
	game.units = game.units.filter(func(u): return u.id != 2)
	game._show_unit_details(2)
	check(game.unit_details.is_open() and game.unit_details.current_model.hp == 0, "Knocked-out ally remains available to the inspection API")
	game.unit_details.close()
	game._restart(true)
	game._show_unit_details(100)
	check(game.unit_details.current_model.size == 2 and game.unit_details.current_model.special_actions.size() == 2 and game.unit_details.current_model.special_actions[0].name == "Royal Charge", "Boss sheet shows actual charge and summon actions")
	game.unit_details.close()
	var right_click = InputEventMouseButton.new()
	right_click.button_index = MOUSE_BUTTON_RIGHT
	right_click.pressed = true
	right_click.position = game.battlefield.to_global(game._center(game.units[0].p))
	game._unhandled_input(right_click)
	check(game.unit_details.is_open() and not game.dragging, "PC right click opens details without moving the unit")
	game.unit_details.close()
	game.queue_free()
	print("RESULT: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
