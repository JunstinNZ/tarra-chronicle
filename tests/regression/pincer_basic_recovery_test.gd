extends SceneTree
var failures := 0
func check(ok: bool, label: String):
	if not ok:
		failures+=1
		push_error(label)
func _initialize(): run.call_deferred()
func run():
	var b = load("res://tests/tools/instant_battle.tscn").instantiate()
	b.progression_enabled=false
	root.add_child(b)
	await process_frame
	b.set_process(false)
	b.effects_layer.set_script(load("res://tests/tools/quiet_effects.gd"))
	var terrain: Array[TerrainPlacement] = []
	b.board.apply_terrain(terrain)
	for vertical in [false,true]:
		var a = b._unit(0,"A",Vector2i(2,0) if vertical else Vector2i(0,2),false,1000,30,0)
		var z = b._unit(1,"Z",Vector2i(2,5) if vertical else Vector2i(5,2),false,1000,30,1)
		a.skills=[]
		z.skills=[]
		b.units=[a,z]
		for i in range(1,5): b.units.append(b._unit(100+i,"Victim",Vector2i(2,i) if vertical else Vector2i(i,2),true,1000,0,-1))
		var outside = b._unit(200,"Outside",Vector2i(1,0) if vertical else Vector2i(0,1),true,1000,0,-1)
		b.units.append(outside)
		var group: Dictionary = PincerRules.build(b.units,false,6,8,[])[0]
		check(group.victims.size()==4,"Four continuous enemies form one pincer")
		b.combat_log.clear()
		await b._perform_pincer(group,b._chain_context(group.leaders,false))
		for i in range(1,5):
			check(b.combat_log.filter(func(e):return e.kind=="attack" and e.target==100+i).size()==2,"Each enclosed enemy takes one hit from each attacker")
		check(outside.hp==1000,"Off-line adjacent enemy is not part of this basic pincer")
		b.units[3].hp=0
		check(PincerRules.build(b.units,false,6,8,[]).is_empty(),"Empty cell prevents establishing a new pincer")
	# The second strike keeps the established group even if the first opens a gap.
	for unit in b.units:
		if unit.enemy: unit.hp=1000
	var gap_group: Dictionary = PincerRules.build(b.units,false,6,8,[])[0]
	b.units[b._by_id(101)].hp=1
	b.combat_log.clear()
	await b._perform_pincer(gap_group,b._chain_context(gap_group.leaders,false))
	check(b.combat_log.filter(func(e):return e.kind=="attack" and e.target==101).size()==1,"Dead enemies do not receive a second hit")
	check(b.combat_log.filter(func(e):return e.kind=="attack" and e.target==103).size()==2,"Opening a gap during resolution does not cancel the other Attacker's remaining targets")
	# A far Cleric Linker heals around his own position, not the Attacker.
	var a = b._unit(0,"A",Vector2i(0,2),false,1000,30,0)
	var z = b._unit(1,"Z",Vector2i(2,2),false,1000,30,1)
	var healer = b._unit(2,"Walter",Vector2i(0,5),false,1000,999,2)
	healer.matk=40
	healer.hp=300
	var patient = b._unit(3,"Local",Vector2i(1,5),false,1000,0,0)
	patient.hp=300
	var far = b._unit(4,"Far",Vector2i(2,3),false,1000,0,0)
	far.hp=300
	var enemy = b._unit(100,"Target",Vector2i(1,2),true,1000,0,-1)
	var nearby_enemy = b._unit(101,"Near Cleric",Vector2i(0,6),true,1000,0,-1)
	b.units=[a,z,healer,patient,far,enemy,nearby_enemy]
	for unit in b.units: unit.skills=[]
	var group = PincerRules.build(b.units,false,6,8,[])[0]
	var context = b._chain_context(group.leaders,false)
	check(2 in context.participants and 2 not in group.leaders,"Cleric participates as remote Linker without equipped links")
	b.combat_log.clear()
	await b._perform_pincer(group,context)
	check(patient.hp>=336 and patient.hp<=344,"Remote Cleric's basic heals only adjacent ally with MATK x1")
	check(healer.hp==300 and far.hp==300,"Cleric neither self-heals nor heals around remote Attacker")
	check(nearby_enemy.hp==1000 and b.combat_log.all(func(e):return e.kind!="attack" or e.caster!=2),"Cleric never damages enemies even with high ATK")
	# Cleric as a direct attacker still establishes a pincer but replaces damage with healing.
	healer.p=a.p
	a.p=Vector2i(5,7)
	patient.p=Vector2i(0,1)
	patient.hp=300
	b.combat_log.clear()
	group=PincerRules.build(b.units,false,6,8,[])[0]
	await b._perform_pincer(group,b._chain_context(group.leaders,false))
	check(patient.hp>300 and b.combat_log.filter(func(e):return e.kind=="attack" and e.target==100).size()==1,"Direct Cleric pincer has one damaging partner and one healing Cleric")
	check(BasicAttackRules.pincer_targets([enemy],z,[100,100])==[100],"Repeated footprint references affect a target once per attacker")
	var controlled: Dictionary = healer.duplicate()
	controlled.enemy=true
	b.combat_log.clear()
	var before = patient.hp
	await b._perform_basic(controlled)
	check(patient.hp==before and b.combat_log.all(func(e):return e.kind!="attack"),"Even a controlled allied Cleric retains a non-damaging basic")
	b.queue_free()
	await process_frame
	print("ENCLOSED ENEMIES / CLERIC ATTACKER AND LINKER RECOVERY: %d failures" % failures)
	quit(1 if failures else 0)
