extends SceneTree
var failures := 0
func check(ok: bool,label: String):
	if not ok:
		failures+=1
		push_error(label)
func _initialize(): run.call_deferred()
func settle():
	await process_frame
	await process_frame
	var start:=Time.get_ticks_msec()
	while root.get_node("GameSession").loading and Time.get_ticks_msec()-start<30000:
		await process_frame
	check(not root.get_node("GameSession").loading,"Scene loading finishes without blocking the flow")
func run():
	var session = root.get_node("GameSession")
	# Validation is launched with isolated APPDATA/LOCALAPPDATA, never real saves.
	if FileAccess.file_exists(session.SAVE_PATH): DirAccess.remove_absolute(session.SAVE_PATH)
	session.to_title()
	await settle()
	var first_title = current_scene
	check(not first_title.menu.get_node("Continue").visible,"First-time players do not see Continue")
	check(first_title.menu.get_node("NewGame").has_focus(),"New Game receives initial keyboard focus")
	var starter := FileAccess.open(session.SAVE_PATH,FileAccess.WRITE)
	starter.store_string(JSON.stringify({"version":1,"unit_xp":{},"cleared":[],"tutorial_completed":false}))
	starter.close()
	first_title._refresh()
	check(first_title.menu.get_node("Continue").visible and not first_title.menu.get_node("Continue").disabled,"Started campaign can resume even before its first clear")
	var previous := {"version":1,"unit_xp":{"knight":5000,"guard":5000},"cleared":["stage_001","stage_002"]}
	var file := FileAccess.open(session.SAVE_PATH,FileAccess.WRITE)
	file.store_string(JSON.stringify(previous))
	file.close()
	session.to_title()
	await settle()
	var before_confirmation := FileAccess.get_file_as_bytes(session.SAVE_PATH)
	var title = current_scene
	title._new_game()
	check(title.get_node("Confirm").visible,"Existing save requires in-game New Game confirmation")
	check(FileAccess.get_file_as_bytes(session.SAVE_PATH)==before_confirmation,"Opening confirmation does not overwrite save")
	title.get_node("Confirm/Center/Panel/Body/Cancel").pressed.emit()
	check(not title.get_node("Confirm").visible and FileAccess.get_file_as_bytes(session.SAVE_PATH)==before_confirmation,"Cancel preserves save and closes confirmation")
	title._new_game()
	title.get_node("Confirm/Center/Panel/Body/Start").pressed.emit()
	await settle()
	check(current_scene.name=="CampScreen","New Game enters the camp before tutorial")
	current_scene._depart()
	await settle()
	var battle = current_scene
	check(battle.stage_number==0 and battle.tutorial.active(),"New Game launches tutorial")
	check(session.saved_data().unit_xp.is_empty() and session.saved_data().cleared.is_empty(),"Confirmed New Game resets XP and clears")
	check(battle.units.filter(func(u):return not u.enemy).all(func(u):return u.level==1),"New Game party is level one")
	battle.set_battle_speed(3)
	session.finish_tutorial(battle)
	await settle()
	check(current_scene is Control and session.story_stage.stage_number==0,"Tutorial completion opens prologue story")
	check(session.saved_data().tutorial_completed,"Tutorial completion persists")
	session.finish_story()
	await settle()
	check(current_scene.name=="CampScreen","Prologue returns to camp")
	current_scene._depart()
	await settle()
	battle = current_scene
	check(battle.stage_number==1 and battle.progression_enabled,"Prologue continues to real stage one")
	check(battle.battle_speed==3 and battle.cutin.combat_speed==3 and battle.effects_layer.playback_speed==3,"Selected speed survives story and new battle scene")
	battle._spawn_wave()
	check(battle.battle_speed==3,"Wave spawn preserves selected speed")
	check(battle.units.filter(func(u):return not u.enemy).all(func(u):return u.level==1),"Stage one starts level one after prologue")
	var pause_menu=battle.get_node("PauseMenu")
	pause_menu.open()
	pause_menu.body.get_node("TitleScreen").pressed.emit()
	await settle()
	check(not paused and current_scene.name=="TitleScreen","Pause title button resumes tree before scene change")
	previous["tutorial_completed"]=true
	previous.unit_xp.clear()
	var catalog: GameContentCatalog=load("res://data/catalogs/game_content.tres")
	for definition in catalog.units.slice(0,6): previous.unit_xp[str(definition.unit_key)]=ProgressionRules.total_for_level(12)
	file = FileAccess.open(session.SAVE_PATH,FileAccess.WRITE)
	file.store_string(JSON.stringify(previous))
	file.close()
	session.continue_game()
	await settle()
	check(current_scene.name=="CampScreen" and session.hub_stage==3,"Continue prepares first uncleared stage in camp")
	current_scene._depart()
	await settle()
	battle=current_scene
	check(battle.stage_number==3,"Continue resumes first uncleared stage")
	check(battle.units.filter(func(u):return not u.enemy).all(func(u):return u.level==12),"Continue preserves saved levels")
	check(battle.units.filter(func(u):return u.enemy).all(func(u):return u.level>=12),"Overleveled save receives matching enemy floor")
	var saved_bytes := FileAccess.get_file_as_bytes(session.SAVE_PATH)
	session.launch(0,true)
	await settle()
	battle=current_scene
	check(battle.test_party_level==1 and battle.tutorial_practice,"Practice tutorial is level-one sandbox")
	session.finish_tutorial(battle)
	await settle()
	check(FileAccess.get_file_as_bytes(session.SAVE_PATH)==saved_bytes,"Practice tutorial leaves campaign save byte-identical")
	session.story_stage=load("res://data/stages/stage_005/stage.tres")
	session.finish_story()
	await settle()
	check(current_scene.name=="CampScreen","Final story returns to camp for replay and training")
	print("NEW GAME / CONTINUE / TUTORIAL PRACTICE / SAVE FLOW: %d failures" % failures)
	await create_timer(0.5).timeout
	quit(1 if failures else 0)
