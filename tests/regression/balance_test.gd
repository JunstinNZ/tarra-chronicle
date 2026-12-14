extends SceneTree

var failures := 0
var checks := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var attacker := {"atk": 100, "matk": 60}
	var target := {"def": 100, "mdef": 20}
	check(CombatRules.damage(attacker, target, 1, false, 1) == 50, "100 DEF halves raw physical damage")
	check(CombatRules.damage(attacker, target, 1, true, 1) == 50, "Magic uses MATK and MDEF")
	target.def = 0
	check(CombatRules.damage(attacker, target, 1, false, 1) == 100, "Zero defense preserves raw attack")
	target.def = 300
	check(CombatRules.damage(attacker, target, 2, false, 1) == 50, "Defense mitigation and skill power compose")
	attacker.atk = 0
	check(CombatRules.damage(attacker, target, 1, false, 1) == 0, "Zero attack deals no damage")
	var game = load("res://scenes/battle/battle.tscn").instantiate()
	game.progression_enabled = false
	game.advanced_ai_enabled = false
	root.add_child(game)
	game.cutins_enabled = false
	await process_frame
	var allies = game.units.filter(func(u): return not u.enemy)
	var campaign: CampaignDefinition = load("res://data/campaigns/main_campaign.tres")
	for wave in campaign.find_stage(1).waves:
		for definition in wave.enemies:
			var enemy = game._from_definition(100, definition, Vector2i(2, 2), true)
			enemy.max_hp += wave.bonus_hp
			enemy.weapon = SkillDefinition.Weapon.NONE
			enemy.element = SkillDefinition.Element.NONE
			if definition.footprint == 2:
				var pair_damage = CombatRules.damage(allies[0], enemy, 1, false, 1) + CombatRules.damage(allies[1], enemy, 1, false, 1)
				check(ceili(float(enemy.max_hp) / pair_damage) >= 12, "Boss has a larger health budget for multi-skill pincers")
				continue
			check(enemy.max_hp == (180 if str(definition.unit_key) in ["slime_green","slime_splitter"] else 160), "Blue/Green level-one durability follows the authored color hierarchy")
			for a in range(allies.size()):
				for b in range(a + 1, allies.size()):
					if BasicAttackRules.healing(allies[a]) or BasicAttackRules.healing(allies[b]): continue
					var low = CombatRules.damage(allies[a], enemy, 1, BasicAttackRules.magical(allies[a]), 0.9) + CombatRules.damage(allies[b], enemy, 1, BasicAttackRules.magical(allies[b]), 0.9)
					var mean = CombatRules.damage(allies[a], enemy, 1, BasicAttackRules.magical(allies[a]), 1) + CombatRules.damage(allies[b], enemy, 1, BasicAttackRules.magical(allies[b]), 1)
					var high = CombatRules.damage(allies[a], enemy, 1, BasicAttackRules.magical(allies[a]), 1.1) + CombatRules.damage(allies[b], enemy, 1, BasicAttackRules.magical(allies[b]), 1.1)
					check(ceili(float(enemy.max_hp) / mean) in [4,5], "Different role pairs need about four pincers; Green slimes may require five")
					check(high * 2 < enemy.max_hp and low * 6 >= enemy.max_hp, "Variance and stronger Green slimes allow up to six basic pincers, never two")
	var victim = game._from_definition(100,load("res://data/units/enemies/new_roster/slime_blue.tres"),Vector2i(2,2),true)
	victim.weapon = SkillDefinition.Weapon.NONE
	victim.element = SkillDefinition.Element.NONE
	var first = allies[0].duplicate(true)
	var second = allies[1].duplicate(true)
	first.p = Vector2i(2, 1)
	first.role = UnitDefinition.Role.SWORD
	second.p = Vector2i(2, 3)
	second.role = UnitDefinition.Role.SWORD
	second.weapon = SkillDefinition.Weapon.NONE
	victim.p = Vector2i(2, 2)
	first.skills = []
	second.skills = []
	game.units = [first, second, victim]
	game.rng.seed = 42
	var group := {"leaders": [first.id, second.id], "victims": [victim.id]}
	for attempt in range(4):
		await game._perform_pincer(group, game._chain_context(group.leaders, false))
		if attempt < 3:
			check(victim.hp > 0, "Actual reference pincer does not kill in one to three rounds")
	check(victim.hp <= 16, "Four actual reference pincers leave at most the low-roll HP margin")
	if victim.hp > 0:
		await game._perform_pincer(group, game._chain_context(group.leaders, false))
	check(victim.hp == 0, "Actual reference pincer kills within four to five rounds")
	var hit_count = game.combat_log.filter(func(e): return e.kind == "attack").size()
	check(hit_count >= 7 and hit_count <= 10, "Four to five pincers stop individual hits when the target dies")
	game.queue_free()
	await process_frame
	print("RATIO DAMAGE / STAGE ONE BALANCE: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
