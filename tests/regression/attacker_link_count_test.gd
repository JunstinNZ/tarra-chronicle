extends SceneTree
var failures := 0
var checks := 0
class RecordingCutin:
	extends CanvasLayer
	var records: Array = []
	func play_unit(definition, count, label):
		records.append({"name":definition.display_name,"count":count,"skill":label})
func check(ok: bool, label: String):
	checks += 1
	if not ok:
		failures += 1
		push_error(label)
func _initialize(): call_deferred("run")
func run():
	var game = load("res://scenes/battle/battle.tscn").instantiate()
	game.progression_enabled = false
	game.advanced_ai_enabled = false
	root.add_child(game)
	game.set_battle_speed(2)
	game.cutins_enabled = false
	await process_frame
	var empty_terrain: Array[TerrainPlacement] = []
	game.board.apply_terrain(empty_terrain)
	# Exact user screenshot: left Fire Attacker has one Linker; right Water has two.
	game.units = [game._from_definition(3,game.unit_catalog[3],Vector2i(1,1),false),game._from_definition(5,game.unit_catalog[5],Vector2i(3,1),false),game._from_definition(0,game.unit_catalog[0],Vector2i(1,3),false),game._from_definition(1,game.unit_catalog[1],Vector2i(3,5),false),game._from_definition(4,game.unit_catalog[4],Vector2i(3,6),false),game._from_definition(2,game.unit_catalog[2],Vector2i(0,7),false),game._from_definition(100,game.unit_catalog[7],Vector2i(2,1),true)]
	var context = game._chain_context([3,5],false)
	check(context.participants.size() == 5,"Fixture reproduces former misleading five-person label")
	for id in [5,1,4]: check(CombatRules.attacker_link_count(context,id)==2,"Garr, Lena and Erin share Garr's two-Linker count")
	for id in [3,0]: check(CombatRules.attacker_link_count(context,id)==1,"Lucian and Kain share Lucian's one-Linker count")
	check(CombatRules.attacker_link_count(context,2)==0,"Unconnected Holy unit does not receive a count")
	var skills: Array[SkillDefinition] = []
	for n in range(3):
		var skill := SkillDefinition.new()
		skill.display_name="Tier %d"%(n+1)
		skill.power=0
		skills.append(skill)
	for unit in game.units:
		unit.atk=0
		unit.skills=[]
		if unit.id in context.participants: unit.skills=skills
	game.units[game._by_id(100)].hp=10000
	var recorder := RecordingCutin.new()
	game.add_child(recorder)
	var original_cutin=game.cutin
	game.cutin=recorder
	game.cutins_enabled=true
	await game._perform_pincer({"leaders":[3,5],"victims":[100]},context)
	for id in context.participants:
		var count=CombatRules.attacker_link_count(context,id)
		var casts=game.combat_log.filter(func(e):return e.kind=="skill" and e.caster==id)
		check(casts.size()==count,"Actual casts unlock only the owning side's slots")
	for record in recorder.records:
		check(record.count == (2 if record.name in ["Garr","Lena","Erin"] else 1),"Cut-in receives side Linkers only, never total participants")
	game.cutin=original_cutin
	game.cutins_enabled=false
	game.units=[]
	var positions=[Vector2i(1,2),Vector2i(3,2),Vector2i(1,0),Vector2i(1,4),Vector2i(1,6)]
	for id in range(5):
		var unit=game._unit(id,"Ally",positions[id],false,100,0,-1)
		if id in [0,2]: unit.skills=skills
		game.units.append(unit)
	game.units.append(game._unit(100,"Target",Vector2i(2,2),true,10000,0,-1))
	var three_context=game._chain_context([0,1],false)
	game.combat_log.clear()
	await game._perform_pincer({"leaders":[0,1],"victims":[100]},three_context)
	check(game.combat_log.filter(func(e):return e.kind=="skill" and e.skill=="Tier 3").size()==2,"Three Linkers on one side unlock real slot-3 casts for its Attacker and Linker")
	# All 0-4 Linkers on one side: ensure slot 3 remains available and counts are deduplicated.
	for count in range(5):
		var fixture={"leaders":[0,1],"participants":[0,1],"owners":{0:0,1:1}}
		for n in range(count):
			fixture.participants.append(n+2)
			fixture.participants.append(n+2)
			fixture.owners[n+2]=0
		check(CombatRules.attacker_link_count(fixture,0)==count,"Unique owned Linkers only")
		check(CombatRules.unlocked_link_slots(fixture,0)==mini(3,count),"Owned count cumulatively unlocks slots through tier 3")
		check(CombatRules.unlocked_link_slots(fixture,1)==0,"Opposite Attacker never borrows slot unlocks")
	game.queue_free()
	await process_frame
	await create_timer(0.25).timeout
	print("PER-ATTACKER LINK COUNTS: %d checks, %d failures"%[checks,failures])
	quit(1 if failures else 0)
