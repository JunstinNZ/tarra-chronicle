extends SceneTree

var failures = 0
var checks = 0

func check(condition: bool, label: String):
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL: " + label)
	else:
		print("PASS: " + label)

func unit(id: int, p: Vector2i, enemy: bool = false, size: int = 1) -> Dictionary:
	return {"id": id, "p": p, "enemy": enemy, "size": size, "hp": 1000, "max_hp": 1000, "atk": 24, "def": 24, "matk": 24, "mdef": 24, "skills": []}

func skill(effect: int, trigger: int = SkillDefinition.Trigger.CHAIN, target: int = SkillDefinition.Target.PINCER, chance: float = 100.0) -> SkillDefinition:
	var value = SkillDefinition.new()
	value.effect = effect
	value.trigger = trigger
	value.target = target
	value.activation_chance = chance
	return value

func context(models: Array, seeds: Array = [0, 1], blocked: Array = []) -> Dictionary:
	return LinkRules.build(models, seeds, false, 6, 8, blocked)

func _initialize():
	call_deferred("run")

func run():
	var models = [unit(0, Vector2i(1, 2)), unit(1, Vector2i(3, 2)), unit(2, Vector2i(1, 7)), unit(3, Vector2i(5, 7)), unit(100, Vector2i(2, 2), true)]
	var result = context(models)
	check(result.participants == [0, 1, 2], "Base link includes distant ally but excludes bent relay")
	check(result.edges == [{"from": 0, "to": 2}], "Base link visual connects leader to remote ally")
	check(context(models, [0, 1], [Vector2i(1, 4)]).participants == [0, 1], "Obstacle cuts straight link")
	models.append(unit(101, Vector2i(1, 4), true, 2))
	check(context(models).participants == [0, 1], "Boss footprint cuts straight link")
	models.pop_back()
	var extension = load("res://data/skills/extend_chain.tres")
	models[2].skills = [extension]
	result = context(models)
	check(result.participants == [0, 1, 2, 3], "Extend Chain enables bent relay after its holder joins")
	check(result.owners[3] == 0, "Expanded link retains original leader ownership")
	models[2].skills = []
	models[1].skills = [extension]
	check(context(models).participants == [0, 1, 2], "Extension on opposite leader does not affect this chain side")
	models[1].skills = []
	models[0].skills = [extension]
	check(context(models).participants == [0, 1, 2, 3], "Extender can be the pincer leader")
	models.append(unit(4, Vector2i(3, 7)))
	result = context(models)
	check(result.participants.size() == 5 and result.participants.count(4) == 1, "Intersecting expanded paths count each ally once")
	models = [unit(0, Vector2i(0, 0)), unit(1, Vector2i(2, 0)), unit(2, Vector2i(0, 2)), unit(3, Vector2i(0, 4)), unit(4, Vector2i(4, 4)), unit(5, Vector2i(2, 6))]
	models[2].skills = [extension]
	result = context(models, [0])
	check(4 in result.participants, "Allies reached after extension continue propagating")
	check(not 5 in result.participants, "Earlier processed ally is not retroactively extended")
	models = [unit(0, Vector2i(1, 2)), unit(1, Vector2i(3, 2)), unit(2, Vector2i(1, 6)), unit(3, Vector2i(5, 6)), unit(100, Vector2i(2, 2), true)]
	var heal = skill(SkillDefinition.Effect.HEAL, SkillDefinition.Trigger.CHAIN, SkillDefinition.Target.CHAIN)
	var group_ids = context(models).participants
	check(CombatRules.targets(models, models[2], heal, group_ids, [100]) == [0, 1, 2], "Chain heal affects participants only")
	heal.target = SkillDefinition.Target.ALL
	check(CombatRules.targets(models, models[2], heal, group_ids, [100]) == [0, 1, 2, 3], "All heal includes disconnected allies but no enemies")
	heal.target = SkillDefinition.Target.SELF
	check(CombatRules.targets(models, models[2], heal, group_ids, [100]) == [2], "Self heal affects caster only")
	var weapon = skill(SkillDefinition.Effect.PHYSICAL_DAMAGE, SkillDefinition.Trigger.PINCER)
	check(CombatRules.can_activate(weapon, true) and not CombatRules.can_activate(weapon, false), "Pincer-only weapon skill does not activate from chain")
	var magic = skill(SkillDefinition.Effect.MAGIC_DAMAGE)
	check(CombatRules.can_activate(magic, true) and CombatRules.can_activate(magic, false), "Chain spell works for both leaders and linked allies")
	check(not CombatRules.can_activate(extension, true), "Equip extension is not rolled as an attack skill")
	var rng = RandomNumberGenerator.new()
	rng.seed = 42
	magic.activation_chance = 0
	check(not CombatRules.roll(magic, true, rng), "Zero-percent skill never activates")
	magic.activation_chance = 100
	check(CombatRules.roll(magic, false, rng), "Hundred-percent chain skill always activates")
	magic.activation_chance = 30
	var activated = 0
	for i in range(1000):
		if CombatRules.roll(magic, false, rng):
			activated += 1
	check(activated > 230 and activated < 370, "Seeded probability roll follows configured chance")
	var weak = models[4].duplicate(true)
	weak.def = 12
	check(CombatRules.damage(models[0], weak, 1, false, 1) > CombatRules.damage(models[0], models[4], 1, false, 1), "Physical damage respects target defense")
	weak.mdef = 12
	check(CombatRules.damage(models[0], weak, 1, true, 1) > CombatRules.damage(models[0], models[4], 1, true, 1), "Magic damage respects target magic defense")
	heal.heal_multiplier = 8
	heal.heal_cap = 700
	check(CombatRules.healing(models[2], heal, 1) == 192, "Mega heal uses magic attack and coefficient")
	heal.heal_cap = 100
	check(CombatRules.healing(models[2], heal, 1) == 100, "Healing respects skill-specific cap")
	models = [unit(0, Vector2i(0, 3)), unit(1, Vector2i(4, 3)), unit(100, Vector2i(1, 3), true), unit(101, Vector2i(2, 3), true), unit(102, Vector2i(3, 3), true)]
	var groups = PincerRules.build(models, false, 6, 8, [])
	check(groups.size() == 1 and groups[0].victims == [100, 101, 102], "Consecutive enemy line is one pincer with three targets")
	models[3].p = Vector2i(2, 2)
	check(PincerRules.build(models, false, 6, 8, []).is_empty(), "Gap breaks a consecutive enemy pincer")
	models = [unit(0, Vector2i(1, 2)), unit(1, Vector2i(4, 2)), unit(2, Vector2i(1, 3)), unit(3, Vector2i(4, 3)), unit(100, Vector2i(2, 2), true, 2)]
	groups = PincerRules.build(models, false, 6, 8, [])
	check(groups.size() == 2, "2x2 boss supports independent double pincers")
	check(context(models, groups[0].leaders).participants.size() == 4 and context(models, groups[1].leaders).participants.size() == 4, "All four units join each double-pincer chain")
	models = [unit(0, Vector2i(0, 1)), unit(1, Vector2i(1, 0)), unit(100, Vector2i(0, 0), true)]
	check(PincerRules.build(models, false, 6, 8, []).size() == 1, "Corner enemy can be pincered on accessible sides")
	await integration_checks()
	print("RESULT: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)

func integration_checks():
	var game = load("res://scenes/battle/battle.tscn").instantiate()
	game.progression_enabled = false
	game.advanced_ai_enabled = false
	root.add_child(game)
	game.cutins_enabled = false
	game.rng.seed = 19
	game.units = [game._unit(0, "A", Vector2i(1, 2), false, 500, 5, 0), game._unit(1, "B", Vector2i(3, 2), false, 500, 5, 1), game._unit(2, "Healer", Vector2i(1, 7), false, 500, 5, 2), game._unit(3, "Outsider", Vector2i(5, 7), false, 500, 5, 3), game._unit(100, "Enemy", Vector2i(2, 2), true, 1000, 0, 6)]
	for u in game.units:
		u.skills = []
		if not u.enemy:
			u.hp = 100
	var heal = skill(SkillDefinition.Effect.HEAL, SkillDefinition.Trigger.CHAIN, SkillDefinition.Target.CHAIN)
	var forbidden = skill(SkillDefinition.Effect.PHYSICAL_DAMAGE, SkillDefinition.Trigger.PINCER)
	forbidden.display_name = "Pincer Only"
	game.units[2].skills = [heal, forbidden]
	game.units[2].matk = 5
	game._begin(Vector2i(1, 2))
	game.dragging = false
	await game._resolve_turn()
	check(game.units[game._by_id(3)].hp == 100, "Disconnected ally is not healed during real turn resolution")
	check(game.combat_log.filter(func(e): return e.kind == "heal").size() == 3, "Real turn heals each chain participant once")
	check(game.combat_log.filter(func(e): return e.get("skill", "") == "Pincer Only").is_empty(), "Linked unit cannot cast pincer-only skill in real turn")
	var previous_damage = game.units[game._by_id(100)].hp
	var first_log = game.combat_log.duplicate(true)
	game._undo()
	await game._resolve_turn()
	check(game.units[game._by_id(100)].hp == previous_damage and game.combat_log == first_log, "Undo restores RNG for reproducible skills and damage")
	game.units = [game._unit(0, "A", Vector2i(0, 3), false, 500, 5, 0), game._unit(1, "B", Vector2i(4, 3), false, 500, 5, 1), game._unit(2, "Healer", Vector2i(0, 7), false, 500, 5, 2), game._unit(100, "E1", Vector2i(1, 3), true, 1000, 0, 6), game._unit(101, "E2", Vector2i(2, 3), true, 1000, 0, 6), game._unit(102, "E3", Vector2i(3, 3), true, 1000, 0, 6)]
	for u in game.units:
		u.skills = []
	game.units[2].skills = [heal]
	await game._resolve_turn()
	check(game.combo == 1, "Multi-enemy line is resolved as one pincer")
	check(game.combat_log.filter(func(e): return e.kind == "heal").size() == 3, "Multi-target pincer does not multiply healing casts")
	check(game.combat_log.filter(func(e): return e.kind == "attack" and e.caster < 100).size() == 2, "Only enemies within each participant role pattern are hit")
	game.queue_free()
	await process_frame
	await create_timer(0.25).timeout
