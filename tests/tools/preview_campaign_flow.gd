extends SceneTree
func _initialize(): run.call_deferred()
func capture(node: Node, name: String):
	root.add_child(node)
	for frame in range(6): await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://docs/previews/"+name+".png")
	node.queue_free()
	await process_frame
func run():
	var language = root.get_node("LanguageSettings")
	var session = root.get_node("GameSession")
	for locale in ["ko","en"]:
		language.set_language(locale,false)
		await capture(load("res://scenes/flow/title_screen.tscn").instantiate(),"title-"+locale)
		session.story_stage=load("res://data/stages/stage_005/stage.tres")
		await capture(load("res://scenes/flow/story_screen.tscn").instantiate(),"story-"+locale)
	language.set_language("ko",false)
	var b=load("res://scenes/battle/battle.tscn").instantiate()
	b.stage_number=0
	b.resume_campaign=false
	b.progression_enabled=false
	await capture(b,"tutorial-01-ko")
	b=load("res://scenes/battle/battle.tscn").instantiate()
	b.stage_number=1
	b.resume_campaign=false
	b.progression_enabled=false
	root.add_child(b)
	await process_frame
	b._show_unit_details(100)
	for frame in range(6): await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://docs/previews/enemy-details-ko.png")
	b.unit_details.close()
	b._show_unit_details(5)
	for frame in range(4): await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://docs/previews/garr-human-details-ko.png")
	b.queue_free()
	await process_frame
	b=load("res://scenes/battle/battle.tscn").instantiate()
	b.stage_number=0
	b.start_wave=3
	b.resume_campaign=false
	b.progression_enabled=false
	await capture(b,"tutorial-03-ko")
	b=load("res://scenes/battle/battle.tscn").instantiate()
	b.stage_number=5
	b.start_wave=4
	b.test_party_level=9
	b.resume_campaign=false
	b.progression_enabled=false
	await capture(b,"twelve-enemy-formation-ko")
	await create_timer(0.25).timeout
	quit()
