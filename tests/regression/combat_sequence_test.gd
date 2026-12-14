extends SceneTree
var failures: int = 0
var announcements: Array = []
func check(ok: bool, label: String):
	if not ok: failures+=1; push_error(label)
func _initialize(): run.call_deferred()
func run():
	var b = load("res://scenes/battle/battle.tscn").instantiate()
	b.progression_enabled = false
	root.add_child(b)
	await process_frame
	b.battle_speed = 100.0
	b.cutins_enabled = true
	b.effects_layer.link_announced.connect(func(caster,owner,skill):
		announcements.append({"caster":caster,"owner":owner,"skill":skill})
		check(not b.attacker_cuts.visible,"portrait fully disappears before link announcement and damage")
		check(not b.attacker_cuts.exiting,"portrait exit finishes before link damage")
	)
	var a = b._unit(0,"Kain",Vector2i(2,2),false,1000,40,0)
	var z = b._unit(1,"Erin",Vector2i(2,4),false,1000,40,0)
	a.role = UnitDefinition.Role.SWORD
	z.role = UnitDefinition.Role.SWORD
	a.skills = []; z.skills = []
	a.hp = 500; z.hp = 500
	var fire = b._unit(2,"Lucian",Vector2i(2,0),false,1000,10,0)
	fire.matk = 50
	fire.skills = [load("res://data/skills/fire.tres")]
	var healer = b._unit(3,"Walter",Vector2i(2,6),false,1000,10,0)
	healer.matk = 40
	healer.skills = [load("res://data/skills/heal_chain.tres")]
	var enemy = b._unit(100,"Enemy",Vector2i(2,3),true,5000,0,6)
	b.units = [a,z,fire,healer,enemy]
	var context := {"leaders":[0,1],"participants":[0,1,2,3],"owners":{0:0,1:1,2:0,3:1},"edges":[]}
	await b._perform_pincer({"leaders":[0,1],"victims":[100]},context)
	check(b.combat_log.size()>=4,"basic damage, link and healing occur")
	check(b.combat_log[0].kind=="attack" and b.combat_log[0].caster==0,"first basic first")
	check(b.combat_log[1].kind=="attack" and b.combat_log[1].caster==1,"second basic next")
	var healing_started := false
	var skill_seen := false
	for event in b.combat_log:
		if event.kind=="heal": healing_started=true
		if event.kind=="skill":
			skill_seen=true
			check(not healing_started,"all damaging links precede healing")
	check(skill_seen and healing_started,"both link damage and healing resolve")
	check(not b.cutin.playing and not b.cutin.get_node("Panel").visible,"links never invoke portrait cutin")
	check(announcements.any(func(entry): return entry.caster==2 and entry.owner==0),"damage label assigned to first attacker")
	check(announcements.any(func(entry): return entry.caster==3 and entry.owner==1),"heal label assigned to second attacker")
	var callouts: Array = b.effects_layer.get_children().filter(func(child): return child.has_meta("link_owner") and not child.is_queued_for_deletion())
	check(callouts.is_empty(),"owner portrait cuts replace standalone floating link callouts")
	for label in callouts:
		check(label.anchor.x>=0 and label.anchor.x+label.width<=492,"labels stay inside board horizontally")
		var old_age: float = label.age
		get_tree_pause(label,b,old_age)
	b.effects_layer.spawn({"kind":"hit","p":Vector2(123,123),"max":1.0,"color":b.GOLD,"text":"128"})
	var first = b.effects_layer.get_child(b.effects_layer.get_child_count()-1)
	b.effects_layer.spawn({"kind":"hit","p":Vector2(123,123),"max":1.0,"color":b.GOLD,"text":"94"})
	var second = b.effects_layer.get_child(b.effects_layer.get_child_count()-1)
	check(first.number_offset.y<=second.number_offset.y-b.effects_layer.number_stack_gap,"consecutive recipient numbers separate vertically")
	b.effects_layer.clear()
	await process_frame
	check(b.effects_layer.get_child_count()==0,"restart cleanup removes callouts")
	# Two pincers still finish all damage before Cleric recovery.
	var empty_terrain: Array[TerrainPlacement] = []
	b.board.apply_terrain(empty_terrain)
	b.advanced_ai_enabled = false
	b.units = []
	for i in range(4):
		var ally = b._unit(i,"Leader",[Vector2i(1,2),Vector2i(1,4),Vector2i(4,2),Vector2i(4,4)][i],false,1000,40,0)
		ally.role = UnitDefinition.Role.HOLY if i==0 else UnitDefinition.Role.SWORD
		ally.hp=500
		ally.skills=[]
		b.units.append(ally)
	for i in range(2):
		var foe = b._unit(100+i,"Enemy",Vector2i(1 if i==0 else 4,3),true,5000,0,6)
		foe.action_in=99
		b.units.append(foe)
	var patient = b._unit(10,"Adjacent patient",Vector2i(0,2),false,1000,0,0)
	patient.hp = 500
	patient.skills = []
	b.units.append(patient)
	await b._resolve_turn()
	var recovery := false
	var damages: int = 0
	for event in b.combat_log:
		if event.kind in ["heal","basic_heal"]: recovery=true
		if event.kind in ["attack","skill"]:
			damages+=1
			check(not recovery,"multiple pincers finish damage before any recovery")
	check(damages==3 and recovery,"Three offensive leaders damage, then the Cleric heals")
	check(patient.hp>500,"Cleric basic heals an adjacent teammate")
	b.queue_free()
	await process_frame
	print("COMBAT SEQUENCE / OWNER LABELS: %d failures" % failures)
	quit(1 if failures else 0)
func get_tree_pause(label, b, old_age):
	# Callouts use the same live playback-speed field as damage effects.
	b.set_battle_speed(2)
	check(label.playback_speed==2.0 and label.age==old_age,"callout follows live speed without altering state")
