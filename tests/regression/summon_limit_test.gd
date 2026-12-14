extends SceneTree
var failures := 0
var b
func check(ok: bool, label: String):
	if not ok:
		failures += 1
		push_error(label)
func alive() -> int:
	return b.units.filter(func(u): return u.enemy and u.hp>0).size()
func setup(data: UnitDefinition, count: int) -> Dictionary:
	b.units.clear()
	var caster = b._from_definition(100,data,Vector2i(0,0),true)
	caster.size = 1
	caster.boss_step = maxi(1,data.summon_interval)
	b.units.append(caster)
	var slime = load("res://data/units/enemies/new_roster/slime_blue.tres")
	for i in range(1,count):
		b.units.append(b._from_definition(100+i,slime,Vector2i(i%6,floori(i/6.0)),true))
	return caster
func invoke(mode: int, caster: Dictionary, action: EncounterAction):
	if mode==0: b.enemy_ai._king_summons(caster)
	elif mode==1: b.enemy_ai.summon_units(caster)
	else: b.encounter_director._summon(caster,{"data":action,"spawns":[Vector2i(0,5),Vector2i(1,5),Vector2i(2,5)]})
func _initialize(): run.call_deferred()
func run():
	b = load("res://scenes/battle/battle.tscn").instantiate()
	b.progression_enabled=false
	b.resume_campaign=false
	root.add_child(b)
	await process_frame
	var data: UnitDefinition = load("res://data/units/enemies/bosses/slime_king.tres").duplicate()
	data.summon_cap=48
	data.summon=load("res://data/units/enemies/new_roster/slime_blue.tres")
	data.summon_count=3
	var action = EncounterAction.new()
	action.summon_definition=data.summon
	action.summon_cap=12
	for mode in range(3):
		var caster = setup(data,7)
		invoke(mode,caster,action)
		check(alive()==8,"All summon paths fill only the last slot, including boss: %d"%mode)
		invoke(mode,caster,action)
		check(alive()==8,"Repeated summons stop at eight: %d"%mode)
		b.units[1].hp=0
		invoke(mode,caster,action)
		check(alive()==8,"A dead enemy frees one population slot: %d"%mode)
		caster=setup(data,10)
		invoke(mode,caster,action)
		check(alive()==10,"Already crowded authored waves gain no new enemies: %d"%mode)
	b.queue_free()
	await process_frame
	print("SUMMON LIMIT: %d failures"%failures)
	quit(1 if failures else 0)
