extends SceneTree
func _initialize(): run.call_deferred()
func run():
	root.get_node("LanguageSettings").set_language("ko",false)
	var b = load("res://scenes/battle/battle.tscn").instantiate()
	b.progression_enabled = false
	root.add_child(b)
	await process_frame
	b.units[0].p = Vector2i(1,1)
	b.units[5].p = Vector2i(4,5)
	b._sync_views()
	for u in b.units: b._views[u.id].position=Vector2(u.p)*b.board.cell_size
	b.effects_layer.show_link(b.units[3],load("res://data/skills/fire.tres"),b.units[0],Vector2(492,656))
	b.effects_layer.show_link(b.units[1],load("res://data/skills/bow.tres"),b.units[0],Vector2(492,656))
	b.effects_layer.show_link(b.units[2],load("res://data/skills/heal_chain.tres"),b.units[5],Vector2(492,656))
	b.effects_layer.spawn({"kind":"hit","p":b._center(Vector2i(2,2)),"max":1.0,"color":b.GOLD,"text":"128"})
	b.effects_layer.spawn({"kind":"hit","p":b._center(Vector2i(2,2)),"max":1.0,"color":b.GOLD,"text":"94"})
	var numbers = b.effects_layer.get_children().filter(func(child): return not child.has_meta("link_owner"))
	numbers[0].age=0.28
	numbers[1].age=0.05
	for n in range(4): await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://docs/previews/combat-text-ko.png")
	b.queue_free()
	await process_frame
	quit()
