extends SceneTree
var failures := 0
var report: Array=[]
func check(ok: bool,label: String):
	if not ok:
		failures+=1
		push_error(label)
func _initialize(): call_deferred("run")
func run():
	var campaign: CampaignDefinition=load("res://data/campaigns/main_campaign.tres")
	var cumulative_xp := 0
	for stage in campaign.stages:
		var hp_values: Array=[]
		var turns: Array=[]
		for run_index in range(3):
			var game=load("res://scenes/battle/battle.tscn").instantiate()
			game.stage_number=stage.stage_number
			game.start_wave=stage.waves.size()
			game.progression_enabled=false
			game.test_party_level=stage.recommended_level+1
			root.add_child(game)
			await process_frame
			game.cutins_enabled=false
			game.battle_speed=100
			game.attack_warning_time=0
			game.attack_recovery_time=0
			game.rng.seed=100+run_index
			var placements={0:Vector2i(2,0),1:Vector2i(0,0),2:Vector2i(5,0),3:Vector2i(2,3),4:Vector2i(0,3),5:Vector2i(5,3)}
			for unit in game.units:
				if not unit.enemy: unit.p=placements[unit.id]
				unit.weapon=SkillDefinition.Weapon.NONE
				unit.element=SkillDefinition.Element.NONE
			var boss: Dictionary=game.units.filter(func(u):return u.enemy)[0]
			# This is a controlled damage budget; randomized spawn safety has its own test.
			boss.p=Vector2i(2,1)
			hp_values.append(boss.hp)
			var group={"leaders":[0,3],"victims":[boss.id]}
			var count:=0
			while boss.hp>0 and count<14:
				await game._perform_pincer(group,game._chain_context(group.leaders,false))
				count+=1
			turns.append(count)
			# User-requested harder encounters raise boss HP by 20%; retain a bounded budget.
			check(count>=5 and count<=12,"Hardened bosses require five to twelve optimized pincers at intended level")
			game.queue_free()
			await process_frame
		for wave in stage.waves:
			cumulative_xp+=wave.reward_xp
			for unit in wave.enemies: cumulative_xp+=unit.xp_reward
		report.append({"stage":stage.stage_number,"party_level":stage.recommended_level+1,"boss_hp":hp_values[0],"optimized_pincers":turns,"expected_clear_level":ProgressionRules.level_for_xp(cumulative_xp)})
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://.godot/validation"))
	var file=FileAccess.open("res://.godot/validation/campaign_balance.json",FileAccess.WRITE)
	if file!=null:
		file.store_string(JSON.stringify(report,"  "))
		file.close()
	else: print("Skipped balance report write: %s" % error_string(FileAccess.get_open_error()))
	await create_timer(0.25).timeout
	print("FIVE-STAGE CONTROLLED BALANCE: %d failures" % failures)
	quit(1 if failures else 0)
