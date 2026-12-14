extends SceneTree
func _initialize(): call_deferred("run")
func run():
	root.get_node("LanguageSettings").set_language("ko" if "--ko" in OS.get_cmdline_user_args() else "en",false)
	if "--roster" in OS.get_cmdline_user_args():
		await roster()
		return
	var number:=1
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--stage="): number=int(arg.trim_prefix("--stage="))
	var game=load("res://scenes/battle/battle.tscn").instantiate()
	game.stage_number=number
	game.progression_enabled=false
	var stage: StageDefinition=game.campaign.find_stage(number)
	game.test_party_level=stage.recommended_level+1
	game.start_wave=stage.waves.size() if "--boss" in OS.get_cmdline_user_args() else 1
	root.add_child(game)
	await process_frame
	if "--partial-hp" in OS.get_cmdline_user_args():
		for unit in game.units: unit.hp = maxi(1, int(unit.max_hp * 0.62))
		game._sync_views()
	if "--cutin" in OS.get_cmdline_user_args():
		var unit: Dictionary=game.units.filter(func(u):return u.enemy)[0] if "--boss" in OS.get_cmdline_user_args() else game.units[0]
		game.cutin.play_unit(unit.definition,2,"Blade Horizon" if not unit.enemy else game._boss_pattern(unit))
		game.cutin.get_node("AnimationPlayer").pause()
		game.cutin.get_node("AnimationPlayer").seek(0.12,true)
	for frame in range(8): await process_frame
	await RenderingServer.frame_post_draw
	var suffix: String="-cutin" if "--cutin" in OS.get_cmdline_user_args() else ("-boss" if "--boss" in OS.get_cmdline_user_args() else "")
	if "--partial-hp" in OS.get_cmdline_user_args(): suffix += "-gauge"
	root.get_texture().get_image().save_png("res://docs/previews/stage-%d%s.png" % [number,suffix])
	game.queue_free()
	await process_frame
	await create_timer(0.25).timeout
	quit()

func roster():
	var viewport:=SubViewport.new()
	viewport.size=Vector2i(1440,1260)
	viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	var background:=ColorRect.new()
	background.color=Color("273237")
	background.size=Vector2(1440,1260)
	viewport.add_child(background)
	var catalog: GameContentCatalog=load("res://data/catalogs/game_content.tres")
	for i in range(catalog.units.size()):
		var definition: UnitDefinition=catalog.units[i]
		var portrait:=TextureRect.new()
		portrait.position=Vector2(i%6*240+8,int(i/6.0)*420+8)
		portrait.size=Vector2(224,372)
		portrait.texture=definition.full_body
		portrait.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		portrait.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		viewport.add_child(portrait)
		var label:=Label.new()
		label.position=portrait.position+Vector2(0,374)
		label.size=Vector2(224,36)
		label.text=definition.display_name
		label.add_theme_font_size_override("font_size",15)
		label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		viewport.add_child(label)
	for frame in range(5): await process_frame
	await RenderingServer.frame_post_draw
	viewport.get_texture().get_image().save_png("res://docs/previews/expansion-roster.png")
	viewport.queue_free()
	await process_frame
	quit()
