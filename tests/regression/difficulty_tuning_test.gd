extends SceneTree

var failures := 0
func check(ok: bool, label: String):
	if not ok:
		failures += 1
		push_error(label)
func _initialize(): run.call_deferred()
func run():
	var campaign: CampaignDefinition = load("res://data/campaigns/main_campaign.tres")
	for stage in campaign.stages:
		for wave in stage.waves:
			check(wave.offense_multiplier>1.0,"Numbered encounters increase both offensive channels")
			check(wave.hp_multiplier>=0.7,"Crowd durability remains meaningful")
	for wave in campaign.tutorial_stage.waves:
		check(wave.hp_multiplier==1.0 and wave.offense_multiplier==1.0,"Tutorial remains unchanged")
	var battle = load("res://scenes/battle/battle.tscn").instantiate()
	battle.progression_enabled = false
	battle.resume_campaign = false
	battle.stage_number = 2
	battle.test_party_level = 3
	root.add_child(battle)
	await process_frame
	battle.set_process(false)
	var wave: WaveDefinition = battle.waves[0]
	var enemies: Array = battle.units.filter(func(u): return u.enemy)
	for i in range(enemies.size()):
		var definition: UnitDefinition = wave.enemies[i]
		var base: Dictionary = battle._from_definition(900,definition,Vector2i.ZERO,true)
		ProgressionRules.apply(base,maxi(3,maxi(definition.base_level,wave.enemy_level)))
		check(enemies[i].atk==roundi(base.atk*wave.offense_multiplier)+wave.bonus_attack,"Spawned ATK uses authored wave pressure")
		check(enemies[i].matk==roundi(base.matk*wave.offense_multiplier),"Spawned MATK uses the same pressure")
		check(enemies[i].max_hp==roundi(base.max_hp*wave.hp_multiplier)+wave.bonus_hp,"Spawned HP uses wave durability")
		check(definition==wave.enemies[i],"Shared definition identity is retained")
	battle.queue_free()
	await process_frame
	print("DIFFICULTY TUNING: %d failures" % failures)
	quit(1 if failures else 0)
