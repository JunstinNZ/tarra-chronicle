extends SceneTree
var failures := 0
func check(ok: bool,label: String):
	if not ok: failures += 1; push_error(label)
func _initialize(): call_deferred("run")
func run():
	var game = load("res://scenes/battle/battle.tscn").instantiate()

	game.progression_enabled = false

	game.advanced_ai_enabled = false
	root.add_child(game)
	await process_frame
	var preview = game.range_preview
	var target = game.units[0]
	preview.show_skill_targets([target.id,target.id,9999])
	check(preview.pulse_targets.size() == 1,"Pulse recipients are live, deduplicated actual targets")
	var small = preview.target_rect(target.id)
	preview._process(preview.pulse_period * 0.5)
	var large = preview.target_rect(target.id)
	check(large.size.x > small.size.x and large.get_center().is_equal_approx(small.get_center()),"Hollow square grows symmetrically around the portrait")
	preview._process(preview.pulse_period * 0.5)
	check(preview.target_rect(target.id).size.is_equal_approx(small.size),"Square contracts to repeat its cycle")
	var view = game._views[target.id]
	view.position += Vector2(5,9)
	check(preview.target_rect(target.id).get_center().is_equal_approx(small.get_center()+Vector2(5,9)),"Pulse tracks real smoothed view position")
	game.get_node("PauseMenu").open()
	var frozen = preview.pulse_elapsed
	await create_timer(0.15).timeout
	check(preview.pulse_elapsed == frozen,"Pause freezes the pulse animation")
	game.get_node("PauseMenu").close()
	preview.pulse_elapsed = 0
	game.set_battle_speed(2)
	preview._process(0.1)
	check(is_equal_approx(preview.pulse_elapsed,0.2),"Pulse follows 2x combat playback")
	game.set_battle_speed(1)
	game.units[0].hp = 0
	preview.refresh()
	check(preview.pulse_targets.is_empty(),"Defeated targets stop glowing")
	preview.clear_action()
	check(preview.action_target_ids.is_empty() and preview.pulse_targets.is_empty(),"Completed action removes all pulse targets")
	game.queue_free()
	await process_frame
	print("HOLLOW TARGET PULSE: %d failures" % failures)
	quit(1 if failures else 0)
