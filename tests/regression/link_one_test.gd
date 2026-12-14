extends SceneTree
var failures := 0
var checks := 0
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
	game.cutins_enabled = false
	game.set_battle_speed(2)
	await process_frame
	var keys = ["sword","axe","bow","fire","water","lightning","heal_chain"]
	var names = ["Flash Slash","Axe Cleave","Wind Arrow","Flame Burst","Water Pulse","Thunderbolt","Healing Prayer"]
	for n in range(keys.size()):
		var skill: SkillDefinition = load("res://data/skills/"+keys[n]+".tres")
		check(skill.display_name == names[n], "Existing skill names preserved")
		var owner = game._unit(0,"Attacker",Vector2i(2,3),false,1000,0,-1)
		var other = game._unit(1,"Other Attacker",Vector2i(4,3),false,1000,0,-1)
		var caster = game._unit(2,"Linker",Vector2i(2,6),false,1000,100,-1)
		caster.matk = 80
		caster.skills = [skill]
		var models: Array = [owner,other,caster]
		for y in range(8):
			for x in range(6):
				if Vector2i(x,y) in [owner.p,other.p,caster.p]: continue
				var target = game._unit(100+y*6+x,"Target",Vector2i(x,y),n != 6,1000,0,-1)
				target.hp = 500
				models.append(target)
		var context := {"leaders": [0,1], "participants": [0,1,2], "owners": {0:0,1:1,2:0}, "edges": []}
		var zones = CombatRules.linked_skill_zones(models,caster,skill,context)
		var targets = CombatRules.targets(models,caster,skill,context.participants,[],context)
		var expected_offsets: Array = []
		if keys[n] in ["sword","fire"]: expected_offsets = [Vector2i(0,-1),Vector2i(0,-2),Vector2i(0,1),Vector2i(0,2)]
		elif keys[n] in ["axe","water"]: expected_offsets = [Vector2i(-1,0),Vector2i(-2,0),Vector2i(1,0),Vector2i(2,0)]
		else: expected_offsets = [Vector2i(0,-1),Vector2i(0,1),Vector2i(-1,0),Vector2i(1,0)]
		for target in models:
			var expected = int(target.p-owner.p in expected_offsets and target.enemy == (n != 6))
			if n == 6:
				expected = int(target.p == owner.p or target.p-owner.p in expected_offsets)
				expected += int(target.p-caster.p in expected_offsets)
			check(targets.count(target.id) == expected, "Exact owner-centered range and separate Holy caster cross")
		check(zones.size() == (2 if n == 6 else 1), "Holy has two independent zones")
		game.units = models
		game.combat_log.clear()
		await game._perform_pincer({"leaders":[0,1],"victims":[models[3].id]},context)
		var casts = game.combat_log.filter(func(e): return e.caster == 2 and e.kind == ("heal" if n == 6 else "skill"))
		check(casts.size() == targets.size(), "Real slot-1 execution affects every area recipient")
		if n != 6:
			for hit in casts:
				var magical = n in [3,4,5]
				var expected_mean = 65 if magical else 81
				check(hit.amount >= expected_mean*0.85 and hit.amount <= expected_mean*1.15, "Link damage uses caster ATK/MATK, not the zero-ATK owner")
		check(CombatRules.can_activate(skill,false,caster,3), "Remote Linker can activate slot 1 with one extra participant")
		caster.enemy = true
		check(not CombatRules.can_activate(skill,false,caster,3), "New role link skills are allies-only")
		caster.enemy = false
	# Overlap: an ally at (2,3) lies in the owner cross and caster cross.
	var holy: SkillDefinition = load("res://data/skills/heal_chain.tres")
	var owner = game._unit(0,"Attacker",Vector2i(2,2),false,1000,0,-1)
	var other = game._unit(1,"Attacker",Vector2i(4,2),false,1000,0,-1)
	var caster = game._unit(2,"Holy Linker",Vector2i(2,4),false,1000,0,-1)
	caster.matk = 100
	caster.skills = [holy]
	var recipient = game._unit(3,"Overlap",Vector2i(2,3),false,1000,0,-1)
	var enemy = game._unit(100,"Pincered",Vector2i(3,2),true,10000,0,-1)
	owner.hp = 500
	recipient.hp = 500
	game.units = [owner,other,caster,recipient,enemy]
	var context := {"leaders": [0,1],"participants": [0,1,2],"owners": {0:0,1:1,2:0},"edges": []}
	await game._perform_pincer({"leaders":[0,1],"victims":[100]},context)
	var heals = game.combat_log.filter(func(e): return e.kind == "heal" and e.caster == 2 and e.target == 3)
	check(heals.size() == 2 and recipient.hp >= 650, "Real overlapping Holy zones heal twice")
	check(game.combat_log.any(func(e): return e.kind == "heal" and e.caster == 2 and e.target == 0), "Holy includes the assigned Attacker itself")
	var another = game._unit(4,"Second Holy Linker",Vector2i(2,5),false,1000,0,-1)
	another.matk = 100
	another.skills = [holy]
	game.units.append(another)
	context.participants.append(4)
	context.owners[4] = 0
	recipient.hp = 500
	game.combat_log.clear()
	await game._perform_pincer({"leaders":[0,1],"victims":[100]},context)
	heals = game.combat_log.filter(func(e): return e.kind == "heal" and e.target == 3)
	check(heals.size() == 3 and recipient.hp >= 725, "Multiple Holy Linkers stack their independent zones")
	# A linker on the other side uses its assigned owner, not both Attackers.
	context.owners[2] = 1
	var targets = CombatRules.targets(game.units,caster,holy,context.participants,[100],context)
	check(0 not in targets, "Other-side Attacker is not automatically included")
	var sword: SkillDefinition = load("res://data/skills/sword.tres")
	var boss = game._unit(200,"Boss",Vector2i(1,0),true,1000,0,-1,2)
	context.owners[2] = 0
	check(CombatRules.targets([owner,caster,boss],caster,sword,context.participants,[200],context).count(200) == 1, "A two-cell intersection hits a boss once per zone")
	check(not game.unit_details.describe_skill(holy).is_empty(), "Inspection supports the new target enum")
	for definition in game.unit_catalog:
		if definition.allegiance == UnitDefinition.Allegiance.ALLY:
			check(definition.link_skill_1.target == SkillDefinition.Target.LINKED_ATTACKER, "All existing allies equip their new slot 1")
		elif not definition.is_boss:
			check(definition.skills.all(func(s): return s.effect == SkillDefinition.Effect.NONE), "Enemy loadouts remain untouched")
	game.queue_free()
	await process_frame
	await create_timer(0.25).timeout
	print("LINK ONE AREAS: %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)
