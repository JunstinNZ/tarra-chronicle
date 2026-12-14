extends SceneTree
func _initialize(): call_deferred("run")
func run():
	var game=load("res://scenes/battle/battle.tscn").instantiate()
	root.add_child(game)
	var log=game.recorder
	log.record("PLAYER RESOLUTION")
	log.record("SKILL USE",{"caster":"Garr","skill":"Water Pulse","links":2})
	log.record("DAMAGE",{"caster":"Garr","target":"Ashen Soldier","skill":"Water Pulse","damage":21,"hp_before":160,"hp_after":139})
	log.record("SKILL USE",{"caster":"Walter","skill":"Healing Prayer","links":1})
	log.record("HEAL",{"caster":"Walter","target":"Lena","skill":"Healing Prayer","recovered":12,"hp_after":118})
	log.record("ENEMY PHASE")
	log.record("COUNTDOWN",{"unit":"Undead Sentinel","remaining":1})
	game.get_node("PauseMenu").open()
	for n in range(4): await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://docs/previews/preview-readable-log.png")
	game.queue_free()
	await process_frame
	quit()
