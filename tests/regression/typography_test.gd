extends SceneTree
var failures: int = 0
func check(ok: bool, label: String):
	if not ok: failures+=1; push_error(label)
func _initialize(): run.call_deferred()
func run():
	var body: FontVariation = load("res://assets/ui/themes/body_font.tres")
	var heading: FontVariation = load("res://assets/ui/themes/heading_font.tres")
	check(body.base_font.resource_path.ends_with("Pretendard-Regular.otf"),"body uses bundled Pretendard")
	check(heading.base_font.resource_path.ends_with("Cinzel.ttf"),"Latin headings use Cinzel")
	check(heading.fallbacks[0].base_font.resource_path.ends_with("NotoSerifKR.ttf"),"Korean headings use Noto Serif KR")
	for c in "잿빛유적공격력방어협공의축복0123456789":
		check(body.has_char(c.unicode_at(0)) and heading.has_char(c.unicode_at(0)),"Korean and numeric coverage")
	check(load("res://assets/ui/themes/battle_theme.tres").default_font==body,"global battle body")
	check(load("res://assets/ui/themes/details_theme.tres").default_font==body,"details body")
	var b = load("res://scenes/battle/battle.tscn").instantiate()
	b.progression_enabled = false
	root.add_child(b)
	await process_frame
	for language in ["ko","en"]:
		root.get_node("LanguageSettings").set_language(language,false)
		await process_frame
		check(b.hud.get_node("Layout/Header/Title").get_theme_font("font")==heading,"stage title heading font")
		check(b.hud.get_node("Layout/TimerText").get_theme_font("font")==body,"timer uses readable body")
		check(b._views[0].get_node("Visuals/HealthValue").get_theme_font("font")==body,"unit HP uses body")
		b._show_unit_details(0)
		check(b.unit_details.content.get_node("Header/Identity/Name").get_theme_font("font")==heading,"unit name heading")
		b.unit_details.close()
	check(b.cutin.get_node("Panel/Skill").get_theme_font("font")==heading,"cutin heading")
	for name in ["Pretendard","NotoSerifKR","Cinzel"]:check(FileAccess.file_exists("res://assets/fonts/licenses/%s-OFL.txt" % name),"license file included")
	b.queue_free()
	await process_frame
	print("TYPOGRAPHY: %d failures" % failures)
	quit(1 if failures else 0)
