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
	await process_frame
	var skills: Array[SkillDefinition] = []
	for n in range(3):
		var skill := SkillDefinition.new()
		skill.display_name = "Tier %d" % (n+1)
		skill.skill_key = StringName("tier_%d" % (n+1))
		skill.power = 0.1
		skills.append(skill)
	var extra_positions = [Vector2i(1,4),Vector2i(1,6),Vector2i(3,4),Vector2i(3,6)]
	for extra_count in range(5):
		var a = game._unit(0,"A",Vector2i(1,2),false,100,100,-1)
		var b = game._unit(1,"B",Vector2i(3,2),false,100,0,-1)
		a.role = UnitDefinition.Role.AXE
		b.role = UnitDefinition.Role.AXE
		a.skills = skills
		var victim = game._unit(100,"Pincered",Vector2i(2,2),true,10000,0,-1)
		var side = game._unit(101,"Remote range",Vector2i(2,4),true,10000,0,-1)
		game.units = [a,b,victim,side]
		for n in range(extra_count):
			var ally = game._unit(2+n,"Link",extra_positions[n],false,100,100,-1)
			ally.role = UnitDefinition.Role.AXE
			if n == 0: ally.skills = skills
			game.units.append(ally)
		var group := {"leaders": [0,1], "victims": [100]}
		var context = game._chain_context(group.leaders,false)
		check(CombatRules.extra_link_count(context.participants,group.leaders) == extra_count, "Count excludes both leaders")
		var duplicate_ids = context.participants.duplicate()
		duplicate_ids.append_array(context.participants)
		check(CombatRules.extra_link_count(duplicate_ids,group.leaders) == extra_count, "Repeated link paths do not inflate count")
		game.combat_log.clear()
		await game._perform_pincer(group,context)
		for tier in range(3):
			var owned_count = mini(extra_count,2)
			var expected = (2 if extra_count > 0 else 1) if owned_count >= tier+1 else 0
			var actual = game.combat_log.filter(func(e): return e.kind == "skill" and e.skill == skills[tier].display_name).size()
			check(actual == expected, "Cumulative slots use only the owning Attacker side")
		check(not game.combat_log.any(func(e): return e.kind == "attack" and e.caster >= 2), "Additional links never perform basics, even with an in-range target")
		check(side.hp == 10000, "Remote basic range causes no splash damage")
	# A remote Holy unit must not perform its basic healing either.
	var remote = game.units[game._by_id(2)]
	remote.role = UnitDefinition.Role.HOLY
	remote.skills = []
	game.units[game._by_id(3)].hp = 1
	game.combat_log.clear()
	await game._perform_pincer({"leaders": [0,1], "victims": [100]}, game._chain_context([0,1],false))
	check(not game.combat_log.any(func(e): return e.kind == "basic_heal" and e.caster == 2), "Remote Holy does not use basic healing")
	# Unlocked None slots never fall back to a later slot.
	var empty: SkillDefinition = load("res://data/skills/none.tres")
	game.units = game.units.filter(func(u): return u.id in [0,1,2,100])
	game.units[0].skills = [empty,skills[1],skills[2]]
	game.combat_log.clear()
	await game._perform_pincer({"leaders": [0,1], "victims": [100]},game._chain_context([0,1],false))
	check(not game.combat_log.any(func(e): return e.kind == "skill"), "None in slot 1 does not unlock slots 2 or 3 early")
	game.queue_free()
	await process_frame
	await create_timer(0.25).timeout
	print("CUMULATIVE LINK SLOTS: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
