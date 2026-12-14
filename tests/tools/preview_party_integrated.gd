extends SceneTree

func _initialize(): run.call_deferred()

func run():
	root.get_node("LanguageSettings").set_language("ko", false)
	var game = load("res://scenes/battle/battle.tscn").instantiate()
	game.progression_enabled = false
	game.resume_campaign = false
	root.add_child(game)
	await process_frame
	for model in game.units:
		if model.enemy: continue
		game._show_unit_details(model.id)
		for frame in range(4): await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://docs/previews/party-details-%s.png" % model.definition.unit_key)
		game.unit_details.close()
	game.attacker_cuts.present([{"owner":game.units[0],"skills":[]}, {"owner":game.units[5],"skills":[]}])
	for frame in range(8): await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://docs/previews/party-attacker-cuts.png")
	game.attacker_cuts.clear()
	game.queue_free()
	await process_frame
	await create_timer(0.25).timeout
	quit()
