extends SceneTree

func _initialize():
	call_deferred("capture")

func capture():
	if "--ko" in OS.get_cmdline_user_args(): root.get_node("LanguageSettings").set_language("ko",false)
	var game = load("res://scenes/battle/battle.tscn").instantiate()
	root.add_child(game)
	var range_mode = "--range" in OS.get_cmdline_user_args()
	var enemy_range = "--enemy-range" in OS.get_cmdline_user_args()
	if range_mode or enemy_range:
		game.units = game.units.filter(func(u): return not u.enemy or u.id == 100)
		var positions = [Vector2i(2,1),Vector2i(2,3),Vector2i(0,1),Vector2i(5,3),Vector2i(2,6),Vector2i(0,6)]
		for unit in game.units:
			unit.p = Vector2i(2,2) if unit.enemy else positions[unit.id]
			unit.visual = Vector2(unit.p)
		game._sync_views()
		if range_mode: game._begin(Vector2i(2,1))
		else: game.range_preview.begin_action(game.units[game._by_id(100)])
	if "--speed2" in OS.get_cmdline_user_args(): game.set_battle_speed(2)
	var boss = "--boss" in OS.get_cmdline_user_args()
	if boss:
		game._restart(true)
		game.effects_layer.spawn({"kind": "bolt", "p": game._center(Vector2i(1, 5)), "end": game._center(Vector2i(2, 1), 2), "life": 0.5, "max": 0.5, "color": game.BLUE})
		game._hurt(100, 120, game.GOLD)
	var garr_links = "--garr-links" in OS.get_cmdline_user_args()
	if garr_links:
		var placements={0:Vector2i(1,3),1:Vector2i(3,5),2:Vector2i(0,7),3:Vector2i(1,1),4:Vector2i(3,6),5:Vector2i(3,1),100:Vector2i(2,1)}
		game.units=game.units.filter(func(u):return u.id in placements)
		for unit in game.units:
			unit.p=placements[unit.id]
			unit.visual=Vector2(unit.p)
		game._sync_views()
		var context=game._chain_context([3,5],false)
		game.cutin.play_unit(game.unit_catalog[5],CombatRules.attacker_link_count(context,5),"Water Pulse")
		game.cutin.get_node("AnimationPlayer").pause()
		game.cutin.get_node("AnimationPlayer").seek(0.12,true)
	var show_cutin = "--cutin" in OS.get_cmdline_user_args()
	if show_cutin:
		game.cutin.play_unit(game.unit_catalog[0], 4)
		game.cutin.get_node("AnimationPlayer").pause()
		game.cutin.get_node("AnimationPlayer").seek(0.12, true)
	var details = "--details" in OS.get_cmdline_user_args() or "--link-one" in OS.get_cmdline_user_args()
	if details:
		game._show_unit_details(100 if boss else 2)
		if "--link-one" in OS.get_cmdline_user_args(): game.unit_details.select_skill(game.unit_catalog[2].skills[0])
	if "--pause" in OS.get_cmdline_user_args() or "--help" in OS.get_cmdline_user_args() or "--options" in OS.get_cmdline_user_args():
		game.get_node("PauseMenu").open()
		if "--audio" in OS.get_cmdline_user_args(): game.get_node("PauseMenu").body.get_node("Tabs").current_tab = 0
		if "--help" in OS.get_cmdline_user_args(): game.get_node("PauseMenu").body.get_node("Tabs").current_tab = 1
		if "--options" in OS.get_cmdline_user_args(): game.get_node("PauseMenu").body.get_node("Tabs").current_tab = 0
	await process_frame
	await process_frame
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	var output = "res://docs/previews/preview-cutin.png" if show_cutin else ("res://docs/previews/preview-boss.png" if boss else "res://docs/previews/preview.png")
	if details:
		output = "res://docs/previews/preview-enemy-details.png" if boss else "res://docs/previews/preview-unit-details.png"
		if "--link-one" in OS.get_cmdline_user_args(): output = "res://docs/previews/preview-link-one-details.png"
	if "--pause" in OS.get_cmdline_user_args(): output = "res://docs/previews/preview-pause.png"
	if "--help" in OS.get_cmdline_user_args(): output = "res://docs/previews/preview-help.png"
	if "--options" in OS.get_cmdline_user_args(): output = "res://docs/previews/preview-options.png"
	if range_mode: output = "res://docs/previews/preview-range.png"
	if enemy_range: output = "res://docs/previews/preview-enemy-range.png"
	if garr_links: output = "res://docs/previews/preview-garr-links.png"
	if "--ko" in OS.get_cmdline_user_args(): output = output.replace(".png","-ko.png")
	root.get_texture().get_image().save_png(output)
	game.queue_free()
	await process_frame
	await create_timer(0.2).timeout
	quit()
