extends SceneTree
var failures: int = 0
var checks: int = 0
func check(ok: bool, label: String):
	checks+=1
	if not ok: failures+=1; push_error(label)
func _initialize(): run.call_deferred()
func run():
	for extent in [Vector2i(720,1080),Vector2i(720,1560),Vector2i(900,1280),Vector2i(480,800)]:
		var viewport := SubViewport.new()
		viewport.size = extent
		root.add_child(viewport)
		var b = load("res://scenes/battle/battle.tscn").instantiate()
		b.progression_enabled=false
		viewport.add_child(b)
		await process_frame
		b.get_node("BattleLayout").apply_layout() if b.has_node("BattleLayout") else null
		for language in ["ko","en"]:
			root.get_node("LanguageSettings").set_language(language,false)
			for count in [3,15]:
				var skills: Array = []
				for n in range(count): skills.append({"caster":"Garr the Sentinel","skill":"Sanctuary Cross"})
				var cuts = b.attacker_cuts
				cuts.clear()
				cuts.present([{"owner":b.units[0],"skills":skills,"slot":0},{"owner":b.units[5],"skills":skills,"slot":1}])
				check(not cuts.has_node("Dimmer"),"no full-field dark overlay")
				for phase in [0,1,2,3]:
					if phase==1: cuts._process(cuts.enter_duration*0.5)
					if phase==2: cuts._process(cuts.enter_duration)
					if phase==3:
						cuts.dismiss()
						cuts._process(cuts.exit_duration*0.5)
					for i in range(2):
						var panel = cuts.get_child(i)
						for path in ["Portrait","Backdrop","TextPlate","Owner","Skill"]:
							var control = panel.get_node(path)
							check(Rect2(Vector2.ZERO,Vector2(extent)).grow(0.5).encloses(control.get_global_rect()),"all visual parts inside viewport through animation")
						var label = panel.get_node("Skill")
						check(label.get_visible_line_count()>=label.get_line_count(),"every long-list row visible")
						check(not label.get_global_rect().intersects(panel.get_node("Portrait").get_global_rect()),"summary text and full-body art occupy separate columns")
				var first = cuts.get_child(0)
				var second = cuts.get_child(1)
				check(not first.get_node("TextPlate").get_global_rect().intersects(second.get_node("TextPlate").get_global_rect()),"list plates remain separate")
				check(first.get_node("TextPlate").z_index<first.get_node("Portrait").z_index,"plates cannot slice off artwork")
		viewport.queue_free()
		await process_frame
	print("ATTACKER CUT BOUNDS: %d checks; %d failures" % [checks,failures])
	quit(1 if failures else 0)
