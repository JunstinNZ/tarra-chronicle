extends SceneTree
var failures := 0
func check(ok: bool, label: String) -> void:
	if not ok: failures += 1; push_error(label)
func _initialize() -> void: call_deferred("run")
func scan(path: String) -> void:
	var directory := DirAccess.open(path)
	for folder in directory.get_directories(): scan(path+"/"+folder)
	for file in directory.get_files():
		if file.ends_with(".tres") or file.ends_with(".tscn"):
			check(load(path+"/"+file) != null,"Load moved resource "+path+"/"+file)
func run() -> void:
	for folder in ["res://data","res://scenes","res://assets"]: scan(folder)
	var campaign: CampaignDefinition = load("res://data/campaigns/main_campaign.tres")
	check(campaign.target_stage_count == 30 and campaign.stages.size() == 20,"30 planned stages, twenty authored stages")
	check(campaign.find_stage(1).waves.size() == 5 and campaign.find_stage(30) == null,"Existing five waves belong to stage one")
	check(ContentValidator.campaign_errors(campaign).is_empty(),"Campaign validates")
	var shop: CampShopDefinition = load("res://data/campaigns/camp_shop.tres")
	check(shop.training_cost>0 and shop.training_xp>0 and shop.fragments_required>0,"Camp training and fragment quantities are positive")
	check(shop.link_2_fragment_cost>0 and shop.link_3_fragment_cost>0,"Camp skill purchases have positive prices")
	var invalid := CampaignDefinition.new()
	invalid.stages = [campaign.stages[0],campaign.stages[0]]
	check(not ContentValidator.campaign_errors(invalid).is_empty(),"Duplicate stage identity rejected")
	var bad_wave := WaveDefinition.new()
	bad_wave.wave_key = &"test_wave"
	bad_wave.enemies = [load("res://data/units/enemies/goblin.tres")]
	var stage := StageDefinition.new()
	stage.waves = [bad_wave]
	invalid.stages = [stage]
	check(not ContentValidator.campaign_errors(invalid).is_empty(),"Missing enemy spawn rejected")
	var game = load("res://scenes/battle/battle.tscn").instantiate()

	game.progression_enabled = false

	game.advanced_ai_enabled = false
	root.add_child(game)
	await process_frame
	check(game.active_stage == campaign.stages[0] and game.waves.size() == 5,"Battle resolves stage from campaign")
	check(game.has_node("Systems/EnemyAI") and game.has_node("Systems/WaveController"),"Battle systems exist as real nodes")
	check(ContentValidator.catalog_errors(game.unit_catalog).is_empty(),"Unit and skill keys validate")
	var original_hp: int = game.unit_catalog[0].max_hp
	game.units[0].hp = 1
	check(game.unit_catalog[0].max_hp == original_hp,"Runtime HP does not mutate shared definitions")
	var views: Array = []
	for i in range(7):
		var view = game.unit_scene.instantiate()
		view.unit_id = i; view.definition = game.unit_catalog[0]
		views.append(view)
	check(not ContentValidator.party_errors(views).is_empty(),"Seven deployed units rejected")
	views[6].free(); views.pop_back()
	check(ContentValidator.party_errors(views).is_empty(),"Six deployed units allowed")
	for view in views: view.free()
	var duplicate_units: Array[UnitDefinition] = [game.unit_catalog[0],game.unit_catalog[0]]
	check(not ContentValidator.catalog_errors(duplicate_units).is_empty(),"Duplicate unit content keys rejected")
	# A future authored stage can reuse the battle scene with its own resource.
	var future := StageDefinition.new()
	future.stage_key = &"fixture_stage_030"; future.stage_number = 30
	var original_wave: WaveDefinition = campaign.stages[0].waves[0]
	var future_wave: WaveDefinition = original_wave.duplicate()
	future_wave.enemies = []
	for original_definition in original_wave.enemies:
		var definition: UnitDefinition = original_definition.duplicate()
		definition.allowed_stages = [30]
		future_wave.enemies.append(definition)
	future.waves = [future_wave]
	future.victory_title = "VICTORY · Fixture"
	future.victory_message = "Fixture stage cleared."
	var fixture_campaign := CampaignDefinition.new()
	fixture_campaign.stages = [future]
	var other = load("res://scenes/battle/battle.tscn").instantiate()

	other.progression_enabled = false

	other.advanced_ai_enabled = false
	other.campaign = fixture_campaign; other.stage_number = 30
	other.start_wave = 1
	root.add_child(other)
	await process_frame
	check(other.active_stage == future and other.waves.size() == 1,"Stage 30 resource uses same reusable battle")
	other.units = other.units.filter(func(u): return not u.enemy)
	check(other._check_end() and other.banner == future.victory_title and other.message == future.victory_message,"Stage-specific victory text is data driven")
	other.queue_free(); game.queue_free()
	await process_frame
	print("CONTENT / CAMPAIGN / PARTY: %d failures" % failures)
	quit(1 if failures else 0)
