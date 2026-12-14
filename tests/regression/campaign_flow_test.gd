extends SceneTree
const WAVE_RULES = preload("res://scripts/battle/systems/wave_controller.gd")
var failures := 0
var b
func check(ok: bool, label: String):
	if not ok:
		failures+=1
		push_error(label)
func _initialize(): run.call_deferred()
func run():
	var campaign: CampaignDefinition = load("res://data/campaigns/main_campaign.tres")
	check(campaign.stages.size()==20 and campaign.tutorial_stage.waves.size()==3,"Tutorial is separate from twenty authored stages")
	for stage in campaign.stages:
		check(stage.story_pages.size()>=2,"Every stage has authored story pages")
	check(ContentValidator.campaign_errors(campaign).is_empty(),"Campaign including tutorial validates")
	b = load("res://tests/tools/instant_battle.tscn").instantiate()
	b.stage_number=0
	b.resume_campaign=false
	b.progression_enabled=false
	root.add_child(b)
	await process_frame
	b.set_process(false)
	b.effects_layer.set_script(load("res://tests/tools/quiet_effects.gd"))
	check(b.tutorial.active() and b.test_party_level==1 and not b.progression_enabled,"Tutorial uses level-one sandbox")
	check(b.tutorial.can_select(0) and not b.tutorial.can_select(1),"Movement lesson selects only guided unit")
	b._begin(Vector2i(1,5))
	b._try_drag_step(Vector2i(2,5))
	b.dragging=false
	b.selected=-1
	await b._resolve_turn()
	check(b.tutorial.complete,"Actual drag completes first lesson")
	b.tutorial.advance()
	check(b.wave==2 and b.units[b._by_id(0)].p==Vector2i(2,5),"Lesson transition preserves allied positions")
	b._begin(Vector2i(4,6))
	b._try_drag_step(Vector2i(4,5))
	b.last_mover_id=1
	b.dragging=false
	b.selected=-1
	await b._resolve_turn()
	check(b.tutorial.complete and not b.combat_log.is_empty(),"Actual pincer completes second lesson with real damage")
	b.tutorial.advance()
	b._begin(Vector2i(3,7))
	b._try_drag_step(Vector2i(2,7))
	b.last_mover_id=5
	b.dragging=false
	b.selected=-1
	await b._resolve_turn()
	check(b.tutorial.complete,"Remote Garr performs real link skill in final lesson")
	check(b.combat_log.any(func(e): return e.get("kind")=="skill" and e.get("caster")==5),"Linker damage appears in real combat events")
	check(b.progress.unit_xp.is_empty(),"Tutorial grants no permanent XP")
	b.set_battle_speed(3)
	check(b.battle_speed==3 and b.cutin.combat_speed==3 and b.effects_layer.playback_speed==3,"Triple speed reaches battle presentation")
	b.active_stage=campaign.find_stage(5)
	b.waves=b.active_stage.waves.duplicate()
	b.wave=4
	b.units=b.units.filter(func(u): return not u.enemy)
	for ally in b.units: ProgressionRules.apply(ally,15)
	b._spawn_wave()
	var foes: Array=b.units.filter(func(u): return u.enemy)
	check(foes.size()==12,"Inner Circle actually spawns twelve enemies")
	var wave_data = b.waves[b.wave-1]
	var authored_level = func(u): return maxi(u.definition.base_level,wave_data.enemy_level)
	# Floor is the median living party level minus the configured lead; authored wave levels still win.
	check(foes.all(func(u): return u.level==maxi(authored_level.call(u),15-WAVE_RULES.PARTY_LEVEL_LEAD)),"Enemy level floor follows party at spawn")
	b.units=b.units.filter(func(u): return not u.enemy)
	for ally in b.units: ProgressionRules.apply(ally,1)
	b._spawn_wave()
	var low_party_foes: Array=b.units.filter(func(u): return u.enemy)
	check(not low_party_foes.is_empty() and low_party_foes.all(func(u): return u.level==authored_level.call(u)),"A lower-level party keeps authored enemy levels")
	b.units=b.units.filter(func(u): return not u.enemy)
	for ally in b.units: ProgressionRules.apply(ally,15)
	b._spawn_wave()
	b._show_unit_details(100)
	check(b.unit_details.content.get_node("SkillsScroll/Skills").get_child_count()==b.unit_details.current_model.special_actions.size(),"Enemy sheet hides empty link slots")
	check(b.unit_details.content.get_node("Header/Scenery").texture==b.active_stage.background,"Enemy sheet uses encounter backdrop")
	b.unit_details.close()
	b.queue_free()
	await process_frame
	var session = root.get_node("GameSession")
	var title=load("res://scenes/flow/title_screen.tscn").instantiate()
	root.add_child(title)
	await process_frame
	check(title.get_node("Margin/Center/Menu/Tutorial") is Button,"Editable title contains Tutorial button")
	title.queue_free()
	for stage in campaign.stages:
		session.story_stage=stage
		var story=load("res://scenes/flow/story_screen.tscn").instantiate()
		root.add_child(story)
		await process_frame
		var text: String=story.get_node("Margin/Body/Text").text
		await create_timer(0.02).timeout
		check(text==story.get_node("Margin/Body/Text").text,"Story waits for explicit input")
		story._next()
		check(story.page==1,"Next advances one authored page")
		story.queue_free()
		await process_frame
	print("CAMPAIGN FLOW / PRACTICAL TUTORIAL / STORY / LEVEL FLOOR / 12 ENEMIES: %d failures" % failures)
	quit(1 if failures else 0)
