extends SceneTree
# Pause -> Title while a turn coroutine is waiting must not touch a null SceneTree
# (editor debugger used to break on battle_controller _present_attacker_cuts / wait_for_battle).
var failures := 0
func check(ok: bool,label: String):
	if not ok:
		failures+=1
		push_error(label)
func _initialize(): run.call_deferred()
func settle():
	await process_frame
	await process_frame
	while root.get_node("GameSession").loading: await process_frame
func run():
	var session = root.get_node("GameSession")
	session.launch(1)
	await settle()
	var battle = current_scene
	var state := {"resumed":false}
	var waiter = func():
		await battle.wait_for_battle(3.0)
		state.resumed = true
	waiter.call()
	await process_frame
	root.remove_child(battle)
	for i in 30: await process_frame
	check(not state.resumed,"Battle wait parks instead of resuming outside the tree")
	battle.free()
	session.launch(1)
	await settle()
	battle = current_scene
	battle._resolve_turn()
	for i in 10: await process_frame
	var pause_menu = battle.get_node("PauseMenu")
	pause_menu.open()
	pause_menu.body.get_node("TitleScreen").pressed.emit()
	await settle()
	for i in 60: await process_frame
	check(not paused and current_scene.name=="TitleScreen","Pause -> Title mid-turn reaches a running title screen")
	print("PAUSE TITLE COROUTINE: %d failures" % failures)
	quit(failures)
