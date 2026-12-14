extends SceneTree
func _initialize(): run.call_deferred()
func run():
	root.get_node("LanguageSettings").set_language("ko",false)
	var b = load("res://scenes/battle/battle.tscn").instantiate()
	b.progression_enabled=false
	root.add_child(b)
	await process_frame
	var first: Dictionary = b.units[0]
	var second: Dictionary = b.units[4]
	first.p=Vector2i(1,1)
	second.p=Vector2i(4,5)
	b._sync_views()
	for u in b.units: b._views[u.id].position=Vector2(u.p)*b.board.cell_size
	b.attacker_cuts.present([{"owner":first,"skills":[{"caster":b.units[3].name,"skill":"Flame Burst"},{"caster":b.units[1].name,"skill":"Wind Arrow"},{"caster":b.units[2].name,"skill":"Healing Prayer"}]},{"owner":second,"skills":[{"caster":b.units[2].name,"skill":"Healing Prayer"},{"caster":b.units[0].name,"skill":"Flash Slash"}]}])
	b.attacker_cuts.announce(b.units[3],load("res://data/skills/fire.tres"),first)
	b.attacker_cuts.announce(b.units[2],load("res://data/skills/heal_chain.tres"),second)
	b.attacker_cuts._process(0.2)
	for n in range(4): await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://docs/previews/attacker-link-cuts-ko.png")
	b.queue_free()
	await process_frame
	quit()
