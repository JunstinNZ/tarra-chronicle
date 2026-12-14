extends SceneTree
var failures := 0
func check(ok: bool,label: String):
	if not ok: failures += 1; push_error(label)
func _initialize(): call_deferred("run")
func run():
	for extent in [Vector2i(720,1280),Vector2i(720,1560),Vector2i(900,1280),Vector2i(480,800)]:
		var viewport = SubViewport.new()
		viewport.size = extent
		root.add_child(viewport)
		var game = load("res://scenes/battle/battle.tscn").instantiate()
		game.resume_campaign = false
		game.progression_enabled = false
		game.start_wave = 1
		viewport.add_child(game)
		await process_frame
		game.get_node("BattleLayout").apply_layout()
		var layout = game.hud.get_node("Layout")
		var dial = layout.get_node("TimerDial")
		var text = layout.get_node("TimerText")
		var bar = layout.get_node("MoveTimer")
		var groove = layout.get_node("TimerGroove")
		check(text.position==dial.position and text.size==dial.size,"Seconds stay centered in the round dial")
		check(text.get_rect().end.x<=bar.position.x,"Numeric dial is left of the bar")
		check(groove.get_rect().encloses(bar.get_rect()),"Recessed groove surrounds the actual countdown fill")
		check(groove.get_rect().end.x<=extent.x and dial.position.x>=0,"Timer fits portrait and narrow screens")
		game.hud.update_state("",1,5,1,"","",false,true,2.5,6,game.units)
		check(bar.value==2.5 and text.text=="3","Fill is continuous while seconds use ceiling whole numbers")
		game.hud.update_state("",1,5,1,"","",true,false,0,6,game.units)
		check(text.text=="…" and bar.value==0,"Enemy resolution fits the compact dial with an empty spent gauge")
		game.hud.update_state("",1,5,1,"","",false,false,0,6,game.units,true)
		check(text.text=="0" and bar.value==0,"Finished state fits the compact dial with no remaining fill")
		game.queue_free()
		await process_frame
		viewport.queue_free()
		await process_frame
	print("RECESSED MOVEMENT GAUGE / LEFT DIAL: %d failures" % failures)
	quit(1 if failures else 0)
