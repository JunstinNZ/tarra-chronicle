extends SceneTree

var failures := 0
var checks := 0
func check(ok: bool, label: String):
	checks += 1
	if not ok:
		failures += 1
		push_error(label)
func king(key: String) -> UnitDefinition:
	return load("res://data/units/enemies/bosses/"+key+".tres")
func assert_positions(b):
	for a in b.units:
		check(b._inside(a.p,a.size),"Every live footprint stays within the board")
		for other in b.units:
			if a.id!=other.id: check(not Rect2i(a.p,Vector2i.ONE*a.size).intersects(Rect2i(other.p,Vector2i.ONE*other.size)),"Charge, displacement and summons never overlap")
func _initialize(): run.call_deferred()
func run():
	var b = load("res://scenes/battle/battle.tscn").instantiate()
	b.progression_enabled = false
	b.resume_campaign = false
	b.start_wave = 5
	root.add_child(b)
	await process_frame
	b.cutins_enabled = false
	b.battle_speed = 100.0
	b.attack_warning_time = 0
	check(ContentValidator.campaign_errors(b.campaign).is_empty(),"New boss encounters and grouped summons validate")
	check(b.campaign.find_stage(1).waves[-1].enemies[0]==king("slime_king"),"Stage 1 uses the Slime King")
	check(b.campaign.find_stage(2).waves[-1].enemies[0]==king("skeleton_king"),"Stage 2 uses the Skeleton King")
	for pair in [[3,"skeleton_mage_king"],[4,"goblin_king"],[5,"goblin_mage_king"]]:
		check(b.campaign.find_stage(pair[0]).waves[-1].enemies[0].unit_key==StringName(pair[1]),"Later stages use their newly authored thematic kings")
	for definition in b.unit_catalog:
		if definition.is_boss: check(definition.role==UnitDefinition.Role.NONE,"All bosses are classless")
	for key in ["slime_king","skeleton_king"]:
		check(king(key).full_body!=null and king(key).portrait is AtlasTexture and king(key).portrait.atlas==king(key).full_body,"Original boss illustration and editable portrait are connected")
	var slime = b.units.filter(func(u): return u.enemy)[0]
	for seed in range(1,25):
		b.rng.seed = seed
		slime.p = Vector2i(2,1)
		slime.erase("boss_intent")
		var intent: Dictionary = b.enemy_ai.king_intent(slime)
		check(intent.distance>=2 and intent.distance<=4 and intent.direction in b.DIRS,"Charge chooses a 2-4 cell cardinal move")
		check(b._inside(slime.p+intent.direction*intent.distance,2),"Chosen charge fits the board")
		var state: int = b.rng.state
		check(b.enemy_ai.king_intent(slime)==intent and b.rng.state==state,"Repeated telegraph/inspection does not reroll intent")
	# A four-cell sweep pushes the same ally to the edge, then relocates it sideways.
	var private_data: UnitDefinition = king("slime_king").duplicate()
	private_data.charge_stun_chance = 100
	slime = b._from_definition(100,private_data,Vector2i(0,2),true)
	var ally = b._unit(0,"Contact",Vector2i(2,2),false,1000,0,-1)
	ally.def = 100
	var partner = b._unit(1,"Safe",Vector2i(0,7),false,1000,0,-1)
	b.units = [ally,partner,slime]
	slime["boss_intent"] = {"phase":1,"label":"Royal Charge","direction":Vector2i.RIGHT,"distance":4,"cells":BossRules.charge_cells(slime.p,2,Vector2i.RIGHT,4,6,8),"physical":[],"magic":[],"push":0,"poison":0}
	b.combat_log.clear()
	await b._enemy_turn()
	check(slime.p==Vector2i(4,2),"Slime completes all four cells despite a blocked ally at the edge")
	check(ally.p!=Vector2i(2,2) and ally.hp==986 and ally.get("stun_turns",0)==1,"Charge deals physical ATK/DEF damage once and applies its rolled Stun")
	check(b.combat_log.filter(func(e): return e.kind=="boss_physical" and e.target==0).size()==1,"Repeated pushes in one charge do not multiply damage")
	check(king("slime_king").charge_stun_chance==20,"Fixture never changes the production 20% chance")
	assert_positions(b)
	# The second and fourth boss phases each summon exactly two blue and one green.
	await b._enemy_turn()
	var minions: Array = b.units.filter(func(u): return u.enemy and not u.definition.is_boss)
	check(slime.boss_step==2 and minions.size()==3,"Second phase summons three minions")
	check(minions.filter(func(u): return u.definition.unit_key==&"slime_blue").size()==2 and minions.filter(func(u): return u.definition.unit_key==&"slime_green").size()==1,"Summon composition is two blue and one green")
	check(minions.all(func(u): return u.action_in==2),"Newly summoned minions cannot act in their creation phase")
	assert_positions(b)
	await b._enemy_turn()
	await b._enemy_turn()
	check(b.units.filter(func(u): return u.enemy and not u.definition.is_boss).size()==6,"Fourth phase adds another full three-unit group")
	assert_positions(b)
	# Skeleton magic runs every phase; physical strikes run on phases 2 and 4.
	var skeleton = b._from_definition(100,king("skeleton_king"),Vector2i(2,2),true)
	b.units = [skeleton]
	var positions := [Vector2i(2,5),Vector2i(3,5),Vector2i(1,4),Vector2i(0,2),Vector2i(5,3),Vector2i(0,0)]
	for i in range(positions.size()):
		var member = b._unit(i,"Party",positions[i],false,10000,0,-1)
		member.def = 100
		member.mdef = 0
		b.units.append(member)
	for phase in range(1,5):
		b._tick_player_statuses()
		var intent: Dictionary = b.enemy_ai.king_intent(skeleton)
		intent.target_id = 0
		intent = b.enemy_ai.king_intent(skeleton)
		check(intent.magic.size()==9 and Vector2i(1,4) in intent.magic,"Marked ally has a full centered 3x3 magic area")
		check(intent.physical.size()==(0 if phase%2 else (16 if phase==2 else 12)),"Physical cadence and full two-column/two-row sizes are exact")
		b.combat_log.clear()
		await b._enemy_turn()
		var magic: Array = b.combat_log.filter(func(e): return e.kind=="boss_magic")
		var physical: Array = b.combat_log.filter(func(e): return e.kind=="boss_physical")
		check(magic.size()==3 and magic.all(func(e): return e.amount==28),"Every phase uses MATK/MDEF for all three nearby magic targets")
		for id in [0,1,2]: check(b.units[b._by_id(id)].burn_turns==1,"Every magic survivor has guaranteed one-turn Burn")
		if phase%2:
			check(physical.is_empty(),"Odd phases have no physical strike")
		else:
			var expected: Array = [0,1] if phase==2 else [3,4]
			check(physical.size()==2 and physical.all(func(e): return e.target in expected and e.amount==10),"Alternating physical lane uses ATK/DEF")
			for id in expected: check(b.units[b._by_id(id)].stun_turns==1,"Every physical survivor has guaranteed one-turn Stun")
		check(skeleton.p==Vector2i(2,2),"Skeleton King stays in place")
		assert_positions(b)
	# Marks follow their selected ally while preserving both identity and RNG state.
	var intent: Dictionary = b.enemy_ai.king_intent(skeleton)
	intent.target_id = 0
	b.units[b._by_id(0)].p = Vector2i(1,6)
	var state: int = b.rng.state
	intent = b.enemy_ai.king_intent(skeleton)
	check(intent.target_id==0 and Vector2i(0,5) in intent.magic and b.rng.state==state,"Moving a marked ally moves the square without rerolling")
	# The legacy AI toggle must not disable newly authored boss mechanics.
	b.advanced_ai_enabled = false
	b.combat_log.clear()
	await b._enemy_turn()
	check(b.combat_log.any(func(e): return e.kind=="boss_magic"),"New boss behavior also works with legacy ordinary-enemy AI")
	b.queue_free()
	await process_frame
	print("SLIME / SKELETON KINGS / CHARGE / SUMMON GROUPS / DUAL CADENCE: %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)
