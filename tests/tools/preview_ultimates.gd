extends SceneTree
func _initialize(): run.call_deferred()
func run():
	root.get_node("LanguageSettings").set_language("ko",false)
	var b = load("res://scenes/battle/battle.tscn").instantiate()
	b.progression_enabled = false
	b.resume_campaign = false
	root.add_child(b)
	for frame in range(6): await process_frame
	b.set_process(false)
	b.fire_screen.set_process(false)
	for key in ["kain","lena","erin","lucian","guard","sera"]:
		var definition: UnitDefinition = load("res://data/units/allies/"+key+".tres")
		var model: Dictionary = b._from_definition(0,definition,Vector2i(2,2),false)
		b.fire_screen.reset_sequence()
		b.fire_screen.play_skill(model,definition.link_skill_3)
		b.fire_screen.age = b.fire_screen.duration*0.40
		b.fire_screen._update_material()
		for frame in range(3): await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://docs/previews/ultimate-"+key+"-soft.png")
	b.queue_free()
	await process_frame
	quit()
