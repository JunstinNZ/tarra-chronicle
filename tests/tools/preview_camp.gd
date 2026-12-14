extends SceneTree
func _initialize(): run.call_deferred()
func run():
	var session = root.get_node("GameSession")
	var xp: Dictionary = {}
	var catalog: GameContentCatalog = load("res://data/catalogs/game_content.tres")
	for unit in catalog.units.slice(0,6): xp[str(unit.unit_key)] = ProgressionRules.total_for_level(3)
	CampaignEconomy.commit({"version":1,"economy_version":1,"gold":320,"unit_xp":xp,"skill_fragments":{},"tutorial_completed":true,"cleared":["stage_001"]})
	root.get_node("LanguageSettings").set_language("ko",false)
	session.open_hub()
	while session.loading: await process_frame
	for frame in range(5): await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://docs/previews/camp-live-ko.png")
	current_scene.unit_details.show_unit(current_scene._details_model(0))
	for frame in range(3): await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://docs/previews/camp-details-learned-ko.png")
	current_scene.unit_details.close()
	current_scene._select(4)
	current_scene.unit_details.show_unit(current_scene._details_model(4))
	for frame in range(3): await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://docs/previews/camp-details-cleric-ko.png")
	current_scene.unit_details.close()
	current_scene._select(0)
	current_scene._training()
	for frame in range(3): await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://docs/previews/camp-training-ko.png")
	current_scene._cancel()
	current_scene._fragments()
	current_scene._choose_fragment(1)
	for frame in range(3): await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://docs/previews/camp-fragments-ko.png")
	current_scene._cancel()
	for locale in ["en","zh_TW","es","pt_BR"]:
		root.get_node("LanguageSettings").set_language(locale,false)
		for frame in range(4): await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://docs/previews/camp-live-"+locale+".png")
	quit()
