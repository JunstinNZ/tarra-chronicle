extends SceneTree
var failures := 0
func check(ok: bool, label: String):
	if not ok:
		failures += 1
		push_error(label)
func _initialize(): run.call_deferred()
func run():
	CampaignEconomy.commit({"version":1,"economy_version":1,"gold":123,"unit_xp":{},"skill_fragments":{},"cleared":[],"tutorial_completed":true})
	var b = load("res://scenes/battle/battle.tscn").instantiate()
	b.resume_campaign = false
	root.add_child(b)
	await process_frame
	b.set_process(false)
	var ui = b.get_node("BattleRewards")
	check(ui.total_gold==123 and ui.get_node("Wallet").visible,"Battle reads and displays saved wallet")
	check(ui.get_node("Announcement").visible and ui.stage_number==1 and ui.wave_number==1,"Initial wave announces stage and wave")
	if "--capture" in OS.get_cmdline_user_args():
		root.get_node("LanguageSettings").set_language("ko",false)
		ui._process(0.5)
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://docs/previews/battle-wave-intro-ko.png")
	var frozen: float = ui.announcement_age
	paused = true
	await create_timer(0.04).timeout
	check(ui.announcement_age==frozen,"Pause freezes announcement fade")
	paused = false
	ui._process(ui.announcement_duration+0.01)
	check(not ui.get_node("Announcement").visible,"Wave announcement fades away")
	var enemy: Dictionary = b.units.filter(func(u): return u.enemy)[0]
	var reward: int = CampaignEconomy.kill_gold(enemy.definition,1)
	b._hurt(enemy.id,99999)
	check(ui.total_gold==123+reward and b.progress.encounter_rewards.kills==reward,"Actual kill immediately updates wallet and run breakdown")
	var floating: Array = b.effects_layer.get_children().filter(func(effect): return effect.kind=="gold")
	check(floating.size()==1 and floating[0].get_node("DamageNumber").visible and floating[0].get_node("DamageNumber").text=="+%d G" % reward,"Actual kill creates readable gold gain at enemy")
	if "--capture" in OS.get_cmdline_user_args():
		for frame in range(3): await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://docs/previews/battle-gold-gain-ko.png")
	b.progress.award_enemy(enemy)
	var summon: Dictionary = enemy.duplicate()
	summon.id = 9999
	summon.summoned = true
	b.progress.award_enemy(summon)
	check(b.progress.gold==123+reward and b.effects_layer.get_children().filter(func(effect): return effect.kind=="gold").size()==1,"Duplicate kill and summoned enemy never pay or display gold")
	b.wave = 2
	b._spawn_wave()
	check(ui.get_node("Announcement").visible and ui.wave_number==2,"Advancing a real wave refreshes the center announcement")
	for wave in range(1,b.waves.size()+1):
		b.wave = wave
		b.progress.award_wave()
	var earned: int = reward+CampaignEconomy.wave_gold(1)*b.waves.size()+CampaignEconomy.clear_gold(1,true)
	check(b.progress.gold==123+earned and CampaignEconomy.read().gold==123+earned,"Displayed gold matches committed kill/wave/clear/first-clear rewards")
	check(b.progress.encounter_rewards.clear==CampaignEconomy.clear_gold(1,false) and b.progress.encounter_rewards.first_clear>0,"Summary separates first-clear bonus from ordinary clear reward")
	b.units = b.units.filter(func(u): return not u.enemy)
	b.story_flow_enabled = true
	b._check_end()
	b._process(0.0)
	check(ui.get_node("Summary").visible and not b.hud.get_node("Layout/NextStage").visible,"Victory opens reward popup once instead of duplicate action button")
	var committed: String = FileAccess.get_file_as_string(CampaignEconomy.SAVE_PATH)
	for extent in [Vector2i(720,1280),Vector2i(720,1560),Vector2i(960,1280)]:
		root.size = extent
		for locale in ["en","ko","zh_TW","es","pt_BR"]:
			root.get_node("LanguageSettings").set_language(locale,false)
			for frame in range(4): await process_frame
			var panel: Control = ui.get_node("Summary/Center/Panel")
			var wallet: Control = ui.get_node("Wallet")
			var timer: Control = b.hud.get_node("Layout/TimerGroove")
			check(wallet.get_theme_stylebox("panel") is StyleBoxEmpty,"Wallet has no background or underline")
			check(is_equal_approx(wallet.get_global_rect().end.x,timer.get_global_rect().end.x) and wallet.get_global_rect().end.y<timer.get_global_rect().position.y,"Gold sits directly above the time gauge, aligned right")
			check(ui.get_node("Wallet/Gold").text==GameText.text("Gold : %d") % b.progress.gold,"Live gold uses compact label with no G suffix")
			check(root.get_visible_rect().grow(-16).encloses(panel.get_global_rect()),"Translated reward popup fits portrait viewport")
			for node in panel.get_node("Body").get_children():
				if node is Label or node is Button:
					check(node.get_theme_font("font").get_string_size(node.text,HORIZONTAL_ALIGNMENT_LEFT,-1,node.get_theme_font_size("font_size")).x<=node.size.x,"Reward text fits without truncation")
			check(ui.get_node("Summary/Center/Panel/Body/Total").text==GameText.text("Gold earned this run: +%d G") % earned,"Run total is accurate in each language")
			if "--capture" in OS.get_cmdline_user_args() and locale=="ko" and extent==Vector2i(720,1280):
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png("res://docs/previews/battle-gold-summary-ko.png")
	check(FileAccess.get_file_as_string(CampaignEconomy.SAVE_PATH)==committed,"Refreshing reward UI never pays again or edits saves")
	ui.get_node("Summary/Center/Panel/Body/Continue").pressed.emit()
	await process_frame
	await process_frame
	check(current_scene!=null and current_scene.name=="StoryScreen" and not ui.get_node("Summary").visible,"Actual reward popup button continues through stage story")
	b._restart(false)
	check(not ui.get_node("Summary").visible and not ui.summary_shown and b.progress.encounter_rewards.kills==0,"Retry resets this-run totals and popup, retaining saved wallet")
	b.wave = b.waves.size()
	b.progress.award_wave()
	check(b.progress.encounter_rewards.first_clear==0,"Replayed stage never reports another first-clear bonus")
	b._restart(false)
	b.units = b.units.filter(func(u): return u.enemy)
	b._check_end()
	b._process(0.0)
	check(not ui.get_node("Summary").visible,"Defeat never displays a stage-clear reward popup")
	b.queue_free()
	await process_frame
	print("BATTLE GOLD / REWARDS / WAVE ANNOUNCEMENT / LOCALIZED MOBILE LAYOUT: %d failures" % failures)
	quit(1 if failures else 0)
