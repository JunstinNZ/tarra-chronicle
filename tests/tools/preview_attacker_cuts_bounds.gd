extends SceneTree
func _initialize(): run.call_deferred()
func run():
	root.get_node("LanguageSettings").set_language("en",false)
	var viewport := SubViewport.new()
	viewport.size=Vector2i(480,800)
	viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	var b = load("res://scenes/battle/battle.tscn").instantiate()
	b.progression_enabled=false
	viewport.add_child(b)
	await process_frame
	var skills: Array = []
	for n in range(15): skills.append({"caster":"Garr the Sentinel","skill":"Sanctuary Cross"})
	b.attacker_cuts.present([{"owner":b.units[0],"skills":skills,"slot":0},{"owner":b.units[5],"skills":skills,"slot":1}])
	b.attacker_cuts._process(0.2)
	for n in range(6): await process_frame
	await RenderingServer.frame_post_draw
	viewport.get_texture().get_image().save_png("res://docs/previews/attacker-cuts-long-en.png")
	viewport.queue_free()
	await process_frame
	quit()
