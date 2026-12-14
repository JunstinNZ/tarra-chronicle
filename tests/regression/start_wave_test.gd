extends SceneTree
var failures := 0
func check(ok: bool,label: String):
	if not ok:
		failures += 1
		push_error(label)
func _initialize(): call_deferred("run")
func run():
	var scene=load("res://scenes/battle/battle.tscn")
	for entry_wave in range(1,6):
		var game=scene.instantiate()
		game.progression_enabled = false
		game.advanced_ai_enabled = false
		game.start_wave=entry_wave
		root.add_child(game)
		await process_frame
		check(game.stage_number==1 and game.wave==entry_wave and game.turn==1,"Inspector starts at the requested authored wave")
		check(game.banner==game.waves[entry_wave-1].title,"Selected wave title is used")
		var enemies=game.units.filter(func(u):return u.enemy)
		check(enemies.size()==game.waves[entry_wave-1].enemies.size(),"Only selected wave enemies spawn")
		for i in range(enemies.size()):
			check(enemies[i].definition==game.waves[entry_wave-1].enemies[i],"Authored enemy definitions are reused")
		for setup in game._party_setup:
			var ally=game.units[game._by_id(setup.id)]
			check(ally.hp==ally.max_hp and ally.p==setup.position,"Direct entry starts a fresh party at authored positions")
		game._restart(false)
		check(game.wave==entry_wave,"Restart respects Inspector entry wave")
		if entry_wave<5:
			var ally=game.units[game._by_id(0)]
			ally.p=Vector2i(0,4)
			game.units=game.units.filter(func(u):return not u.enemy)
			game._check_end()
			check(game.wave==entry_wave+1 and ally.p==Vector2i(0,4),"Later waves still continue without moving surviving allies")
		else:
			check(enemies[0].definition.is_boss,"Wave five enters the actual boss fight")
		game.queue_free()
		await process_frame
	# Test a separate in-memory fixture, without authoring another production stage.
	var game=scene.instantiate()
	game.progression_enabled = false
	game.advanced_ai_enabled = false
	var campaign: CampaignDefinition=game.campaign.duplicate()
	var stage: StageDefinition=campaign.stages[0].duplicate()
	stage.stage_number=30
	stage.stage_key=&"test_stage_030"
	var originals: Array[WaveDefinition] = [stage.waves[1],stage.waves[4]]
	stage.waves = []
	var fixture_stages: Array[int] = [30]
	for original in originals:
		var wave: WaveDefinition = original.duplicate()
		wave.enemies = []
		for original_unit in original.enemies:
			var data: UnitDefinition = original_unit.duplicate()
			data.allowed_stages = fixture_stages
			data.summon_groups = []
			for original_summon in original_unit.summon_groups:
				var summoned: UnitDefinition = original_summon.duplicate()
				summoned.allowed_stages = fixture_stages
				data.summon_groups.append(summoned)
			wave.enemies.append(data)
		stage.waves.append(wave)
	campaign.stages.append(stage)
	game.campaign=campaign
	game.stage_number=30
	game.start_wave=2
	root.add_child(game)
	await process_frame
	check(game.active_stage==stage and game.wave==2 and game.units.any(func(u):return u.enemy and u.definition.is_boss),"Stage and wave selection work together for variable authored wave counts")
	game._restart(true)
	check(game.wave==stage.waves.size(),"Legacy boss-practice entry still selects final wave")
	game.queue_free()
	await process_frame
	await create_timer(0.25).timeout
	print("INSPECTOR STAGE / START WAVE / CONTINUITY: %d failures" % failures)
	quit(1 if failures else 0)
