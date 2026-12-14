extends SceneTree

var failures := 0
var checks := 0
func check(ok: bool, label: String):
	checks += 1
	if not ok:
		failures += 1
		push_error(label)
func skill(key: String) -> SkillDefinition:
	return load("res://data/skills/role_links/" + key + ".tres")
func _initialize(): run.call_deferred()
func run():
	var b = load("res://scenes/battle/battle.tscn").instantiate()
	b.progression_enabled = false
	root.add_child(b)
	await process_frame
	b.cutins_enabled = false
	b.battle_speed = 100.0
	b.basic_hit_interval = 0
	b.link_text_lead = 0
	b.link_hit_interval = 0
	var empty: Array[TerrainPlacement] = []
	b.board.apply_terrain(empty)
	check(b.content_catalog.validation_errors().is_empty(),"New role skills are registered, editable and valid")
	for definition in b.content_catalog.units:
		if definition.is_boss: continue
		if definition.allegiance == UnitDefinition.Allegiance.ENEMY:
			check(definition.skills.all(func(s): return s.effect == SkillDefinition.Effect.NONE),"Enemies receive no allied role skills")
		else:
			check(definition.skills.size()==3 and definition.link_skill_1.allies_only and definition.link_skill_2.allies_only,"Allies equip role slots")
			if definition.role == UnitDefinition.Role.MAGE:
				check(definition.link_skill_3.effect==SkillDefinition.Effect.MAGIC_DAMAGE and definition.link_skill_3.element==definition.element,"Mage slot 3 uses its own element")
			for entry in definition.skills:
				check(entry.minimum_level==1,"No unrequested level gate on role skills")
	var owner = b._unit(0,"Owner",Vector2i(2,2),false,1000,100,-1)
	owner.matk = 100
	owner.role = UnitDefinition.Role.SWORD
	owner.skills = []
	var other = b._unit(1,"Other",Vector2i(2,4),false,1000,0,-1)
	other.skills = []
	var caster = b._unit(2,"Linker",Vector2i(2,6),false,1000,100,-1)
	caster.matk = 100
	caster.skills = []
	var filler = b._unit(3,"Linker 2",Vector2i(5,7),false,1000,0,-1)
	filler.skills = []
	var victim = b._unit(100,"Enemy",Vector2i(2,3),true,10000,0,-1)
	victim.def = 0
	victim.mdef = 0
	var context := {"leaders":[0,1],"participants":[0,1,2,3],"owners":{0:0,1:1,2:0,3:0},"edges":[]}
	var group := {"leaders":[0,1],"victims":[100]}
	b.units = [owner,other,caster,filler,victim]
	for prefix in ["sword","axe","bow"]:
		for slot in [1,3]:
			var ability = skill(prefix+"_"+str(slot))
			var cells = CombatRules.linked_skill_cells(b.units,caster,ability,context,6,8)
			for y in range(8):
				for x in range(6):
					var dx: int = absi(x-owner.p.x)
					var dy: int = absi(y-owner.p.y)
					var expected := false
					if prefix=="sword": expected = (dx<=1 and dx+dy>0) if slot==3 else dx==0 and dy>0 and dy<=2
					elif prefix=="axe": expected = (dy<=1 and dx+dy>0) if slot==3 else dy==0 and dx>0 and dx<=2
					else: expected = ((dx==0 and dy>0) or (dy==0 and dx>0)) and (slot==3 or dx+dy<=1)
					check((Vector2i(x,y) in cells)==expected,"Exact attacker-centered physical range")
	var saved_owner_position: Vector2i = owner.p
	owner.p = Vector2i.ZERO
	for key in ["sword_3","axe_3"]:
		var edge_cells := CombatRules.linked_skill_cells(b.units,caster,skill(key),context,6,8)
		check(edge_cells.size()==(15 if key=="sword_3" else 11),"Three-wide Link3 clips to two lanes at board corner")
		check(edge_cells.all(func(cell): return cell.x>=0 and cell.y>=0 and cell.x<6 and cell.y<8),"Wide Link3 never previews outside board")
	owner.p = saved_owner_position
	var large = b._unit(103,"Large target",Vector2i(1,3),true,1000,0,-1,2)
	b.units.append(large)
	var wide_targets := CombatRules.targets(b.units,caster,skill("sword_3"),context.participants,group.victims,context)
	check(wide_targets.count(large.id)==1,"A wide Link3 hits a multi-cell target only once")
	b.units.erase(large)
	var mage = skill("mage_1")
	for key in ["fire_3","water_3"]:
		var ultimate := skill(key)
		var cross := CombatRules.linked_skill_cells(b.units,caster,ultimate,context,6,8)
		for y in range(8):
			for x in range(6):
				var expected: bool = (x==owner.p.x or y==owner.p.y) and Vector2i(x,y)!=owner.p
				check((Vector2i(x,y) in cross)==expected,"Mage Link3 covers full attacker-centered cross without origin")
		check(ultimate.power==1.0 and ultimate.allies_only,"Mage Link3 retains standard power and allied restriction")
	var square = CombatRules.linked_skill_cells(b.units,caster,mage,context,6,8)
	check(square.size()==9 and Vector2i(1,1) in square and Vector2i(3,3) in square,"Mage uses a complete 3x3 square")
	for element in [SkillDefinition.Element.FIRE,SkillDefinition.Element.WATER,SkillDefinition.Element.LIGHTNING]:
		caster.element = element
		victim.element = element
		check(CombatRules.affinity(caster,victim,true,mage)==1.0,"Shared Mage skill inherits caster element")
		check(b.unit_details.describe_skill(mage).contains("3 x 3"),"Square skill inspection is supported")
	victim.element = SkillDefinition.Element.NONE
	for prefix in ["sword","axe","bow","mage"]:
		var bonus = skill(prefix+"_2")
		var activations = [{"caster":caster.id,"skill":bonus}]
		var empowered = CombatRules.pincer_caster(caster,activations)
		var expected := 110.0 if prefix in ["sword","axe"] else 105.0
		var magical: bool = prefix=="mage"
		check(is_equal_approx(empowered.atk,100.0 if magical else expected),"Physical classes boost ATK only; Mage leaves ATK unchanged")
		check(is_equal_approx(empowered.matk,expected if magical else 100.0),"Mage boosts MATK only; physical classes leave MATK unchanged")
		var neutral := {"def":0,"mdef":0,"weapon":0,"element":0}
		check(CombatRules.damage(empowered,neutral,1.0,magical,1.0)==roundi(expected),"Selected damage channel uses the bonus")
		check(CombatRules.damage(empowered,neutral,1.0,not magical,1.0)==100,"Unselected damage channel is unchanged")
		var description: String = b.unit_details.describe_skill(bonus)
		check(("ATK is unchanged" if magical else "MATK is unchanged") in description,"Inspection identifies the stat that remains unchanged")
		check(CombatRules.pincer_caster(owner,activations).atk==100,"Linker buff never transfers to owner")
		check(caster.atk==100 and caster.matk==100 and CombatRules.pincer_caster(caster,[]).atk==100,"Buff never persists or mutates source stats")
		check(not CombatRules.can_activate(bonus,false,{"enemy":true,"hp":100,"max_hp":100},6),"Buff cannot activate for enemy")
	# Two Linkers activate slots 1 and 2, and a leader's own modifier affects its basic.
	owner.skills = [skill("sword_1"),skill("sword_2"),skill("sword_3")]
	var prepared = b._prepare_pincer(group,context)
	check(prepared.size()==2 and prepared.all(func(a): return a.skill!=skill("sword_3")),"Two Linkers cumulatively unlock only slots 1 and 2")
	b.rng.seed = 938
	b.combat_log.clear()
	await b._perform_pincer(group,context)
	var basic = b.combat_log.filter(func(e): return e.kind=="attack" and e.caster==0)
	var links = b.combat_log.filter(func(e): return e.kind=="skill" and e.caster==0)
	check(basic.size()==1 and basic[0].amount>=99 and basic[0].amount<=121,"Activated modifier affects actual basic damage before link presentation")
	check(links.size()==1 and links[0].amount>=99 and links[0].amount<=121,"Same modifier affects actual link damage")
	check(owner.atk==100,"Actual pincer leaves persistent stats untouched")
	owner.skills = []
	# Holy slot 1 includes its Attacker center; slot 3 heals all living allies.
	var recipient = b._unit(4,"Patient",Vector2i(2,1),false,1000,0,-1)
	recipient.hp = 100
	var far = b._unit(5,"Far patient",Vector2i(2,0),false,1000,0,-1)
	far.hp = 100
	b.units.append(recipient)
	b.units.append(far)
	caster.role = UnitDefinition.Role.HOLY
	caster.element = SkillDefinition.Element.HOLY
	caster.skills = [skill("holy_1"),skill("holy_2"),skill("holy_3")]
	var adjacent = CombatRules.targets(b.units,caster,skill("holy_1"),context.participants,[100],context)
	check(recipient.id in adjacent and owner.id in adjacent and far.id not in adjacent and victim.id not in adjacent,"Holy short cross heals Attacker center plus adjacent allies, excluding distant allies and enemies")
	var full = CombatRules.targets(b.units,caster,skill("holy_3"),context.participants,[100],context)
	check(recipient.id in full and far.id in full and owner.id in full and caster.id in full and filler.id in full and victim.id not in full,"Holy Link3 includes caster, Attacker and off-axis allies, excluding enemies")
	far.hp = 0
	check(far.id not in CombatRules.targets(b.units,caster,skill("holy_3"),context.participants,[100],context),"Holy all-party heal never revives defeated allies")
	far.hp = 100
	owner.hp = 100
	b.combat_log.clear()
	await b._perform_pincer(group,context)
	check(owner.get("regeneration",[]).size()==1,"Holy Link1 applies Link2 regeneration to the central Attacker")
	check(recipient.hp==100 and recipient.get("regeneration",[]).size()==1,"Slot 2 replaces instant link healing with a recovery pool")
	var total: int = recipient.regeneration[0].remaining
	check(total>=75 and total<=125,"Regeneration preserves the rolled original healing total")
	for tick in range(3): b._tick_regeneration()
	check(recipient.hp==100+total and recipient.regeneration.is_empty(),"Three ticks preserve total exactly including integer remainders")
	b._tick_regeneration()
	check(recipient.hp==100+total,"Expired regeneration never ticks again")
	context.participants.append(recipient.id)
	context.owners[recipient.id] = 0
	prepared = b._prepare_pincer(group,context)
	check(prepared.size()==3,"Three same-side Linkers activate all three Holy slots")
	await b._perform_pincer(group,context)
	check(recipient.regeneration.size()==2 and far.get("regeneration",[]).size()==1,"Actual Holy slots 1 and 3 overlap as independent recovery pools")
	recipient.regeneration.clear()
	far.regeneration.clear()
	context.participants.erase(recipient.id)
	context.owners.erase(recipient.id)
	b._queue_regeneration(recipient,caster,skill("holy_1"),10,3)
	b._queue_regeneration(recipient,caster,skill("holy_3"),11,3)
	var before: int = recipient.hp
	for tick in range(3): b._tick_regeneration()
	check(recipient.hp==before+21,"Independent applications and overlapping healing stack")
	b._queue_regeneration(recipient,caster,skill("holy_1"),100,3)
	recipient.hp = 0
	b._tick_regeneration()
	check(recipient.hp==0 and not recipient.has("regeneration"),"Recovery never revives defeated recipients")
	# Missing slot 2 keeps link healing instant; Cleric basics also recover instantly.
	caster.skills = [skill("holy_1")]
	owner.hp = 100
	owner.erase("regeneration")
	recipient.hp = 100
	b.combat_log.clear()
	await b._perform_pincer(group,context)
	check(owner.hp>100 and not owner.has("regeneration"),"Holy Link1 immediately heals central Attacker without Link2")
	check(recipient.hp>100 and not recipient.has("regeneration"),"Holy without slot 2 restores immediately")
	check(BasicAttackRules.magical(caster) and BasicAttackRules.healing(caster),"Cleric basic uses MATK for recovery, never offensive magic")
	# Recovery is part of the existing battle snapshot and survives continuous waves.
	b._queue_regeneration(recipient,caster,skill("holy_1"),33,3)
	var saved_units: Array = b.units.duplicate(true)
	b._tick_regeneration()
	check(saved_units.filter(func(u): return u.id==4)[0].regeneration[0].ticks==3,"Undo snapshot owns an independent recovery state")
	var saved_position: Vector2i = recipient.p
	b.wave = 2
	b.wave_controller._spawn_wave()
	check(recipient.regeneration.size()==1 and recipient.p==saved_position,"Wave transition preserves allied recovery and positions")
	b._restart(false)
	check(b.units.all(func(u): return u.get("regeneration",[]).is_empty()),"Restart clears temporary recovery without changing saved progression")
	b.queue_free()
	await process_frame
	print("ALLIED ROLE LINKS / MODIFIERS / REGENERATION: %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)
