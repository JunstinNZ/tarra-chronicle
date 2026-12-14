extends SceneTree

var failures := 0
var checks := 0
func check(ok: bool, label: String):
	checks += 1
	if not ok:
		failures += 1
		push_error(label)
func definition(key: String) -> UnitDefinition:
	return load("res://data/units/enemies/new_roster/"+key+".tres")
func _initialize(): run.call_deferred()
func run():
	var b = load("res://scenes/battle/battle.tscn").instantiate()
	b.progression_enabled = false
	b.resume_campaign = false
	root.add_child(b)
	await process_frame
	b.cutins_enabled = false
	b.battle_speed = 100.0
	b.attack_warning_time = 0
	b.attack_recovery_time = 0
	b.board.blocked_cells.clear()
	check(ContentValidator.campaign_errors(b.campaign).is_empty(),"Authored teaching encounters validate")
	for pair in [[1,2,"slime_charger"],[1,3,"slime_splitter"],[2,1,"skeleton_sword"],[2,2,"skeleton_axe"],[2,3,"skeleton_mage"]]:
		check(b.campaign.find_stage(pair[0]).waves[pair[1]-1].enemies.any(func(d): return str(d.unit_key)==pair[2]),"Each boss mechanic has its ordered prerequisite")
	check(b.campaign.find_stage(1).waves[0].enemies.all(func(d): return d.enemy_technique==UnitDefinition.EnemyTechnique.BASIC),"Opening has no unexplained special technique")
	for advanced in [true,false]:
		b.advanced_ai_enabled = advanced
		var charge_data: UnitDefinition = definition("slime_charger").duplicate()
		charge_data.charge_stun_chance = 100
		var charge = b._from_definition(100,charge_data,Vector2i(2,2),true)
		var ally = b._unit(0,"Contact",Vector2i(3,2),false,1000,0,-1)
		var safe = b._unit(1,"Safe",Vector2i(0,7),false,1000,0,-1)
		ally.def = 100
		charge.action_in = 1
		charge["boss_intent"] = {"phase":1,"label":"Short Charge","direction":Vector2i.RIGHT,"distance":1,"cells":[Vector2i(3,2)],"physical":[],"magic":[]}
		b.units = [ally,safe,charge]
		await b._enemy_turn()
		check(charge.p==Vector2i(3,2) and ally.p==Vector2i(4,2),"Teacher uses the king's actual displacement in both AI modes")
		check(ally.hp==995 and ally.get("stun_turns",0)==1,"One physical contact hit and the same Stun status")
		var rng_state: int = b.rng.state
		var cached: Dictionary = b.enemy_ai.teacher_intent(charge).duplicate(true)
		check(b.enemy_ai.teacher_intent(charge)==cached and b.rng.state==rng_state,"Repeated teacher preview never rerolls")
		var splitter = b._from_definition(100,definition("slime_splitter"),Vector2i(2,2),true)
		splitter.action_in = 1
		b.units = [safe,splitter]
		await b._enemy_turn()
		var babies: Array = b.units.filter(func(u): return u.enemy and u.id!=100)
		check(babies.size()==1 and babies[0].definition==definition("slime_blue"),"Budding teaches summoning one plain Blue Slime")
		check(babies[0].action_in==2 and b._inside(babies[0].p),"Summon lands in an empty cell and cannot act in its birth phase")
		var mage = b._from_definition(100,definition("skeleton_mage"),Vector2i(5,0),true)
		ally.hp = 1000
		ally.p = Vector2i(2,4)
		safe.p = Vector2i(0,7)
		b.units = [ally,safe,mage]
		var mark: Dictionary = b.enemy_ai.teacher_intent(mage)
		var chosen: int = mark.target_id
		var target = b.units[b._by_id(chosen)]
		target.p = Vector2i(2,4)
		var moved: Dictionary = b.enemy_ai.teacher_intent(mage)
		check(moved.target_id==chosen and Vector2i(1,3) in moved.cells and Vector2i(3,5) in moved.cells,"Marked spell follows the same target in a clipped 3x3 square")
		mage.action_in = 1
		await b._enemy_turn()
		check(target.hp<1000 and target.get("burn_turns",0)==1 and target.burn_damage==40,"Actual remote fire spell guarantees the familiar one-turn 4% Burn")
		for key in ["skeleton_sword","skeleton_axe"]:
			var skeleton = b._from_definition(100,definition(key),Vector2i(2,2),true)
			ally.hp = 1000
			ally.stun_turns = 0
			ally.p = Vector2i(2,4) if key=="skeleton_sword" else Vector2i(4,2)
			skeleton.action_in = 1
			b.units = [ally,skeleton]
			var advertised: Array = b.enemy_ai.teacher_intent(skeleton).cells
			check(ally.p in advertised and Vector2i(3,3) not in advertised,"Directional strike is readable and excludes diagonals")
			await b._enemy_turn()
			check(ally.hp<1000 and ally.stun_turns==1,"Directional teacher hits its advertised lane and guarantees Stun")
	b.queue_free()
	await process_frame
	print("STAGE TEACHING: %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)
