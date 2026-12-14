extends SceneTree
var failures := 0
func check(ok: bool,label: String):
	if not ok: failures += 1; push_error(label)
func _initialize(): call_deferred("run")
func run():
	var game = load("res://scenes/battle/battle.tscn").instantiate()
	game.progression_enabled = false
	game.advanced_ai_enabled = false
	root.add_child(game)
	game.cutins_enabled = false
	await process_frame
	var no_terrain: Array[TerrainPlacement] = []
	game.board.apply_terrain(no_terrain)
	game.board.blocked_cells.clear()
	check(UnitDefinition.Role.size() == 6 and UnitDefinition.Role.NONE == -1, "Five combat classes plus unclassed creatures are exposed")
	for definition in game.unit_catalog:
		check(definition.role in UnitDefinition.Role.values(), "All ally and enemy roles belong to the supported set")
	check(game.unit_catalog[7].role == UnitDefinition.Role.AXE and game.unit_catalog[7].weapon == SkillDefinition.Weapon.AXE, "Former spear enemy is an actual axe unit")
	check(game.unit_catalog[8].role == UnitDefinition.Role.NONE and game.unit_catalog[8].element == SkillDefinition.Element.FIRE, "Retained dragon is classless and keeps its fire affinity")
	var expected := [UnitDefinition.Role.SWORD,UnitDefinition.Role.AXE,UnitDefinition.Role.HOLY,UnitDefinition.Role.MAGE,UnitDefinition.Role.BOW,UnitDefinition.Role.MAGE]
	var icons := ["sword","axe","holy","mage","bow","mage"]
	check(game.units.filter(func(u): return not u.enemy).size() == 6,"Exactly six deployed allies")
	for i in range(6):
		var unit = game.units[game._by_id(i)]
		check(unit.definition.role == expected[i],"Requested party role "+str(i))
		check(game._views[i].get_node("Visuals/RoleBadge/Icon").texture.resource_path.ends_with(icons[i]+".svg"),"Matching role mark "+icons[i])
		check(unit.definition.full_body != null,"Role-correct portrait installed")
	for definition in game.unit_catalog:
		if not definition.is_boss:
			check(definition.skills.size() == 3 and (definition.skills.all(func(s): return s.effect == SkillDefinition.Effect.NONE) if definition.allegiance == UnitDefinition.Allegiance.ENEMY else definition.link_skill_1.allies_only and definition.link_skill_2.allies_only), "Ally role links assigned; enemy slots remain None")
	var legend: Control = game.get_node("PauseMenu/Overlay/Panel/Margin/Body/Tabs/Help/Content/AffinityLegend")
	check(not game.hud.has_node("Layout/AffinityLegend") and not game.hud.has_node("Layout/Header/Phase"), "Instructional HUD block is removed")
	check(legend.get_node("Weapons/Axe").texture != null and legend.get_node("Elements/Water").texture != null,"Both affinity diagram rows use icons")
	check(legend.get_node("Weapons/SwordReturnLabel").text == "Sword" and legend.get_node("Elements/LightningReturnLabel").text == "Lightning", "Both legend cycles explicitly repeat their starting type")
	check(legend.get_node("Key/Direction").text.contains("x1.5") and legend.get_node("Key/Direction").text.contains("x0.5"), "Legend explains arrow direction and both multipliers")
	check(legend.get_node("Key/HolyNeutral").text == "Holy: neutral", "Holy exclusion is visible without hovering")
	for id in [3,5]:
		var caster = game._from_definition(id,game.unit_catalog[id],Vector2i(1,2),false)
		var skill: SkillDefinition = load("res://data/skills/" + ("fire.tres" if id == 3 else "water.tres")).duplicate()
		skill.activation_chance = 100
		caster.skills = [skill]
		game.units = [caster,game._from_definition(0,game.unit_catalog[0],Vector2i(3,2),false),game._from_definition(100,game.unit_catalog[6],Vector2i(2,2),true)]
		if id == 3:
			game.units[1].p = Vector2i(1,4)
			game.units[2].p = Vector2i(1,3)
		game.units.append(game._from_definition(1,game.unit_catalog[1],Vector2i(1,0) if id == 3 else Vector2i(1,6),false))
		game.units[1].skills = []
		game.units[2].hp = 5000; game.units[2].max_hp = 5000
		game.combat_log.clear()
		var group = PincerRules.build(game.units,false,game.board.columns,game.board.rows,[])[0]
		await game._perform_pincer(group,game._chain_context(group.leaders,false))
		check(game.combat_log.any(func(entry): return entry.kind == "skill" and entry.skill == skill.display_name and entry.amount > 0),"Real spell resolution: "+skill.display_name)
		game._show_unit_details(id)
		check(game.unit_details.content.get_node("Header/Identity/Type").text.contains("Mage"),"Inspection shows the unified Mage role")
		check(game.unit_details.describe_skill(skill).contains("Element:"),"Skill inspection shows element")
		game.unit_details.close()
	game.queue_free()
	await process_frame
	print("PARTY ROLES / SPELLS / AFFINITY LEGEND: %d failures" % failures)
	quit(1 if failures else 0)
