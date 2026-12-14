extends SceneTree
var failures := 0
func check(ok: bool, label: String):
	if not ok:
		failures+=1
		push_error(label)
func _initialize(): run.call_deferred()
func run():
	var language=root.get_node("LanguageSettings")
	var session=root.get_node("GameSession")
	var title=load("res://scenes/flow/title_screen.tscn").instantiate()
	root.add_child(title)
	await process_frame
	check(title.get_node("Background").texture.resource_path.ends_with("party_title_v3.png"),"Approved title illustration is assigned")
	for extent in [Vector2i(720,1280),Vector2i(720,1560),Vector2i(960,1280)]:
		root.size=extent
		for saved in [false,true]:
			if saved: CampaignEconomy.commit({"version":1,"economy_version":1,"gold":0,"unit_xp":{},"cleared":[],"skill_fragments":{}})
			elif FileAccess.file_exists(session.SAVE_PATH): DirAccess.remove_absolute(session.SAVE_PATH)
			for locale in ["en","ko","zh_TW","es","pt_BR"]:
				language.set_language(locale,false)
				title._refresh()
				for i in range(4): await process_frame
				var screen=Rect2(Vector2.ZERO,root.get_visible_rect().size)
				var visible: Array=[]
				for name in ["Continue","NewGame","Tutorial","Language","Quit"]:
					var button: Button=title.menu.get_node(name)
					if not button.visible: continue
					check(screen.encloses(button.get_global_rect()),"Full mobile button fits screen: "+name)
					check(button.size.y>=80,"Touch target remains large: "+name)
					check(button.get_theme_font("font").get_string_size(button.text,HORIZONTAL_ALIGNMENT_LEFT,-1,button.get_theme_font_size("font_size")).x<button.size.x-20,"Localized text fits: "+button.text)
					for other in visible: check(not button.get_global_rect().intersects(other.get_global_rect()),"Menu buttons do not overlap")
					visible.append(button)
	root.size=Vector2i(720,1280)
	language.set_language("ko",false)
	title._refresh()
	await create_timer(.8).timeout
	if "--capture" in OS.get_cmdline_user_args() and DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://docs/previews/title-party-ko.png")
	print("TITLE ART / MOBILE MENU / FIVE LOCALES: %d failures"%failures)
	quit(1 if failures else 0)
