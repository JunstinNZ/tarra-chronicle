extends SceneTree

const SAVE_PATH = "user://campaign_progress_v1.json"
var failures := 0
var scene: PackedScene

func check(ok: bool, label: String):
	if not ok:
		failures += 1
		push_error(label)

func _initialize(): call_deferred("run")

func fixture(keys: Array):
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	file.store_string(JSON.stringify({"version":1, "unit_xp":{"garr":300}, "cleared":keys}))
	file.close()

func run():
	scene = load("res://scenes/battle/battle.tscn")
	var existed := FileAccess.file_exists(SAVE_PATH)
	var original := FileAccess.get_file_as_bytes(SAVE_PATH) if existed else PackedByteArray()
	var template = scene.instantiate()
	var campaign: CampaignDefinition = template.campaign
	var keys: Array = campaign.stages.map(func(stage): return str(stage.stage_key))
	template.free()
	for scenario in [
		{"cleared":[], "expected":1},
		{"cleared":[keys[0],keys[1]], "expected":3},
		{"cleared":[keys[0],keys[2],"retired_stage"], "expected":2},
		{"cleared":keys, "expected":keys.size()},
	]:
		fixture(scenario.cleared)
		var saved := FileAccess.get_file_as_bytes(SAVE_PATH)
		var game = scene.instantiate()
		game.resume_campaign = true
		game.campaign = campaign.duplicate()
		game.campaign.stages.reverse()
		root.add_child(game)
		await process_frame
		check(game.stage_number == scenario.expected and game.wave == 1, "Resume chooses first uncleared stage in numeric order, or last stage after completion")
		check(game.progress.unit_xp.get("garr") == 300 and FileAccess.get_file_as_bytes(SAVE_PATH) == saved, "Startup preserves saved XP and does not rewrite progress")
		game.queue_free()
		await process_frame
	fixture([keys[0],keys[1]])
	for mode in ["inspector", "level_override", "no_progression"]:
		var game = scene.instantiate()
		game.resume_campaign = true
		game.stage_number = 4
		game.start_wave = 4
		if mode == "inspector": game.resume_campaign = false
		elif mode == "level_override": game.test_party_level = 8
		else: game.progression_enabled = false
		root.add_child(game)
		await process_frame
		check(game.stage_number == 4 and game.wave == 4, "Explicit test entry bypasses resume: " + mode)
		game.queue_free()
		await process_frame
	fixture([])
	var game = scene.instantiate()
	game.resume_campaign = true
	root.add_child(game)
	await process_frame
	game.wave = game.waves.size()
	game.units = game.units.filter(func(unit): return not unit.enemy)
	game._check_end()
	check(str(campaign.stages[0].stage_key) in game.progress.cleared, "Final-wave victory commits the permanent clear key")
	game.queue_free()
	await process_frame
	game = scene.instantiate()
	game.resume_campaign = true
	root.add_child(game)
	await process_frame
	check(game.stage_number == 2 and game.wave == 1, "A new battle resumes after a saved final-wave victory")
	game.queue_free()
	await process_frame
	if existed:
		var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
		file.store_buffer(original)
		file.close()
	else:
		DirAccess.remove_absolute(SAVE_PATH)
	await create_timer(0.25).timeout
	print("CAMPAIGN RESUME / SAVED CLEAR / INSPECTOR OVERRIDE: %d failures" % failures)
	quit(1 if failures else 0)
