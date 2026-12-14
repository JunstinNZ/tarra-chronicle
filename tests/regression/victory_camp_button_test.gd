extends SceneTree
var failures := 0
func check(ok: bool, label: String):
	if not ok:
		failures += 1
		push_error(label)
func _initialize(): run.call_deferred()
func run():
	var b = load("res://scenes/battle/battle.tscn").instantiate()
	b.progression_enabled = false
	b.resume_campaign = false
	root.add_child(b)
	await process_frame
	b.units = b.units.filter(func(u): return not u.enemy)
	b.ended = true
	b.busy = false
	b.story_flow_enabled = true
	for stage_number in [1,5]:
		b.stage_number = stage_number
		b.active_stage = b.campaign.find_stage(stage_number)
		for locale in ["en","ko","zh_TW","es","pt_BR"]:
			root.get_node("LanguageSettings").set_language(locale,false)
			b._sync_views()
			for frame in range(4): await process_frame
			var button: Button = b.hud.get_node("Layout/NextStage")
			check(button.visible and button.text==GameText.text("Go to Camp"),"Campaign victories advertise camp for first and final stage")
			check(locale=="en" or button.text!="Go to Camp","Camp victory action is translated")
			if "--capture" in OS.get_cmdline_user_args() and locale=="ko" and stage_number==1:
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png("res://docs/previews/victory-camp-button-ko.png")
	# Click the actual HUD signal: story remains an interlude before camp.
	b.hud.get_node("Layout/NextStage").pressed.emit()
	await process_frame
	await process_frame
	check(current_scene!=null and current_scene.name=="StoryScreen","Victory action opens the stage story")
	check(root.get_node("GameSession").story_stage.stage_number==5,"Victory action keeps the cleared stage story")
	root.get_node("GameSession").finish_story()
	var start := Time.get_ticks_msec()
	while (current_scene==null or current_scene.name!="CampScreen") and Time.get_ticks_msec()-start<30000: await process_frame
	check(current_scene!=null and current_scene.name=="CampScreen","Story completion returns to camp")
	b.queue_free()
	await process_frame
	print("VICTORY CAMP LABEL / STORY / CAMP: %d failures" % failures)
	quit(1 if failures else 0)
