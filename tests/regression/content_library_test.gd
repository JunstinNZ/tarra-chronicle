extends SceneTree

const Store = preload("res://addons/content_library/library_store.gd")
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
	create_timer(30.0).timeout.connect(func(): printerr("Content library test timed out"); quit(1))
	var source: GameContentCatalog = load("res://data/catalogs/game_content.tres")
	check(source.validation_errors().is_empty(), "The complete unit and skill library validates")
	check(source.units.size() >= 9 and source.link_skills.any(func(s): return s.skill_key == &"none"), "Library retains existing units and the managed empty-slot skill")
	var empty: SkillDefinition = source.link_skills.filter(func(s): return s.skill_key == &"none")[0]
	check(empty.effect == SkillDefinition.Effect.NONE and not CombatRules.can_activate(empty, true), "None has no effect and cannot activate")
	var no_op := empty.duplicate(false) as SkillDefinition
	no_op.activation_chance = 100
	var no_op_rng := RandomNumberGenerator.new()
	no_op_rng.seed = 7
	var before_roll := no_op_rng.state
	check(not CombatRules.roll(no_op, true, no_op_rng) and no_op_rng.state == before_roll, "None stays inactive even at 100 percent and consumes no random roll")
	var empty_catalog := GameContentCatalog.new()
	var empty_unit := source.units[0].duplicate(false) as UnitDefinition
	empty_unit.link_skill_1 = empty
	empty_unit.link_skill_2 = empty
	empty_unit.link_skill_3 = empty
	empty_catalog.units = [empty_unit]
	empty_catalog.link_skills = [empty]
	check(empty_catalog.validation_errors().is_empty(), "All three slots may use None without a duplicate error")
	check(Store.remove_skill(empty_catalog, empty) != "", "The reserved None entry cannot be unlisted")
	for unit in source.units:
		check(unit.is_boss or unit.skills.size() == 3, "Every non-boss has three occupied slots")
		if not unit.is_boss:
			check(unit.skills == [unit.link_skill_1, unit.link_skill_2, unit.link_skill_3], "Runtime skill list preserves slot order")
	var folder := "res://.godot/validation/library_%d" % int(Time.get_unix_time_from_system() * 1000000)
	DirAccess.make_dir_recursive_absolute(folder)
	var catalog := GameContentCatalog.new()
	var replacements := {}
	for original in source.link_skills:
		var skill := original.duplicate(false) as SkillDefinition
		check(ResourceSaver.save(skill, folder.path_join(str(skill.skill_key) + ".tres"), ResourceSaver.FLAG_CHANGE_PATH) == OK, "Fixture skill writes outside source assets")
		skill.take_over_path(folder.path_join(str(skill.skill_key) + ".tres"))
		catalog.link_skills.append(skill)
		replacements[original] = skill
	for original in source.units:
		var unit := original.duplicate(false) as UnitDefinition
		var skills: Array[SkillDefinition] = []
		for skill in original.skills: skills.append(replacements[skill])
		unit.skills = skills
		check(ResourceSaver.save(unit, folder.path_join(str(unit.unit_key) + ".tres"), ResourceSaver.FLAG_CHANGE_PATH) == OK, "Fixture unit writes outside source assets")
		unit.take_over_path(folder.path_join(str(unit.unit_key) + ".tres"))
		catalog.units.append(unit)
	ResourceSaver.save(catalog, folder.path_join("catalog.tres"), ResourceSaver.FLAG_CHANGE_PATH)
	catalog.take_over_path(folder.path_join("catalog.tres"))
	var unit := catalog.units[0]
	unit.link_skill_1 = catalog.link_skills.filter(func(s): return s.skill_key == &"sword")[0]
	var source_skill := unit.link_skill_1
	var created := Store.create_skill(catalog, "qa_private", "QA Private Skill", source_skill, folder)
	check(created.has("resource"), "Skill duplication creates a new persistent resource")
	var custom: SkillDefinition = created.resource
	check(custom != source_skill and custom.skill_key != source_skill.skill_key, "Duplicated skill has separate identity")
	custom.effect = SkillDefinition.Effect.PHYSICAL_DAMAGE
	custom.power = 1.7
	custom.minimum_participants = 3
	custom.minimum_caster_hp_percent = 20
	custom.maximum_caster_hp_percent = 80
	check(source_skill.power != custom.power, "Editing a private variant does not alter shared defaults")
	unit.attack = 73
	var previous := unit.link_skill_3
	unit.link_skill_3 = custom
	check(Store.remove_skill(catalog, custom) != "", "Assigned skills cannot be unlisted")
	check(Store.save_all(catalog).is_empty(), "Library save writes stat, slot and condition edits")
	var serialized := FileAccess.get_file_as_string(unit.resource_path)
	check(serialized.contains("attack = 73") and serialized.contains("link_skill_3"), "Unit stat and slot edits are serialized")
	var loaded := ResourceLoader.load(custom.resource_path, "", ResourceLoader.CACHE_MODE_IGNORE) as SkillDefinition
	check(loaded.minimum_participants == 3 and loaded.maximum_caster_hp_percent == 80, "Skill conditions survive resource loading")
	var rng := RandomNumberGenerator.new()
	var caster := {"hp": 50, "max_hp": 100}
	custom.activation_chance = 100
	check(not CombatRules.roll(custom, true, rng, caster, 2), "Insufficient link participants block activation")
	check(CombatRules.roll(custom, true, rng, caster, 3), "Eligible participants and HP allow activation")
	caster.hp = 10
	check(not CombatRules.roll(custom, true, rng, caster, 3), "HP below minimum blocks activation")
	caster.hp = 90
	check(not CombatRules.roll(custom, true, rng, caster, 3), "HP above maximum blocks activation")
	custom.minimum_caster_hp_percent = 90
	custom.maximum_caster_hp_percent = 20
	check(not catalog.validation_errors().is_empty(), "Inverted HP ranges are rejected")
	custom.minimum_caster_hp_percent = 20
	custom.maximum_caster_hp_percent = 80
	unit.link_skill_3 = unit.link_skill_1
	check(not catalog.validation_errors().is_empty(), "Duplicate skill slots are rejected")
	unit.link_skill_3 = custom
	check(catalog.validation_errors().is_empty(), "Restoring distinct slots clears the validation error")
	custom.trigger = SkillDefinition.Trigger.EQUIP
	check(catalog.validation_errors().has("Only Extend Chain currently supports Equip; damage/healing need Pincer or Chain."), "Unsupported conditional Equip damage is rejected")
	custom.trigger = SkillDefinition.Trigger.CHAIN
	unit.link_skill_3 = null
	check(not catalog.validation_errors().is_empty(), "Unfilled non-boss slots are rejected")
	unit.link_skill_3 = previous
	check(Store.remove_skill(catalog, custom).is_empty() and FileAccess.file_exists(custom.resource_path), "Unused skill can be unlisted without deleting its source")
	check(Store.create_skill(catalog, "../bad", "Bad", null, folder).has("error"), "Content keys cannot escape the resource folder")
	check(Store.create_skill(catalog, "sword", "Duplicate", null, folder).has("error"), "Duplicate permanent keys are rejected")
	var new_unit := Store.create_unit(catalog, "qa_enemy", "QA Enemy", true, unit, folder)
	check(new_unit.has("resource") and new_unit.resource.skills.size() == 3, "Enemy duplication preserves three slots")
	check(new_unit.resource.link_skill_1 == unit.link_skill_1, "Unit duplication keeps intentional shared skill references")
	check(new_unit.resource.allegiance == UnitDefinition.Allegiance.ENEMY, "Enemy category is editable independently of deployment")
	check(Store.save_all(catalog).is_empty(), "Library remains valid after creation and safe unlisting")
	var blank := Store.create_unit(catalog, "qa_blank", "QA Blank", false, null, folder)
	check(blank.has("resource") and blank.resource.skills.size() == 3 and blank.resource.skills.all(func(s): return s.effect == SkillDefinition.Effect.NONE), "New units start with three None slots and role-derived basics")
	await integration_checks(source)
	print("CONTENT LIBRARY / SLOTS / CONDITIONS: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)

func integration_checks(catalog: GameContentCatalog) -> void:
	var game = load("res://scenes/battle/battle.tscn").instantiate()
	game.progression_enabled = false
	game.advanced_ai_enabled = false
	root.add_child(game)
	game.cutins_enabled = false
	# The fixture requires an unobstructed straight link, independent of random terrain.
	var empty_terrain: Array[TerrainPlacement] = []
	game.board.apply_terrain(empty_terrain)
	check(game.unit_catalog == catalog.units, "Actual battle consumes the managed library")
	var skill := SkillDefinition.new()
	skill.skill_key = &"qa_conditional"
	skill.minimum_participants = 3
	skill.maximum_caster_hp_percent = 50
	skill.activation_chance = 100
	var first = game._unit(0, "Caster", Vector2i(1, 2), false, 100, 5, -1)
	first.hp = 40
	first.skills = [skill]
	var second = game._unit(1, "Leader", Vector2i(3, 2), false, 100, 5, -1)
	var victim = game._unit(100, "Target", Vector2i(2, 2), true, 1000, 0, -1)
	game.units = [first, second, victim]
	var group := {"leaders": [0, 1], "victims": [100]}
	await game._perform_pincer(group, game._chain_context(group.leaders, false))
	check(not game.combat_log.any(func(e): return e.kind == "skill"), "Actual pincer enforces the participant condition")
	game.units.append(game._unit(2, "Link", Vector2i(1, 6), false, 100, 5, -1))
	game.combat_log.clear()
	await game._perform_pincer(group, game._chain_context(group.leaders, false))
	check(game.combat_log.any(func(e): return e.kind == "skill"), "Actual linked pincer activates the configured skill")
	first.hp = 90
	game.combat_log.clear()
	await game._perform_pincer(group, game._chain_context(group.leaders, false))
	check(not game.combat_log.any(func(e): return e.kind == "skill"), "Actual linked pincer enforces the caster HP condition")
	var enemy = game._from_definition(100, catalog.units[6], Vector2i(2, 2), true)
	enemy.atk = 0
	enemy.action_in = 1
	game.units = [first, second, enemy]
	game.combat_log.clear()
	await game._enemy_turn()
	check(enemy.skills.size() == 3 and not game.combat_log.any(func(e): return e.kind == "skill"), "Enemy slots are stored without enabling enemy skill attacks")
	game._show_unit_details(100)
	game.unit_details.select_skill(enemy.skills[0])
	check(game.unit_details.content.get_node("SkillInfo/Margin/Text/Description").text.begins_with("Stored skill"), "Inspection clearly identifies deferred enemy activation")
	game.unit_details.select_skill(skill)
	var description = game.unit_details.content.get_node("SkillInfo/Margin/Text/Description")
	check(description.text.contains("at least 3") and description.text.contains("50%"), "Inspection includes configured participation and HP conditions")
	check(description is RichTextLabel and description.scroll_active, "Long editable skill descriptions remain scrollable")
	game.unit_details.close()
	var empty: SkillDefinition = catalog.link_skills.filter(func(s): return s.skill_key == &"none")[0]
	var leader_a = game._unit(0, "A", Vector2i(1, 2), false, 100, 24, -1)
	var leader_b = game._unit(1, "B", Vector2i(3, 2), false, 100, 24, -1)
	var enemy_target = game._unit(100, "Target", Vector2i(2, 2), true, 1000, 0, -1)
	leader_a.role = UnitDefinition.Role.AXE
	leader_b.role = UnitDefinition.Role.AXE
	game.units = [leader_a, leader_b, enemy_target]
	game.combat_log.clear()
	game.rng.seed = 42
	await game._perform_pincer(group, game._chain_context(group.leaders, false))
	var expected_hp = enemy_target.hp
	var expected_rng = game.rng.state
	enemy_target.hp = 1000
	leader_a.skills = [empty, empty, empty]
	leader_b.skills = [empty, empty, empty]
	game.combat_log.clear()
	game.rng.seed = 42
	game.cutins_enabled = true
	await game._perform_pincer(group, game._chain_context(group.leaders, false))
	check(enemy_target.hp == expected_hp and game.rng.state == expected_rng, "None slots preserve actual basic damage and random sequence")
	check(game.combat_log.size() == 2 and not game.cutin.playing, "None produces no skill hit, healing or cut-in")
	check(game.unit_details.describe_skill(empty).contains("Never activates"), "Inspection explains the empty-slot behavior")
	game.queue_free()
	await process_frame
