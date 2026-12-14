extends SceneTree
var failures := 0
func check(ok: bool,label: String):
	if not ok:
		failures += 1
		push_error(label)
func _initialize(): call_deferred("run")
func run():
	var settings = root.get_node("LanguageSettings")
	var original_language: String = settings.language
	var existed := FileAccess.file_exists(settings.SETTINGS_PATH)
	var original := FileAccess.get_file_as_bytes(settings.SETTINGS_PATH) if existed else PackedByteArray()
	settings.set_language("en",false)
	var game = load("res://scenes/battle/battle.tscn").instantiate()
	game.progression_enabled = false
	game.start_wave = 1
	game.advanced_ai_enabled = false
	root.add_child(game)
	await process_frame
	var menu = game.get_node("PauseMenu")
	game._show_unit_details(2)
	game.unit_details.select_skill(game.unit_catalog[2].link_skill_1)
	menu.open()
	var models = game.units.duplicate(true)
	var rng_before = game.rng.state
	var wave_before = game.wave
	var turn_before = game.turn
	var selector = menu.body.get_node("Tabs/Audio/Language")
	selector.item_selected.emit(1)
	await process_frame
	check(paused and settings.language == "ko","Language selector works while battle is paused")
	check(menu.body.get_node("Tabs").get_tab_title(0)=="옵션","Options tab is translated without renaming its node path")
	check(GameText.text(menu.body.get_node("Title").text)=="일시정지","Static scene labels translate live")
	check(not menu.body.has_node("Tabs/Battle Log"),"Player log remains removed in Korean")
	check(game.unit_details.content.get_node("Header/Identity/Name").text=="발터","Open inspection refreshes its name")
	check(game.unit_details.selected_skill==game.unit_catalog[2].link_skill_1,"Language refresh preserves selected skill")
	check(game.unit_details.content.get_node("SkillInfo/Margin/Text/Description").text.contains("회복"),"Holy skill explanation is translated")
	check(settings.set_language("invalid",false)==false and settings.language=="ko","Unknown locale cannot change current language")
	var config := ConfigFile.new()
	check(config.load(settings.SETTINGS_PATH)==OK and config.get_value("interface","language")=="ko","Choice persists independently of audio")
	settings.set_language("en",false)
	settings.load_preferences()
	check(settings.language=="ko","Reload restores the saved language")
	check(GameText.text("Custom authored name")=="Custom authored name","Missing entries fall back to authored English")
	var fallback: Font = load("res://assets/ui/themes/battle_theme.tres").default_font.fallbacks[0]
	var translation: Translation = load("res://assets/localization/ko.po")
	for key in translation.get_message_list():
		var value = translation.get_message(key)
		for letter in str(value):
			var code: int=letter.unicode_at(0)
			if code>=0xAC00 and code<=0xD7A3: check(fallback.has_char(code),"Bundled font covers Korean glyph")
	check(game.units==models and game.rng.state==rng_before and game.wave==wave_before and game.turn==turn_before,"Locale change preserves battle state and RNG")
	settings.set_language("en",false)
	await process_frame
	check(game.unit_details.content.get_node("Header/Identity/Name").text=="Walter","English can be restored without restart")
	check(not menu.body.has_node("Tabs/Battle Log"),"Player log remains removed in English")
	menu.close()
	game.unit_details.close()
	settings.set_language("ko",false)
	await process_frame
	check(game.hud.get_node("Layout/Header/Title").text=="이슬 맺힌 습지","Live HUD translates the current wave")
	game._show_unit_details(0)
	check(game.unit_details.content.get_node("SkillInfo/Margin/Text/Description").text.contains("협공"),"Pincer basic action description is translated")
	game.unit_details.close()
	game._restart(true)
	game._show_unit_details(100)
	check(game.unit_details.content.get_node("SkillInfo/Margin/Text/Description").text.contains("20%") and game.unit_details.content.get_node("SkillInfo/Margin/Text/Description").text.contains("돌진"),"Current boss descriptions translate numeric templates")
	game.unit_details.close()
	game.cutin.play_unit(game.unit_catalog[0],2,"Flash Slash")
	game.cutin.get_node("AnimationPlayer").pause()
	check(game.cutin.get_node("Panel/Skill").text=="섬광 베기","Cut-in skill names use the same translations")
	settings.set_language("en",false)
	check(game.cutin.get_node("Panel/Skill").text=="Flash Slash","Active cut-in language refresh does not restart animation")
	game.cutin.clear()
	game.queue_free()
	await process_frame
	await create_timer(0.25).timeout
	settings.set_language(original_language,false)
	if existed:
		var saved=FileAccess.open(settings.SETTINGS_PATH,FileAccess.WRITE)
		saved.store_buffer(original)
		saved.close()
	elif FileAccess.file_exists(settings.SETTINGS_PATH):
		DirAccess.remove_absolute(settings.SETTINGS_PATH)
	print("ENGLISH / KOREAN / LIVE REFRESH / PERSISTENCE: %d failures" % failures)
	quit(1 if failures else 0)
