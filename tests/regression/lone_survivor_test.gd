extends SceneTree
# A lone ally cannot pincer, so the battle ends as a defeat; clearing the last enemy still wins.
var failures := 0
func check(ok: bool,label: String):
	if not ok:
		failures += 1
		push_error(label)
func _initialize(): call_deferred("run")

func fresh_game():
	var game=load("res://scenes/battle/battle.tscn").instantiate()
	game.progression_enabled = false
	game.advanced_ai_enabled = false
	root.add_child(game)
	await process_frame
	return game

func keep_one_ally(game):
	var kept: Array = []
	var first_ally := true
	for u in game.units:
		if u.enemy or first_ally:
			kept.append(u)
			if not u.enemy: first_ally = false
	game.units = kept

func run():
	var game = await fresh_game()
	check(game._party_setup.size()>=2 and not game.tutorial.active(),"Fixture starts with a multi-ally party outside the tutorial")
	check(not game._check_end() and not game.ended,"A full party against enemies keeps fighting")
	keep_one_ally(game)
	check(game.units.filter(func(u):return not u.enemy).size()==1 and game.units.any(func(u):return u.enemy),"Fixture leaves one ally against enemies")
	check(game._check_end() and game.ended and game.banner=="DEFEAT","One ally left against enemies ends the battle as a defeat")
	check(not game.is_victory(),"Lone-survivor defeat is not reported as a victory")
	game._sync_views()
	check(not game.hud.get_node("Layout/NextStage").visible,"Lone-survivor defeat does not offer the next stage")
	var stage_before: int = game.stage_number
	game.continue_campaign()
	check(game.stage_number==stage_before,"Lone-survivor defeat cannot continue the campaign")
	game.queue_free()
	await process_frame

	# The final kill leaves one ally: the enemy wipe wins (or advances the wave), not a defeat.
	game = await fresh_game()
	game.wave = game.waves.size()
	keep_one_ally(game)
	game.units = game.units.filter(func(u):return not u.enemy)
	check(game._check_end() and game.ended and game.banner!="DEFEAT" and game.is_victory(),"Killing the last enemy with one ally left is still a victory")
	game.queue_free()
	await process_frame

	game = await fresh_game()
	keep_one_ally(game)
	game.units = game.units.filter(func(u):return not u.enemy)
	var wave_before: int = game.wave
	game._check_end()
	check(not game.ended and game.wave==wave_before+1,"Clearing a non-final wave with one ally left advances to the next wave")
	game.queue_free()
	await process_frame

	# The tutorial controls its own flow and keeps the old rule.
	game = await fresh_game()
	var lesson: StageDefinition = game.active_stage.duplicate()
	lesson.is_tutorial = true
	game.active_stage = lesson
	keep_one_ally(game)
	check(not game._check_end() and not game.ended,"Tutorial battles are unaffected by the lone-survivor rule")
	game.queue_free()
	await process_frame

	await create_timer(0.25).timeout
	print("LONE SURVIVOR DEFEAT: %d failures" % failures)
	quit(1 if failures else 0)
