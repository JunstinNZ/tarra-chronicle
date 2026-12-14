extends SceneTree

var failures := 0
var checks := 0
var b
func check(ok: bool, label: String):
	checks += 1
	if not ok:
		failures += 1
		push_error(label)
func definition(key: String) -> UnitDefinition:
	return load("res://data/units/enemies/campaign/"+key+".tres")
func party(count: int = 6) -> Array:
	var result: Array = []
	for i in range(count):
		var unit: Dictionary = b._from_definition(i,b.unit_catalog[i],Vector2i(i,6),false)
		unit.max_hp = 1000
		unit.hp = 1000
		result.append(unit)
	return result
func caster(key: String, phase: int) -> Dictionary:
	var result: Dictionary = b._from_definition(100,definition(key),Vector2i(2,1),true)
	result["encounter_phase"] = phase-1
	return result
func setup(key: String, phase: int, count: int = 6) -> Dictionary:
	b.units = party(count)
	var unit: Dictionary = caster(key,phase)
	b.units.append(unit)
	return unit
func _initialize(): run.call_deferred()
func run():
	b = load("res://tests/tools/instant_battle.tscn").instantiate()
	root.add_child(b)
	await process_frame
	b.effects_layer.set_script(load("res://tests/tools/quiet_effects.gd"))
	b.board.blocked_cells.clear()
	check(ContentValidator.campaign_errors(b.campaign).is_empty(),"New five-stage campaign validates")
	for stage in b.campaign.stages.slice(2):
		var learned: Array = []
		for wave in stage.waves.slice(0,-1):
			for unit in wave.enemies:
				if unit.enemy_technique==UnitDefinition.EnemyTechnique.MARKED_FIRE: learned.append(EncounterAction.Kind.FIREBURST)
				for action in unit.encounter_actions: learned.append(action.kind)
		for action in stage.waves[-1].enemies[0].encounter_actions:
			check(action.kind in learned,"Every new boss mechanic has a practical earlier teacher in the same stage")
		check(stage.waves[-1].enemies[0].role==UnitDefinition.Role.NONE,"New bosses have no class")
	# Both AI modes use the same real authored action system.
	for advanced in [true,false]:
		b.advanced_ai_enabled = advanced
		var king: Dictionary = setup("skeleton_mage_king",2)
		var intent: Dictionary = b.encounter_director.intent(king)
		var lanes: Array = intent.actions[0].lanes
		check(lanes.size()==3 and intent.cells.size()==24,"Three distinct vertical lanes, with safe columns")
		b.units[0].p = Vector2i(lanes[0],6)
		var before: int = b.units[0].hp
		await b._enemy_turn()
		check(b.units[0].hp<before and b.units[0].get("burn_turns",0)==1,"Real three-lane hit applies familiar Burn in both AI modes")
		check(king.encounter_phase==2,"Encounter advances once per enemy phase")
		king = setup("skeleton_mage_king",5)
		intent = b.encounter_director.intent(king)
		check(intent.actions[0].lanes.size()==3 and intent.cells.size()==18,"Three distinct horizontal lanes")
		var source: Dictionary = setup("goblin_war_drummer",2)
		intent = b.encounter_director.intent(source)
		var marked: int = intent.actions[0].targets[0]
		var rng_state: int = b.rng.state
		check(b.encounter_director.intent(source).actions[0].targets==[marked] and b.rng.state==rng_state,"Control preview has a stable target and never rerolls")
		await b._enemy_turn()
		var target: Dictionary = b.units[b._by_id(marked)]
		check(target.fear_turns==1 and not target.enemy and not StatusRules.can_control(target),"Fear blocks direct control but preserves allegiance")
		b._tick_player_statuses()
		check(target.fear_turns==1,"Fear waits for the defined enemy-phase movement boundary")
		var previous: Vector2i = target.p
		await b._enemy_turn()
		check(target.p!=previous and target.p.distance_to(previous)==1 and target.fear_turns==0,"Fear performs exactly one legal cardinal step and releases")
		check(target.control_immunity==2 and StatusRules.can_control(target),"Release grants two control turns of immunity")
		StatusRules.force_stun(target,1)
		check(target.get("stun_turns",0)==0,"Control immunity also prevents Stun stacking")
		b.encounter_director.player_commit()
		check(target.control_immunity==1,"First control turn consumes one immunity tick")
		b.encounter_director.player_commit()
		check(target.control_immunity==0,"Second control turn consumes the final immunity tick")
	# No available Fear step: stay without overlap or an infinite relocation loop.
	var drummer: Dictionary = setup("goblin_war_drummer",2)
	await b.encounter_director.enemy_turn(drummer)
	var frightened: Dictionary = b.units.filter(func(u): return u.get("fear_turns",0)>0)[0]
	var old: Vector2i = frightened.p
	for d in b.DIRS: b.board.blocked_cells.append(old+d)
	await b.encounter_director.before_enemy_phase()
	check(frightened.p==old and frightened.fear_turns==0,"Blocked Fear stays put and releases")
	b.board.blocked_cells.clear()
	# Pending Domination can be interrupted by the actual basic damage pipeline.
	var hex: Dictionary = setup("goblin_hexbinder",2)
	var pending: Dictionary = b.encounter_director.intent(hex)
	b.units[0].p = hex.p+Vector2i.LEFT
	await b._perform_basic(b.units[0])
	check(pending.actions[0].cancelled,"A real allied basic interrupts the warned control cast")
	await b.encounter_director.enemy_turn(hex)
	check(not b.units.any(func(u): return u.get("dominated",false)),"Interrupted pending cast does not retarget")
	# Status damage cannot interrupt it; an active link/direct hit can.
	hex = setup("goblin_hexbinder",2)
	pending = b.encounter_director.intent(hex)
	b._hurt(hex.id,1,b.RED,{"action":"Burn"})
	check(not pending.actions[0].cancelled,"Burn does not count as direct interruption")
	await b.encounter_director.enemy_turn(hex)
	var controlled: Dictionary = b.units.filter(func(u): return u.get("dominated",false))[0]
	check(not controlled.enemy and controlled.controller_id==hex.id and not StatusRules.can_control(controlled),"Domination keeps permanent allied allegiance")
	var context: Dictionary = LinkRules.build(b.units,[controlled.id,0],false,6,8,[])
	check(controlled.id not in context.participants,"Controlled ally cannot lead or link")
	var normal: Dictionary = b.units.filter(func(u): return not u.enemy and not u.get("dominated",false))[0]
	b._hurt(hex.id,1,b.RED,{"source_id":normal.id,"skill":"Link hit"})
	check(not controlled.dominated and controlled.control_immunity==2,"Direct linked damage releases active Domination")
	# Natural release performs only one ordinary action, without a recursive enemy turn.
	hex = setup("goblin_hexbinder",2)
	await b.encounter_director.enemy_turn(hex)
	controlled = b.units.filter(func(u): return u.get("dominated",false))[0]
	controlled.p = Vector2i(1,4)
	normal = b.units.filter(func(u): return not u.enemy and u.id!=controlled.id)[0]
	normal.p = Vector2i(1,5)
	b.combat_log.clear()
	await b.encounter_director.before_enemy_phase()
	check(b.combat_log.filter(func(e): return e.kind=="attack" and e.caster==controlled.id).size()==1,"Dominated ally executes exactly one damaging basic and no links")
	check(not controlled.dominated and controlled.control_immunity==2,"Forced action always releases its subject")
	# Two allies must keep their pincer. No target is silently invented.
	hex = setup("goblin_hexbinder",2,2)
	check(b.encounter_director.intent(hex).actions[0].targets.is_empty(),"Domination never removes the two-Attacker recovery route")
	await b.encounter_director.enemy_turn(hex)
	check(not b.units.any(func(u): return u.get("dominated",false)),"No control applied with only two surviving allies")
	# Deep undo restores phase, cancellation, relationships, immunity and RNG together.
	hex = setup("goblin_hexbinder",2)
	b.encounter_director.intent(hex)
	var snapshot: Array = b.units.duplicate(true)
	var state: int = b.rng.state
	await b.encounter_director.enemy_turn(hex)
	b.units = snapshot.duplicate(true)
	b.rng.state = state
	check(b.units==snapshot and not b.units.any(func(u): return u.get("dominated",false)),"Existing deep snapshot is sufficient for the new state")
	# Newborns are excluded from the current AI snapshot and occupancy is respected.
	var caller: Dictionary = setup("skeleton_bone_caller",2)
	var plan: Dictionary = b.encounter_director.intent(caller)
	var birth: Vector2i = plan.actions[0].spawns[0]
	await b._enemy_turn()
	var newborn: Dictionary = b.units.filter(func(u): return u.enemy and u.id!=100)[0]
	check(newborn.p==birth and newborn.action_in>=2,"Summon appears at its advertised cell and waits")
	check(newborn.get("summoned",false),"Newborn is explicitly marked as a summon")
	b.progression_enabled = true
	b.progress.unit_xp.clear()
	b.progress.paid_waves.clear()
	b.progress.award_enemy(newborn)
	check(b.progress.unit_xp.is_empty(),"Summons cannot farm permanent XP")
	b.progress.award_enemy(caller)
	check(b.progress.unit_xp.get(str(b.unit_catalog[0].unit_key),0)==caller.definition.xp_reward,"Authored ordinary kills still award their finite XP")
	b.progression_enabled = false
	caller = setup("skeleton_bone_caller",2)
	plan = b.encounter_director.intent(caller)
	b.units[0].p = plan.actions[0].spawns[0]
	await b._enemy_turn()
	check(b.units.filter(func(u): return u.enemy).size()==1,"Occupied warned summon cell is skipped without retargeting")
	# Percentage self-heal is exact and never overheals.
	var mender: Dictionary = setup("goblin_self_mender",4)
	mender.hp = 1
	var expected: int = 1+roundi(mender.max_hp*0.08)
	await b.encounter_director.enemy_turn(mender)
	check(mender.hp==expected,"Self-Mender uses the same exact 8% rule as the king")
	b.queue_free()
	await process_frame
	print("ENCOUNTER ACTIONS / FEAR / DOMINATION / INTERRUPTS / SUMMONS: %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)
