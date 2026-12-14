extends SceneTree
var failures := 0
func check(ok: bool, label: String):
	if not ok:
		failures += 1
		push_error(label)
func _initialize(): run.call_deferred()
func run():
	var b = load("res://tests/tools/instant_battle.tscn").instantiate()
	root.add_child(b)
	await process_frame
	b.set_process(false)
	b.effects_layer.set_script(load("res://tests/tools/quiet_effects.gd"))
	var context := {"leaders":[0,1],"participants":[0,1,2,3,4],"owners":{0:0,1:1,2:0,3:0,4:0},"edges":[]}
	var group := {"leaders":[0,1],"victims":[100]}
	var kinds: Array = []
	for unit_key in ["kain","lena","erin","lucian","guard","sera"]:
		var definition: UnitDefinition = load("res://data/units/allies/"+unit_key+".tres")
		var caster: Dictionary = b._from_definition(2,definition,Vector2i(2,5),false)
		caster.hp = 50
		var owner = b._unit(0,"Attacker",Vector2i(2,2),false,1000,0,-1)
		var target = b._unit(100,"Target",Vector2i(2,3),true,10000,0,-1)
		var recipient = b._unit(4,"Patient",Vector2i(0,0),false,1000,0,-1)
		recipient.hp = 50
		var original: Array = [owner,caster,target,recipient]
		var ability: SkillDefinition = definition.link_skill_3
		var acts := [{"caster":2,"skill":ability,"link_count":3},{"caster":2,"skill":ability,"link_count":3}]
		var rng_state: int = b.rng.state
		var logs: Array = []
		for enabled in [false,true]:
			b.units = original.duplicate(true)
			b.rng.state = rng_state
			b.combat_log.clear()
			b.fire_screen.reset_sequence()
			b.fire_screen.enabled = enabled
			var count: int = b.fire_screen.play_count
			await b._perform_links(group,context,acts,ability.effect==SkillDefinition.Effect.HEAL)
			logs.append(b.combat_log.duplicate(true))
			check(b.fire_screen.play_count-count==(1 if enabled else 0),"Repeated ultimate groups present once per kind without dropping activations")
		check(not logs[0].is_empty() and logs[0]==logs[1],"Ultimate visual toggle preserves damage/heal values and event ordering")
		kinds.append(b.fire_screen.current_kind)
		check(not b.fire_screen.play_skill(caster,definition.link_skill_1),"Link1 never requests ultimate presentation")
		if unit_key=="sera":
			check(b.units[1].hp>50 and b.units[3].hp>50,"Cleric Link3 actually heals self and a distant off-axis ally")
	check(kinds==[&"sword",&"axe",&"bow",&"fire",&"water",&"heal"],"All six ultimate kinds select their matching texture")
	b._restart(false)
	check(not b.fire_screen.playing and b.fire_screen.used_kinds.is_empty(),"Restart removes ultimate overlay and sequence gates")
	b.queue_free()
	await process_frame
	print("ULTIMATE PRESENTATION / SIX KINDS / COMBAT PARITY: %d failures" % failures)
	quit(1 if failures else 0)
