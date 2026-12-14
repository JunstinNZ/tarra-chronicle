extends SceneTree

func _initialize(): call_deferred("run")

func run():
	var args := OS.get_cmdline_user_args()
	var language := "en" if "--english" in args else "ko"
	root.get_node("LanguageSettings").set_language(language, false)
	var game = load("res://scenes/battle/battle.tscn").instantiate()
	game.progression_enabled = false
	game.resume_campaign = false
	game.test_party_level = 2
	game.stage_number = int(args[args.find("--stage")+1]) if "--stage" in args else 1
	game.start_wave = 5 if "--boss" in args else 1
	root.add_child(game)
	await process_frame
	var unit_id := 2
	for arg in args:
		if arg.begins_with("--id="): unit_id = int(arg.trim_prefix("--id="))
	if "--boss" in args: unit_id = 100
	game._show_unit_details(unit_id)
	for arg in args:
		if arg.begins_with("--card="): game.unit_details.content.get_node("SkillsScroll/Skills").get_child(int(arg.trim_prefix("--card="))).pressed.emit()
		if arg.begins_with("--stat="): game.unit_details.select_stat(arg.trim_prefix("--stat="))
	if "--expand" in args: game.unit_details.toggle_details()
	for frame in range(10): await process_frame
	await RenderingServer.frame_post_draw
	var out := "user://shot.png"
	for arg in args:
		if arg.begins_with("--out="): out = arg.trim_prefix("--out=")
	root.get_texture().get_image().save_png(out)
	print("UNITS: ", game.units.map(func(u): return "%d:%s" % [u.id, u.name]))
	game.unit_details.close()
	game.queue_free()
	await process_frame
	await create_timer(0.25).timeout
	quit()
