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
	check(CombatRules.affinity({"weapon": null}, {"weapon": null}, false) == 1, "Partially reloaded weapon exports are safely neutral")
	check(CombatRules.affinity({"element": null}, {"element": null}, true) == 1, "Partially reloaded element exports are safely neutral")
	for magical in [false, true]:
		var cycle = [SkillDefinition.Element.LIGHTNING, SkillDefinition.Element.WATER, SkillDefinition.Element.FIRE] if magical else [SkillDefinition.Weapon.SWORD, SkillDefinition.Weapon.AXE, SkillDefinition.Weapon.BOW]
		for a in range(3):
			for b in range(3):
				var attacker := {"atk": 100, "matk": 100, "weapon": cycle[a], "element": cycle[a]}
				var victim := {"def": 100, "mdef": 100, "weapon": cycle[b], "element": cycle[b]}
				var expected = 1.0 if a == b else (1.5 if (a + 1) % 3 == b else 0.5)
				check(CombatRules.affinity(attacker, victim, magical) == expected, "Every cyclic matchup has the intended multiplier")
				check(CombatRules.damage(attacker, victim, 1, magical, 1) == roundi(50 * expected), "Affinity multiplies damage once in the correct channel")
	var attacker := {"atk": 100, "matk": 100, "weapon": SkillDefinition.Weapon.BOW, "element": SkillDefinition.Element.FIRE}
	var victim := {"def": 100, "mdef": 100, "weapon": SkillDefinition.Weapon.AXE, "element": SkillDefinition.Element.FIRE}
	var skill := SkillDefinition.new()
	skill.weapon = SkillDefinition.Weapon.SWORD
	check(CombatRules.damage(attacker, victim, 1, false, 1, skill) == 75, "Physical skill weapon overrides the caster weapon")
	skill.effect = SkillDefinition.Effect.MAGIC_DAMAGE
	skill.element = SkillDefinition.Element.WATER
	check(CombatRules.damage(attacker, victim, 1, true, 1, skill) == 75, "Spell element overrides caster element without stacking weapon affinity")
	for element in SkillDefinition.Element.values():
		attacker.element = element
		victim.element = SkillDefinition.Element.HOLY
		check(CombatRules.affinity(attacker, victim, true) == 1, "Holy defender is neutral")
		attacker.element = SkillDefinition.Element.HOLY
		victim.element = element
		check(CombatRules.affinity(attacker, victim, true) == 1, "Holy attacker is neutral")
	attacker.weapon = SkillDefinition.Weapon.NONE
	check(CombatRules.affinity(attacker, victim, false) == 1, "Unarmed physical basic hits remain neutral")
	skill.effect = SkillDefinition.Effect.HEAL
	skill.heal_multiplier = 2
	check(CombatRules.healing(attacker, skill, 1) == 200, "Healing is independent of all affinity relationships")
	var game = load("res://scenes/battle/battle.tscn").instantiate()
	game.progression_enabled = false
	game.advanced_ai_enabled = false
	root.add_child(game)
	game.cutins_enabled = false
	await process_frame
	check(game.units[0].weapon == SkillDefinition.Weapon.SWORD and game.units[1].weapon == SkillDefinition.Weapon.AXE, "Definition weapon metadata reaches live allies")
	check(game.units[3].element == SkillDefinition.Element.FIRE and game.units[5].element == SkillDefinition.Element.WATER, "Mage affinity is configured independently of role presentation")
	var first = game._unit(0, "Sword", Vector2i(1, 2), false, 100, 100, -1)
	var second = game._unit(1, "Support", Vector2i(3, 2), false, 100, 0, -1)
	var target = game._unit(100, "Axe", Vector2i(2, 2), true, 500, 0, -1)
	first.role = UnitDefinition.Role.SWORD
	first.p = Vector2i(2, 1)
	second.p = Vector2i(2, 3)
	first.weapon = SkillDefinition.Weapon.SWORD
	target.weapon = SkillDefinition.Weapon.AXE
	target.def = 100
	game.units = [first, second, target]
	game.rng.seed = 42
	var group := {"leaders": [0, 1], "victims": [100]}
	await game._perform_pincer(group, game._chain_context(group.leaders, false))
	var hit = game.combat_log.filter(func(e): return e.kind == "attack" and e.caster == 0)[0]
	check(hit.amount >= 68 and hit.amount <= 83 and target.hp == 500 - hit.amount, "Actual basic attack applies weapon advantage before HP loss")
	var source := SkillDefinition.new()
	source.effect = SkillDefinition.Effect.MAGIC_DAMAGE
	source.element = SkillDefinition.Element.WATER
	source.activation_chance = 100
	first.skills = [source]
	game.units.append(game._unit(2, "Link", Vector2i(2,0), false, 100, 0, -1))
	first.matk = 100
	target.element = SkillDefinition.Element.FIRE
	target.mdef = 100
	game.combat_log.clear()
	await game._perform_pincer(group, game._chain_context(group.leaders, false))
	var spell = game.combat_log.filter(func(e): return e.kind == "skill")[0]
	check(spell.amount >= 68 and spell.amount <= 83, "Actual spell applies its own elemental advantage")
	var ally = game._unit(0, "Bow", Vector2i(2, 2), false, 100, 0, -1)
	var enemy = game._unit(100, "Axe", Vector2i(1, 2), true, 100, 20, -1)
	ally.weapon = SkillDefinition.Weapon.BOW
	enemy.role = UnitDefinition.Role.AXE
	ally.def = 0
	enemy.weapon = SkillDefinition.Weapon.AXE
	game.units = [ally, enemy]
	await game._enemy_turn()
	check(ally.hp >= 67 and ally.hp <= 73, "Enemy ordinary attacks also apply weapon advantage")
	ally.hp = 100
	ally.p = Vector2i(2, 0)
	ally.element = SkillDefinition.Element.LIGHTNING
	var boss = game._from_definition(100, game.unit_catalog[8], Vector2i(2, 2), true)
	game.units = [ally, boss]
	game.turn = 1
	await game._enemy_turn()
	check(ally.hp == 58, "Boss fire pattern applies elemental advantage to lightning")
	var log_text := FileAccess.get_file_as_string(game.recorder.log_path)
	check(log_text.contains('"affinity":1.5'), "Battle records expose the applied multiplier")
	game.queue_free()
	await process_frame
	print("WEAPON / ELEMENT AFFINITY: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
