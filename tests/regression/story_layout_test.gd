extends SceneTree
var failures := 0
func check(ok: bool,label: String):
	if not ok:
		failures+=1
		push_error(label)
func _initialize(): run.call_deferred()
func run():
	var session=root.get_node("GameSession")
	var language=root.get_node("LanguageSettings")
	var campaign: CampaignDefinition=load("res://data/campaigns/main_campaign.tres")
	for extent in [Vector2i(720,1280),Vector2i(720,1560),Vector2i(960,1280)]:
		root.size=extent
		for locale in ["en","ko"]:
			language.set_language(locale,false)
			var title=load("res://scenes/flow/title_screen.tscn").instantiate()
			root.add_child(title)
			await process_frame
			await process_frame
			for name in ["Continue","NewGame","Tutorial","Language","Quit"]:
				var button: Button=title.get_node("Margin/Center/Menu/"+name)
				if not button.visible: continue
				check(Rect2(Vector2.ZERO,Vector2(extent)).encloses(button.get_global_rect()),"Title button fits portrait extent")
				check(button.get_theme_font("font").get_string_size(button.text,HORIZONTAL_ALIGNMENT_LEFT,-1,button.get_theme_font_size("font_size")).x<button.size.x-16,"Title button label fits")
			title.get_node("Confirm").show()
			await process_frame
			await process_frame
			var modal: Control=title.get_node("Confirm/Center/Panel")
			check(Rect2(Vector2.ZERO,Vector2(extent)).encloses(modal.get_global_rect()),"Confirmation fits screen")
			for name in ["Start","Cancel"]:
				var button: Button=modal.get_node("Body/"+name)
				check(button.size.y>=88 and button.size.x>=500,"Confirmation has large full-width touch targets")
				check(modal.get_global_rect().encloses(button.get_global_rect()),"Confirmation button fits panel")
			var message: Label=modal.get_node("Body/Message")
			check(message.get_line_count()>1,"Confirmation message wraps")
			title.queue_free()
			await process_frame
			var authored: Array[StageDefinition]=campaign.stages.duplicate()
			authored.append(campaign.tutorial_stage)
			for stage in authored:
				session.story_stage=stage
				var story=load("res://scenes/flow/story_screen.tscn").instantiate()
				root.add_child(story)
				for page in range(stage.story_pages.size()):
					story.page=page
					story._refresh()
					await process_frame
					await process_frame
					var text: Label=story.get_node("Margin/Body/Text")
					var button: Button=story.get_node("Margin/Body/Next")
					check(text.text==TranslationServer.translate(stage.story_pages[page]),"Story uses active language")
					check(text.get_global_rect().end.y<button.get_global_rect().position.y,"Story text does not overlap Next")
					check(button.get_global_rect().end.y<=extent.y,"Every story page fits portrait extent")
				story.queue_free()
				await process_frame
	var b=load("res://scenes/battle/battle.tscn").instantiate()
	b.stage_number=0
	b.resume_campaign=false
	b.progression_enabled=false
	root.add_child(b)
	await process_frame
	for wave in range(1,4):
		b.wave=wave
		b._spawn_wave()
		for locale in ["en","ko"]:
			language.set_language(locale,false)
			await process_frame
			await process_frame
			var panel: Control=b.get_node("TutorialOverlay/Panel")
			check(panel.get_global_rect().end.y<b.battlefield.position.y-44,"Tutorial guide clears timer and board")
	var menu=b.get_node("PauseMenu")
	menu.open()
	await process_frame
	var title_button: Button=menu.body.get_node("TitleScreen")
	var panel: Control=menu.get_node("Overlay/Panel")
	check(panel.get_global_rect().encloses(title_button.get_global_rect()),"Pause title button fits panel")
	menu.close()
	b.queue_free()
	await process_frame
	print("TITLE / ALL STORY PAGES / TUTORIAL / EN-KO PORTRAIT LAYOUT: %d failures" % failures)
	quit(1 if failures else 0)
