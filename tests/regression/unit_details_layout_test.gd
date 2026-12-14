extends SceneTree

var failures := 0

func check(ok: bool, label: String):
	if not ok:
		failures += 1
		push_error(label)

func _initialize(): call_deferred("run")

func run():
	var settings := root.get_node("LanguageSettings")
	var previous_language: String = settings.language
	settings.set_language("en", false)
	var scene: PackedScene = load("res://scenes/battle/battle.tscn")
	for extent in [Vector2i(720,1080),Vector2i(720,1560),Vector2i(900,1280),Vector2i(480,800)]:
		var viewport := SubViewport.new()
		viewport.size = extent
		root.add_child(viewport)
		var game = scene.instantiate()
		game.progression_enabled = false
		game.resume_campaign = false
		game.stage_number = 1
		game.start_wave = 1
		game.test_party_level = 2
		viewport.add_child(game)
		await process_frame
		var locked_skill: SkillDefinition = game.unit_catalog[2].link_skill_2.duplicate()
		locked_skill.minimum_level = 4
		game.units[game._by_id(2)].skills[1] = locked_skill
		game._show_unit_details(2)
		for frame in range(3): await process_frame
		var details = game.unit_details
		var content: Control = details.content
		var sheet: Control = details.get_node("Screen/Sheet")
		check(Rect2(Vector2.ZERO,Vector2(extent)).encloses(sheet.get_global_rect()),"Sheet fits the portrait viewport")
		check(content.get_node("Header/Portrait").texture == game.unit_catalog[2].full_body,"Inspection uses the full-body illustration")
		check(content.get_node("Header").get_global_rect().end.y <= content.get_node("Stats").get_global_rect().position.y + 0.5,"Large artwork sits above the stat tiles")
		check(content.get_node("Header/Portrait").size.y >= 600,"Mobile sheet shows the full-body art at a large size")
		check(content.get_node("Toolbar/Close").size.x >= 64 and content.get_node("Footer/Close").size.y >= 48,"Close buttons are finger-sized")
		check(content.get_node("SkillsScroll").get_rect().end.y < content.get_node("SkillInfo").position.y,"Skill list cannot cover the fixed explanation panel")
		check(details.layer > game.get_node("PauseMenu").layer,"Modal covers battle pause/speed buttons")
		check(content.get_node("Header/Identity/ExperienceBar").max_value == 100,"EXP gauge uses the actual next-level threshold")
		content.get_node("Stats/MATKButton").pressed.emit()
		check(details.selected_stat == "MATK" and details.selected_skill == null,"Stat rows are interactive")
		check(content.get_node("SkillInfo/Margin/Text/Description").text.contains("healing"),"Stat selection explains the chosen runtime attribute")
		settings.set_language("ko", false)
		check(details.selected_stat == "MATK" and content.get_node("SkillInfo/Margin/Text/Description").text.contains("회복"),"Language changes retain the selected stat and translate its explanation")
		var rows = content.get_node("SkillsScroll/Skills")
		check(rows.get_child_count()==3 and rows.get_children().all(func(row):return row.get_meta("slot",0)!=2),"Unlearned slot is omitted while authored slot numbers remain intact")
		rows.get_child(2).pressed.emit()
		check(details.selected_slot == 3 and details.selected_skill==game.unit_catalog[2].link_skill_3,"Visible later skill retains slot three")
		details.select_skill(locked_skill,2)
		check(details.selected_slot==3,"Direct selection cannot expose an unlearned description")
		check(content.get_node("SkillInfo/Margin/Text/Description").get_v_scroll_bar().value == 0,"New selection resets the description scroll")
		check(content.get_node("SkillInfo/Margin/Text/Summary").get_child_count() > 0 and not content.get_node("SkillInfo/Margin/Text/Description").visible,"Collapsed info shows compact chips instead of the long description")
		details.toggle_details()
		check(content.get_node("SkillInfo/Margin/Text/Description").visible and not content.get_node("SkillsScroll").visible,"Details reveals the full description")
		details.toggle_details()
		check(content.get_node("SkillsScroll").visible and content.get_node("SkillsScroll").get_rect().end.y < content.get_node("SkillInfo").position.y,"Hiding details restores the skill cards")
		settings.set_language("en", false)
		check(details.selected_slot == 3 and rows.get_child(2).button_pressed,"Language refresh preserves the exact selected slot")
		content.get_node("Toolbar/Close").pressed.emit()
		check(not details.is_open() and not game.hud.inspection_open,"Top close returns to battle")
		game._restart(true)
		game._show_unit_details(100)
		await process_frame
		check(not content.get_node("Header/Identity/Experience").visible and not content.get_node("Header/Identity/ExperienceBar").visible,"Enemy sheet does not imply saved player EXP")
		check(details.current_model.enemy and content.get_node("Header/Portrait").texture == details.current_model.definition.full_body,"Boss uses its own full-body art and real actions")
		content.get_node("Footer/Close").pressed.emit()
		check(not details.is_open(),"Footer close returns to battle")
		game.queue_free()
		await process_frame
		viewport.queue_free()
		await process_frame
	settings.set_language(previous_language, false)
	await create_timer(0.25).timeout
	print("DETAILS LAYOUT / FULL BODY / STATS / LOCALE / SKILLS / BOSS: %d failures" % failures)
	quit(1 if failures else 0)
