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
	game.stage_number = 1
	game.start_wave = 5 if "--boss" in args else 1
	root.add_child(game)
	await process_frame
	var unit_id := 100 if "--boss" in args else 2
	game._show_unit_details(unit_id)
	if not "--boss" in args: game.unit_details.select_skill(game.unit_catalog[2].link_skill_1)
	for arg in args:
		if arg.begins_with("--stat="): game.unit_details.select_stat(arg.trim_prefix("--stat="))
	for frame in range(10): await process_frame
	await RenderingServer.frame_post_draw
	var suffix := "-boss" if "--boss" in args else ""
	for arg in args:
		if arg.begins_with("--stat="): suffix += "-stat"
	root.get_texture().get_image().save_png("res://docs/previews/unit-details-live-%s%s.png" % [language, suffix])
	game.unit_details.close()
	game.queue_free()
	await process_frame
	await create_timer(0.25).timeout
	quit()
