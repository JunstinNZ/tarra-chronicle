extends SceneTree
var failures := 0
func check(ok: bool,label: String) -> void:
	if not ok: failures += 1; push_error(label)
func _initialize(): call_deferred("run")
func run():
	var scene = load("res://scenes/battle/battle.tscn")
	for size in [Vector2i(720,1280),Vector2i(720,1560),Vector2i(900,1280)]:
		var viewport := SubViewport.new()
		viewport.size = size
		root.add_child(viewport)
		var game = scene.instantiate()
		game.progression_enabled = false
		game.advanced_ai_enabled = false
		viewport.add_child(game)
		game.cutins_enabled = false
		await process_frame
		game.get_node("BattleLayout").apply_layout()
		check(not game.hud.has_node("Layout/Party") and not game.hud.has_node("Layout/Actions"),"No bottom party/action strip")
		var field_size = Vector2(game.board.columns,game.board.rows)*game.board.cell_size*game.battlefield.scale
		var field_end = game.battlefield.position+field_size
		check(game.battlefield.position.x >= 0 and field_end.x <= size.x and field_end.y <= size.y,"Scaled board fits portrait viewport")
		check(field_size.x > size.x*(0.9 if float(size.x)/size.y < 0.6 else 0.8),"Board uses available portrait space without clipping")
		var timer: Control = game.hud.get_node("Layout/MoveTimer")
		check(timer.position.x > size.x*0.5 and timer.position.y + timer.size.y < game.battlefield.position.y,"Timer sits above the board on the right")
		var speed: Control = game.get_node("PauseMenu/SpeedButton")
		var timer_text: Control = game.hud.get_node("Layout/TimerText")
		check(timer_text.position.y > speed.position.y + speed.size.y and speed.position.x + speed.size.x <= game.get_node("PauseMenu/PauseButton").position.x, "Lower timer row and top speed/pause controls do not overlap")
		check(game.hud.get_node("Layout/Header/Counters").get_child(0).name == "Turn", "Turn precedes wave in the status row")
		check(timer_text.position.x + timer_text.size.x < timer.position.x, "Gauge and remaining seconds fit side by side")
		var pause = game.get_node("PauseMenu")
		pause.open()
		var tabs = pause.body.get_node("Tabs")
		tabs.current_tab = 1
		await process_frame
		await process_frame
		var legend: Control = tabs.get_node("Help/Content/AffinityLegend")
		check(legend.get_node("Elements").get_combined_minimum_size().x <= legend.size.x, "Full elemental cycle fits Help without clipping")
		check(legend.size.x <= tabs.get_node("Help").size.x, "Help fits panel width")
		check(paused, "Help pauses battle")
		pause.close()
		check(game.hud.get_node("Layout/Warning").position.y + 24 < game.battlefield.position.y, "Compact header clears battlefield")
		game.hud.update_state("Test",1,5,1,"","",false,true,2.5,6.0,game.units)
		check(is_equal_approx(timer.value,2.5) and game.hud.get_node("Layout/TimerText").text == "3","Visible timer follows real remaining time")
		var expected = [UnitDefinition.Role.SWORD,UnitDefinition.Role.AXE,UnitDefinition.Role.HOLY,UnitDefinition.Role.MAGE,UnitDefinition.Role.BOW,UnitDefinition.Role.MAGE]
		for id in range(6):
			var view = game._views[id]
			check(view.definition.role == expected[id],"Role is explicitly configured in resource")
			check(view.get_node("Visuals/RoleBadge/Icon").texture != null,"Allied role icon exists")
			check(not view.get_node("Visuals/TurnBadge").visible,"Allied turn badge is hidden")
			check(view.get_node("Visuals/Frame").get_theme_stylebox("panel").corner_radius_top_left > 0,"Card frame is rounded")
			check(view.get_node("Visuals/Portrait").material is ShaderMaterial,"Portrait itself uses a corner mask")
		var definition: UnitDefinition = load("res://data/units/enemies/goblin.tres").duplicate()
		definition.action_interval = 2
		game.units = [game._from_definition(0,game.unit_catalog[0],Vector2i(0,7),false),game._from_definition(100,definition,Vector2i(4,0),true)]
		game.units[1].atk = 0
		game._sync_views()
		var enemy = game.units[1]
		check(game._views[100].get_node("Visuals/TurnBadge").text == "2","Enemy badge starts at configured interval")
		var enemy_fill = game._views[100].get_node("Visuals/HealthBar").get_theme_stylebox("fill")
		var ally_fill = game._views[0].get_node("Visuals/HealthBar").get_theme_stylebox("fill")
		check(enemy_fill.bg_color == Color("e05252"), "Enemy HP fill is red")
		check(ally_fill.bg_color == Color(0.51,0.79,0.65,1) and ally_fill != enemy_fill, "Enemy HP tint does not mutate allied bars")
		await game._enemy_turn()
		game._sync_views()
		check(enemy.p == Vector2i(4,0) and enemy.action_in == 1,"Enemy waits while its countdown decreases")
		check(game._views[100].get_node("Visuals/TurnBadge").text == "1","Countdown badge updates")
		game._begin(Vector2i(0,7))
		game._drag_to(Vector2i(1,7))
		game.dragging = false
		await game._enemy_turn()
		check(enemy.action_in == 2 and enemy.p != Vector2i(4,0),"Enemy acts at zero and resets countdown")
		game._undo()
		check(game.units[1].action_in == 1 and game.units[1].p == Vector2i(4,0),"Undo restores enemy countdown and position")
		game.queue_free()
		await process_frame
		viewport.queue_free()
		await process_frame
	await create_timer(0.25).timeout
	print("MOBILE CARDS / COUNTDOWN / LAYOUT: %d failures" % failures)
	quit(1 if failures else 0)

