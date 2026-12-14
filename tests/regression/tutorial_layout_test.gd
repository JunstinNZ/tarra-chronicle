extends SceneTree
var failures := 0
func check(ok: bool, message: String):
	if not ok:
		failures += 1
		push_error(message)
func _initialize(): run.call_deferred()
func run():
	var b = load("res://scenes/battle/battle.tscn").instantiate()
	b.stage_number = 0
	b.resume_campaign = false
	b.progression_enabled = false
	root.add_child(b)
	for extent in [Vector2i(720,1280),Vector2i(720,1560),Vector2i(960,1280)]:
		root.size = extent
		for locale in ["en","ko","zh_TW","es","pt_BR"]:
			root.get_node("LanguageSettings").set_language(locale,false)
			for lesson in [1,3]:
				b.wave = lesson
				for finished in [false,true]:
					b.tutorial.complete = finished
					b.tutorial.refresh()
					for frame in range(6): await process_frame
					var panel: Control = b.get_node("TutorialOverlay/Panel")
					for key in ["Retry","Next"]:
						var button: Button = panel.get_node("Body/Buttons/"+key)
						check(button.size.y>=72,"Tutorial buttons retain mobile touch height")
						check(panel.get_global_rect().grow(-10).encloses(button.get_global_rect()),"Tutorial button fits panel padding")
						var style := button.get_theme_stylebox("disabled" if button.disabled else "normal") as StyleBoxTexture
						check(style!=null and style.texture!=null,"Both tutorial button states keep their framed plaque")
						check(button.get_theme_font("font").get_string_size(button.text,HORIZONTAL_ALIGNMENT_LEFT,-1,button.get_theme_font_size("font_size")).x<button.size.x-24,"Tutorial label fits its button")
					check(panel.get_global_rect().end.y<b.get_node("Battlefield").position.y-54,"Tutorial panel stays above board counters")
					if "--capture" in OS.get_cmdline_user_args() and locale=="ko" and extent==Vector2i(720,1280) and lesson==1 and not finished:
						await RenderingServer.frame_post_draw
						root.get_texture().get_image().save_png("res://docs/previews/tutorial-buttons-ko.png")
	b.queue_free()
	await process_frame
	print("TUTORIAL MOBILE LAYOUT: %d failures" % failures)
	quit(1 if failures else 0)
