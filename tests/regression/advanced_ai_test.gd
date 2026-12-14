extends SceneTree
var failures := 0
func check(ok: bool,label: String):
	if not ok:
		failures+=1
		push_error(label)
func _initialize(): call_deferred("run")
func run():
	var game=load("res://scenes/battle/battle.tscn").instantiate()
	game.progression_enabled=false
	root.add_child(game)
	await process_frame
	game.cutins_enabled=false
	game.battle_speed=100
	game.attack_warning_time=0
	game.attack_recovery_time=0
	for stage in game.campaign.stages:
		game.active_stage=stage
		game.waves=stage.waves.duplicate()
		game.start_wave=game.waves.size()
		game._restart(false)
		var boss: Dictionary=game.units.filter(func(u):return u.enemy)[0]
		boss.action_in=1
		boss.boss_step=2
		var plan: Dictionary=game.enemy_ai.king_intent(boss) if BossRules.is_king(boss) else BossRules.plan(boss,6,8)
		var chosen:=Vector2i(-1,-1)
		for cell in plan.cells:
			if game._free(cell,1,0):
				chosen=cell
				break
		var ally: Dictionary=game.units[game._by_id(0)]
		ally.p=chosen
		ally.max_hp=9999
		ally.hp=9999
		var before: int=ally.hp
		await game._enemy_turn()
		check(ally.hp<before,"Each boss damages an ally in its advertised attack area")
		check(boss.get("encounter_phase",0)==1 if game.encounter_director.handles(boss) else boss.boss_step==3,"Boss advances its own authored action cycle")
		if plan.poison>0: check(ally.poison_turns>0,"Venom boss applies real poison")
		if boss.definition.summon_interval==3:
			check(game.units.filter(func(u):return u.enemy).size()>1,"Summoning boss creates living enemies")
			for minion in game.units:
				if minion.enemy and minion.id!=boss.id: check(minion.action_in==2,"New summons cannot act immediately")
		for a in game.units:
			check(game._inside(a.p,a.size),"Enemy disruption stays within board bounds")
			for b in game.units:
				if a.id==b.id: continue
				check(not Rect2i(a.p,Vector2i.ONE*a.size).intersects(Rect2i(b.p,Vector2i.ONE*b.size)),"Movement/push/summon never overlap units")
	var healer_def: UnitDefinition=load("res://data/units/enemies/tide_acolyte.tres")
	var healer=game._from_definition(100,healer_def,Vector2i(3,3),true)
	var injured=game._from_definition(101,game.unit_catalog[6],Vector2i(2,3),true)
	injured.hp=1
	game.units=[healer,injured,game._from_definition(0,game.unit_catalog[0],Vector2i(5,7),false)]
	check(game.enemy_ai._smart_score(healer,Vector2i(5,6))>game.enemy_ai._smart_score(healer,Vector2i(0,0)),"Holy enemy values an adjacent opponent for magic damage")
	for definition in game.unit_catalog:
		if not definition.is_boss: check(definition.poison_turns==0 and definition.push_distance==0,"Non-boss units have no poison or push")
	game.queue_free()
	await process_frame
	await create_timer(0.25).timeout
	print("ADVANCED AI / BOSS ACTIONS / SUMMONS / DISRUPTION: %d failures" % failures)
	quit(1 if failures else 0)
