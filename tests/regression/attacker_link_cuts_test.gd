extends SceneTree
var failures: int = 0
func check(ok: bool, label: String):
	if not ok: failures+=1; push_error(label)
func _initialize(): run.call_deferred()
func run():
	var b = load("res://scenes/battle/battle.tscn").instantiate()
	b.progression_enabled=false
	root.add_child(b)
	await process_frame
	var cuts = b.attacker_cuts
	var one: Dictionary = b.units[0]
	var two: Dictionary = b.units[5]
	var caster: Dictionary = b.units[3]
	var skill: SkillDefinition = load("res://data/skills/fire.tres")
	var entry := {"owner":one,"skills":[{"caster":caster.name,"skill":"Flame Burst"},{"caster":"Lena","skill":"Wind Arrow"},{"caster":"Walter","skill":"Healing Prayer"}]}
	cuts.present([entry])
	cuts._process(0.2)
	check(cuts.visible and cuts.get_child(0).visible and not cuts.get_child(1).visible,"one linked attacker gives one cut")
	check(cuts.get_child(0).get_node("Portrait").texture==one.definition.full_body,"portrait is attacker not linker")
	var list_label = cuts.get_child(0).get_node("Skill")
	check(list_label.text.contains(GameText.text("Flame Burst")) and list_label.text.contains(GameText.text("Wind Arrow")) and list_label.text.contains(GameText.text("Healing Prayer")),"three distinct skill summaries appear immediately")
	var original_list: String = list_label.text
	cuts.show_skill_page(1)
	check(list_label.text==original_list,"a single summary page remains stable")
	check(list_label.max_lines_visible==-1,"no two-line truncation")
	check(list_label.get_visible_line_count()>=list_label.get_line_count(),"all list rows fit vertically")
	var other := {"owner":two,"skills":[{"caster":caster.name,"skill":skill.display_name}]}
	cuts.present([entry,other])
	cuts._process(0.2)
	check(cuts.get_child(0).visible and cuts.get_child(1).visible,"two linked attackers visible together")
	check(cuts.get_child(1).get_node("Portrait").texture==two.definition.full_body,"second attacker has own portrait")
	cuts.announce(caster,skill,two)
	check(cuts.get_child(0).get_node("Skill").text==original_list,"another attacker announcement leaves this summary unchanged")
	var first_rect := Rect2(cuts.origins[0],Vector2(cuts.panel_width,cuts.panel_height))
	var second_rect := Rect2(cuts.origins[1],Vector2(cuts.panel_width,cuts.panel_height))
	check(not first_rect.intersects(second_rect),"two strips do not overlap")
	check(cuts.origins[0].x<cuts.origins[1].x and cuts.origins[0].y<cuts.origins[1].y,"attacker one upper-left and attacker two lower-right")
	check(cuts.get_child(0).get_node("Portrait").size==Vector2(220,440),"full-body art leaves a separate readable summary column")
	check(cuts.get_child(0).get_node("Portrait").position.x<cuts.get_child(1).get_node("Portrait").position.x,"portraits align to opposite sides")
	for i in range(2):
		var portrait = cuts.get_child(i).get_node("Portrait")
		check(cuts.origins[i].y+portrait.position.y>=0 and cuts.origins[i].y+portrait.position.y+portrait.size.y<=656,"large portraits stay inside field vertically")
	check(not cuts.has_node("Dimmer"),"battlefield dimmer removed")
	check(cuts.get_child(0).get_node("Skill").size.x>=200,"large portrait preserves skill-list width")
	var age: float = cuts.age
	b.get_node("PauseMenu").open()
	await create_timer(0.1).timeout
	check(cuts.age==age,"pause freezes strips")
	b.get_node("PauseMenu").close()
	b.set_battle_speed(2)
	cuts._process(0.1)
	check(is_equal_approx(cuts.age-age,0.2),"strips follow combat speed")
	for language in ["ko","en"]:
		root.get_node("LanguageSettings").set_language(language,false)
		check(cuts.get_child(0).get_node("Owner").text.begins_with(GameText.text(one.name)),"owner label localizes")
	cuts.present([{"owner":two,"skills":[],"slot":1}])
	check(cuts.origins[0].x>8.0 and cuts.origins[0].y>300.0,"second attacker alone retains lower-right slot")
	cuts.show_skill_page(0)
	cuts.dismiss()
	cuts._process(cuts.exit_duration*0.5/b.battle_speed)
	check(cuts.visible and cuts.exiting and cuts.get_child(0).modulate.a<1.0,"cut fades before hiding")
	cuts._process(cuts.exit_duration/b.battle_speed)
	check(not cuts.visible and not cuts.exiting,"cut exit fully hides and clears layer")
	cuts.present([])
	check(not cuts.visible,"no active links means no cut")
	cuts.present([entry,other])
	b._restart(false)
	check(not cuts.visible and cuts.owners.is_empty(),"restart clears portrait strips")
	cuts.clear()
	var repeated: Array = []
	for n in range(5): repeated.append({"caster":"Caster %d" % n,"skill":"Arcane Field"})
	for title in ["Sword Mastery","Axe Mastery","Cross Shot","Flame Burst"]:
		repeated.append({"caster":"Caster","skill":title})
	cuts.present([{"owner":one,"skills":repeated}])
	var summary: Label = cuts.get_child(0).get_node("Skill")
	check(summary.text.contains("×5"),"five identical activations collapse into one counted group")
	check(not summary.text.contains("Caster"),"caster names do not flood summary")
	check(summary.text.split("\n").size()==3,"at most three distinct groups per page")
	check(summary.get_theme_font_size("font_size")>=18,"summary does not shrink to unreadable font")
	cuts.announce(caster,skill,one)
	check(summary.text.contains(GameText.text(skill.display_name)),"active skill switches to its summary page")
	check(cuts.get_child(0).get_node("Owner").text.contains("2/2"),"multi-page summary exposes page position")
	check(repeated.size()==9,"summary never removes actual skill activations")
	cuts.clear()
	b.queue_free()
	await process_frame
	print("SIMULTANEOUS ATTACKER CUTS: %d failures" % failures)
	quit(1 if failures else 0)
