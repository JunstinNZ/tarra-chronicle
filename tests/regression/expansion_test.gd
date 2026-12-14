extends SceneTree
var failures := 0
func check(ok: bool,label: String):
	if not ok:
		failures += 1
		push_error(label)
func _initialize(): call_deferred("run")
func run():
	var campaign: CampaignDefinition=load("res://data/campaigns/main_campaign.tres")
	check(campaign.stages.size()==20 and ContentValidator.campaign_errors(campaign).is_empty(),"Twenty authored valid stages")
	var scene=load("res://scenes/battle/battle.tscn")
	var game=scene.instantiate()
	game.progression_enabled=false
	root.add_child(game)
	await process_frame
	game.cutins_enabled=false
	game.attack_warning_time=0
	game.attack_recovery_time=0
	game.battle_speed=2
	check(not game.get_node("PauseMenu").body.has_node("CopyLog") and not game.get_node("PauseMenu").body.has_node("Tabs/Battle Log"),"Battle log is absent from player UI")
	for stage in campaign.stages:
		game.stage_number=stage.stage_number
		game.active_stage=stage
		game.waves=stage.waves.duplicate()
		game.start_wave=stage.waves.size()
		game._restart(false)
		var boss: Dictionary=game.units.filter(func(u):return u.enemy)[0]
		var pattern: Dictionary=game.encounter_director.intent(boss) if game.encounter_director.handles(boss) else BossRules.plan(boss,6,8)
		check(not pattern.cells.is_empty(),"Each authored boss has a telegraphed pattern")
		for cell in pattern.cells: check(cell.x>=0 and cell.x<6 and cell.y>=0 and cell.y<8,"Telegraph remains on board")
		var old_pos: Vector2i=boss.p
		var labels: Dictionary={}
		for step in range(3):
			boss.boss_step=step
			if game.encounter_director.handles(boss):
				boss.encounter_phase=step
				boss.erase("encounter_intent")
				labels[game.encounter_director.intent(boss).label]=true
			else: labels[BossRules.plan(boss,6,8).label]=true
		check(not labels.is_empty() if BossRules.is_king(boss) else labels.size()>=2,"Boss has its authored attack cycle; king movement and dual cadence have dedicated tests")
		boss.p=old_pos
		if boss.definition.summon!=null:
			for i in range(8): game.enemy_ai.summon_units(boss)
			check(game.units.filter(func(u):return u.enemy).size()<=boss.definition.summon_cap,"Boss summons have a hard population cap")
			var ids: Array=game.units.map(func(u):return u.id)
			var unique: Dictionary={}
			for id in ids: unique[id]=true
			check(unique.size()==ids.size(),"Summon battle IDs are unique")
	var caster=game._from_definition(0,game.unit_catalog[0],Vector2i(2,2),false)
	var other=game._from_definition(1,game.unit_catalog[1],Vector2i(4,2),false)
	game.units=[caster,other]
	await game.enemy_ai.push_target(caster,{"p":Vector2i(2,0),"size":1},2)
	check(caster.p==Vector2i(2,4),"Push moves a living target two open cells")
	game.enemy_ai.apply_poison(caster,3,0.04)
	check(caster.poison_turns==3 and caster.poison_damage>0,"Poison records finite duration and damage")
	var skill: SkillDefinition=load("res://data/skills/link2_sword.tres")
	var context={"participants":[0,1,2,3],"leaders":[0,1],"owners":{0:0,1:1,2:0,3:0}}
	game.units=[caster,other]
	var cells: Array=CombatRules.linked_skill_cells(game.units,caster,skill,context,6,8)
	check(Vector2i(caster.p.x,0) in cells and Vector2i(caster.p.x,7) in cells,"Link 2 extends to both board edges")
	caster.level=3
	check(not CombatRules.can_activate(skill,true,caster,4),"Link 2 is locked below learning level")
	caster.level=4
	check(CombatRules.can_activate(skill,true,caster,4),"Link 2 unlocks at level 4")
	var definition: UnitDefinition=game.unit_catalog[0]
	var hp_before: int=definition.max_hp
	ProgressionRules.apply(caster,10)
	check(caster.max_hp>definition.max_hp and caster.atk>definition.attack and definition.max_hp==hp_before,"Growth affects runtime models without changing definitions")
	check(ProgressionRules.level_for_xp(150)==3 and ProgressionRules.level_for_xp(300)==4,"XP thresholds are deterministic")
	for stage in campaign.stages:
		game.stage_number=stage.stage_number
		game.active_stage=stage
		game.waves=stage.waves.duplicate()
		game.start_wave=1
		game._restart(false)
		check(game.get_node("Background").texture==stage.background and stage.background!=null,"Each stage applies its authored background")
		for wave in stage.waves:
			game.units=game.units.filter(func(u):return not u.enemy)
			game._check_end()
		check(game.ended,"All waves reach stage victory")
		if stage!=campaign.stages.back():
			game.continue_campaign()
			check(game.stage_number==stage.stage_number+1 and game.wave==1 and not game.ended,"Next Stage continues the campaign through the same scene")
		else:
			game.continue_campaign()
			check(game.stage_number==campaign.stages.back().stage_number and game.ended,"Final stage cannot enter an unauthored stage")
	game.queue_free()
	await process_frame
	await create_timer(0.25).timeout
	print("FIVE STAGES / BOSSES / GROWTH / LINK TWO: %d failures" % failures)
	quit(1 if failures else 0)
