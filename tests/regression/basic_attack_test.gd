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
	var caster = game._unit(0, "Caster", Vector2i(2, 3), false, 100, 100, -1)
	caster.matk = 90
	var models: Array = [caster]
	for y in range(8):
		for x in range(6):
			if Vector2i(x,y) == caster.p: continue
			var target = game._unit(100 + y*6+x, "Target", Vector2i(x,y), true, 1000, 0, -1)
			target.def = 100
			target.mdef = 20
			models.append(target)
	var cross := [Vector2i.UP,Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT]
	var patterns := {}
	for job in UnitDefinition.Role.values(): patterns[job] = cross.duplicate()
	var enemy_patterns := patterns.duplicate()
	for job in patterns:
		caster.role = job
		for target in models:
			if target.id == caster.id: continue
			target.enemy = not BasicAttackRules.healing(caster)
			target.hp = 500
		var targets = BasicAttackRules.targets(models, caster, 6, 8)
		for target in models:
			check((target.id in targets) == (target.id != caster.id and target.p-caster.p in patterns[job]), "Exact role pattern includes/excludes cell")
		game.units = models
		game.combat_log.clear()
		await game._perform_basic(caster)
		check(game.combat_log.size() == patterns[job].size(), "Each in-range target affected once")
		for hit in game.combat_log:
			var mean = 90 if BasicAttackRules.healing(caster) else (75 if BasicAttackRules.magical(caster) else 50)
			check(hit.amount >= roundi(mean * 0.9) and hit.amount <= roundi(mean * 1.1), "Role uses physical/magic defense or MATK healing channel")
		check(not game.cutin.playing and caster.skills.is_empty(), "Basic action consumes no slot or cut-in")
	# Element belongs to the unit, not to separate Mage classes.
	caster.role = UnitDefinition.Role.MAGE
	for element in [SkillDefinition.Element.FIRE,SkillDefinition.Element.WATER,SkillDefinition.Element.LIGHTNING]:
		caster.element = element
		check(BasicAttackRules.profile(caster).element == element, "Unified Mage preserves the unit basic affinity")
		check(BasicAttackRules.offsets(caster) == cross, "All Mage affinities use the same adjacent cross")
	# A one-tile allied sword pincer must not splash two tiles away.
	caster.role = UnitDefinition.Role.SWORD
	var other = game._unit(1, "Leader", Vector2i(4,3), false, 100, 0, -1)
	var victim = game._unit(100, "Pincered", Vector2i(3,3), true, 1000, 0, -1)
	var splash = game._unit(101, "In range", Vector2i(2,1), true, 1000, 0, -1)
	game.units = [caster, other, victim, splash]
	await game._perform_pincer({"leaders": [0,1], "victims": [100]}, {"participants": [0,1], "edges": []})
	check(victim.hp < 1000 and splash.hp == 1000, "One-tile sword hits adjacent victim but excludes two-tile splash")
	var boss = game._from_definition(102, game.unit_catalog[8], Vector2i(2,2), true)
	game.units = [caster,boss]
	check(BasicAttackRules.targets(game.units,caster,6,8) == [102], "2x2 footprint is hit once even across two cells")
	caster.p = Vector2i.ZERO
	check(BasicAttackRules.targets(game.units,caster,6,8).is_empty(), "Board edges do not wrap")
	for definition in game.unit_catalog:
		if not definition.is_boss: check(definition.skills.size() == 3 and (definition.skills.all(func(s): return s.effect == SkillDefinition.Effect.NONE) if definition.allegiance == UnitDefinition.Allegiance.ENEMY else definition.link_skill_1.allies_only and definition.link_skill_2.allies_only), "Ally role links assigned; enemy slots remain None")
	check(load("res://data/units/enemies/ruins_archer.tres").skills.all(func(s): return s.effect == SkillDefinition.Effect.NONE), "User-created enemy slots are None too")
	# Freeze pathfinding so each ordinary enemy's real phase tests its role action.
	for y in range(8):
		for x in range(6): game.board.blocked_cells.append(Vector2i(x,y))
	for job in patterns:
		var enemy = game._unit(100, "Enemy caster", Vector2i(2,3), true, 100, 100, -1)
		enemy.role = job
		enemy.matk = 90
		enemy.action_in = 1
		enemy.action_interval = 3
		check(BasicAttackRules.offsets(enemy) == enemy_patterns[job], "Enemy roles share adjacent cross")
		var cell: Vector2i = enemy.p + enemy_patterns[job][0]
		var target = game._unit(0, "Recipient", cell, false, 1000, 0, -1)
		target.hp = 500
		target.action_in = 99
		game.units = [enemy,target]
		await game._enemy_turn()
		check(target.hp < 500, "Real enemy phase executes the role's damage or healing")
		check(enemy.action_in == 3, "Role action resets its countdown")
	game.board.blocked_cells.clear()
	game.queue_free()
	await process_frame
	await create_timer(0.25).timeout
	print("ROLE BASIC ACTIONS: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
