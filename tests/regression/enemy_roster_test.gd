extends SceneTree

var failures := 0
var checks := 0
const KEYS = ["slime_blue","slime_green","slime_red","skeleton_sword","skeleton_axe","skeleton_bow","skeleton_mage","goblin_sword","goblin_axe","goblin_bow","goblin_healer","slime_charger","slime_splitter"]
const STAGES = [[1,2,11,12,13,14],[1,2,6,7,8,10],[2,6,7,8,9,10,11,12,13,14,15,18,20],[2,3,16,17,20],[2,3,16,17,18,20],[2,3,11,12,13,14,15,18],[2,3,17],[4,5,6,7,8,9,19],[4,5,16,18,19,20],[4,5,6,7,8,9,10,18,19],[5],[1],[1]]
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
	b.cutins_enabled = false
	root.add_child(b)
	await process_frame
	b.battle_speed = 100.0
	b.attack_warning_time = 0
	b.attack_recovery_time = 0
	b.resolution_lead_time = 0
	var empty: Array[TerrainPlacement] = []
	b.board.apply_terrain(empty)
	b.board.blocked_cells.clear()
	check(b.content_catalog.validation_errors().is_empty(),"Catalog with new enemies validates")
	check(ContentValidator.campaign_errors(b.campaign).is_empty(),"Stage restrictions and summon definitions validate")
	for i in range(KEYS.size()):
		var data = definition(KEYS[i])
		check(data.encounter_enabled and Array(data.allowed_stages)==STAGES[i],"Exact authored stage availability")
		check(data.skills.size()==3 and data.skills.all(func(s): return s.effect==SkillDefinition.Effect.NONE),"New enemies have three editable empty link slots")
		check(data.full_body!=null and data.portrait is AtlasTexture and data.portrait.atlas==data.full_body,"Generated full body and editable board portrait are connected")
		var enemy = b._from_definition(100,data,Vector2i(2,3),true)
		var offsets = BasicAttackRules.offsets(enemy)
		var reach := 2 if KEYS[i].begins_with("skeleton") else 1
		check(offsets.size()==reach*(2 if data.basic_shape!=UnitDefinition.BasicShape.CROSS else 4),"Exact authored enemy reach")
		for y in range(-2,3):
			for x in range(-2,3):
				check((Vector2i(x,y) in offsets)==((x==0 and absi(y)>0 and absi(y)<=reach and data.basic_shape!=UnitDefinition.BasicShape.HORIZONTAL) or (y==0 and absi(x)>0 and absi(x)<=reach and data.basic_shape!=UnitDefinition.BasicShape.VERTICAL)),"No diagonals or extra cells in enemy pattern")
		check(BasicAttackRules.healing(enemy)==(KEYS[i]=="goblin_healer"),"Only the Holy goblin has healing basics")
		check(BasicAttackRules.magical(enemy)==(KEYS[i] in ["skeleton_mage","goblin_healer"]),"Correct physical or magical channel")
		if KEYS[i].begins_with("slime"):
			check(data.role==UnitDefinition.Role.NONE and data.weapon==SkillDefinition.Weapon.NONE,"Slimes have neither a class nor weapon affinity")
		if KEYS[i]=="skeleton_mage": check(data.burn_chance==100 and data.burn_duration==1 and data.burn_ratio==0.04 and data.element==SkillDefinition.Element.FIRE,"Fire skeleton has approved burn settings")
		if KEYS[i] in ["goblin_sword","goblin_axe","goblin_bow"]: check(data.stun_chance==20 and data.stun_duration==1,"Armed goblins have approved stun settings")
	for stage in b.campaign.stages:
		var appeared: Array[String] = []
		for wave in stage.waves:
			for data in wave.enemies:
				if data.is_boss:
					if data.summon!=null: check(str(data.summon.unit_key) in KEYS and stage.stage_number in data.summon.allowed_stages,"Boss summons use allowed new enemies only")
					for summoned in data.summon_groups: check(str(summoned.unit_key) in KEYS and stage.stage_number in summoned.allowed_stages,"Grouped summons use allowed new enemies only")
					continue
				# Acts 2-4 (stage 6+) also field act-specific expansion units and the retained teacher definitions.
				var act_roster: bool = stage.stage_number>=6 and (data.resource_path.begins_with("res://data/units/enemies/expansion/") or data.resource_path.get_base_dir()=="res://data/units/enemies")
				check((str(data.unit_key) in KEYS or data.resource_path.begins_with("res://data/units/enemies/campaign/") or act_roster) and stage.stage_number in data.allowed_stages,"Every ordinary spawn uses the new allowed roster")
				appeared.append(str(data.unit_key))
		for i in range(KEYS.size()):
			if stage.stage_number in STAGES[i]: check(KEYS[i] in appeared,"Each requested enemy appears in each specified stage")
	# Color communicates strength at equal levels, including after level growth.
	for level in range(1,31):
		var tiers: Array = []
		for key in ["slime_blue","slime_green","slime_red"]:
			var model = b._from_definition(100,definition(key),Vector2i.ZERO,true)
			ProgressionRules.apply(model,level)
			tiers.append(model)
		for field in ["max_hp","atk","matk","def","mdef"]:
			check(tiers[0][field]<tiers[1][field] and tiers[1][field]<tiers[2][field],"Blue < Green < Red at each matching level")
	# Real Holy enemy action restores its side, excludes itself, and never hurts allies.
	var healer = b._from_definition(100,definition("goblin_healer"),Vector2i(2,2),true)
	healer.matk = 100
	healer.hp = 50
	var patient = b._from_definition(101,definition("slime_blue"),Vector2i(2,3),true)
	patient.hp = 10
	var ally = b._unit(0,"Ally",Vector2i(3,2),false,1000,10,-1)
	b.units = [healer,patient,ally]
	await b._perform_basic(healer)
	check(patient.hp>10 and healer.hp==50 and ally.hp==1000,"Actual enemy healing targets allies only without self-healing")
	# Force 100% only on a private definition to verify actual AI on-hit timing.
	var fire_data = definition("skeleton_mage").duplicate()
	fire_data.burn_chance = 100
	var fire = b._from_definition(100,fire_data,Vector2i(2,2),true)
	fire.action_in = 1
	ally.p = Vector2i(2,4)
	ally.hp = 1000
	ally.skills = []
	b.units = [fire,ally]
	for y in range(8):
		for x in range(6): b.board.blocked_cells.append(Vector2i(x,y))
	await b._enemy_turn()
	check(ally.hp<1000 and ally.get("burn_turns",0)==1 and ally.burn_damage==40,"Real two-cell fire hit applies a one-turn 4% burn")
	var damaged: int = ally.hp
	b._tick_player_statuses()
	check(ally.hp==damaged-40 and ally.burn_turns==0,"Burn first ticks after the next player action and expires")
	b._tick_player_statuses()
	check(ally.hp==damaged-40,"Expired burn cannot tick twice")
	check(definition("skeleton_mage").burn_chance==100,"Integration fixture never mutates shared chance")
	# Stun prevents direct control but permits swaps and ordinary pincer participation.
	var goblin_data = definition("goblin_sword").duplicate()
	goblin_data.stun_chance = 100
	var goblin = b._from_definition(100,goblin_data,Vector2i(2,2),true)
	goblin.action_in = 1
	ally.p = Vector2i(2,3)
	ally.hp = 1000
	b.units = [goblin,ally]
	await b._enemy_turn()
	check(ally.get("stun_turns",0)==1 and not StatusRules.can_control(ally),"Actual goblin hit disables direct control")
	b._begin(ally.p)
	check(not b.dragging,"Stunned ally cannot start a drag")
	b.board.blocked_cells.clear()
	var partner = b._unit(1,"Partner",Vector2i(1,3),false,1000,10,-1)
	partner.skills = []
	b.units.append(partner)
	b._begin(partner.p)
	b._drag_to(Vector2i(2,3))
	check(ally.p==Vector2i(1,3) and partner.p==Vector2i(2,3),"Healthy ally can swap a stunned unit")
	b.dragging = false
	b.selected = -1
	ally.p = Vector2i(2,3)
	partner.p = Vector2i(2,1)
	b.combat_log.clear()
	await b._perform_pincer({"leaders":[0,1],"victims":[100]},{"leaders":[0,1],"participants":[0,1],"owners":{0:0,1:1},"edges":[]})
	check(b.combat_log.any(func(e): return e.kind=="attack" and e.caster==0),"Stunned ally still participates in pincer attacks")
	b._tick_player_statuses()
	check(StatusRules.can_control(ally),"Stun expires after exactly one committed player action")
	# Zero chance is deterministic and a dead target never acquires a status.
	goblin_data.stun_chance = 0
	ally.stun_turns = 0
	check(StatusRules.apply_on_hit(goblin,ally,b.rng).is_empty(),"Zero chance never applies stun")
	goblin_data.stun_chance = 100
	ally.hp = 0
	check(StatusRules.apply_on_hit(goblin,ally,b.rng).is_empty(),"Fatal hits do not attach a status to a corpse")
	# If every ally is stunned, the next control turn automatically passes once.
	ally.hp = 1000
	ally.atk = 0
	ally.p = Vector2i(2,3)
	ally.stun_turns = 0
	partner.hp = 1000
	partner.atk = 0
	partner.p = Vector2i(1,2)
	goblin.hp = goblin.max_hp
	goblin.action_in = 1
	goblin.action_interval = 99
	b.units = [ally,partner,goblin]
	for y in range(8):
		for x in range(6): b.board.blocked_cells.append(Vector2i(x,y))
	var previous_turn: int = b.turn
	await b._resolve_turn()
	check(b.turn==previous_turn+2 and StatusRules.can_control(ally) and StatusRules.can_control(partner) and not b.busy,"All-stunned party passes its control turn without a soft lock")
	b.queue_free()
	await process_frame
	print("NEW ENEMY ROSTER / STAGES / BASIC ACTIONS / BURN / STUN: %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)
