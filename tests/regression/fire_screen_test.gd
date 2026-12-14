extends SceneTree
var failures := 0
func check(ok: bool,label: String):
 if not ok:
  failures+=1
  push_error(label)
func _initialize():run.call_deferred()
func run():
 var b=load("res://scenes/battle/battle.tscn").instantiate()
 b.progression_enabled=false
 b.resume_campaign=false
 root.add_child(b)
 await process_frame
 var fx=b.fire_screen
 check(fx.enabled and fx.coverage<=0.35 and fx.softness>=2.0,"Link3 presentation is enabled with restrained opacity and soft edges")
 fx.enabled=true
 fx.reset_sequence()
 check(fx.play_fire(),"First fire presentation starts")
 check(not fx.play_fire(),"Repeated fire cannot stack within a resolution")
 fx.set_process(false)
 fx._process(0.1)
 check(is_equal_approx(fx.age,0.1),"Effect advances at normal speed")
 b.battle_speed=3.0
 fx._process(0.1)
 check(is_equal_approx(fx.age,0.4),"Effect follows live combat speed")
 fx.set_process(true)
 b.get_node("PauseMenu").open()
 var frozen: float=fx.age
 await create_timer(0.08).timeout
 check(fx.age==frozen,"Pause freezes overlay and shader phase")
 b.get_node("PauseMenu").close()
 fx.clear()
 check(not fx.playing and not fx.get_node("Flames").visible,"Clear removes overlay immediately")
 b.battle_speed=100.0
 var a=b._unit(0,"Kain",Vector2i(2,2),false,1000,30,0)
 var z=b._unit(1,"Lena",Vector2i(2,4),false,1000,30,1)
 var caster=b._unit(2,"Lucian",Vector2i(2,0),false,1000,10,3)
 caster.element=SkillDefinition.Element.FIRE
 caster.matk=40
 var enemy=b._unit(100,"Target",Vector2i(2,3),true,10000,0,6)
 var original: Array=[a,z,caster,enemy]
 var context={"leaders":[0,1],"participants":[0,1,2],"owners":{0:0,1:1,2:0},"edges":[]}
 var group={"leaders":[0,1],"victims":[100]}
 var skill: SkillDefinition=load("res://data/skills/role_links/mage_1.tres")
 var acts=[{"caster":2,"skill":skill,"link_count":2},{"caster":2,"skill":skill,"link_count":2}]
 var cells=CombatRules.linked_skill_cells(original,caster,skill,context,b.board.columns,b.board.rows)
 check(cells.size()==9 and Vector2i(2,2) in cells and Vector2i(2,0) not in cells,"Fire field is attacker-centered 3x3, not remote linker-centered")
 b.effects_layer.clear()
 await process_frame
 b.effects_layer.show_link_flames(cells,b.board.cell_size)
 check(b.effects_layer.get_child_count()==9,"Flames cover empty cells as well as targets")
 for effect in b.effects_layer.get_children():
  check(effect.kind=="tile_fire","Only small tile flames spawned")
  effect.set_process(false)
  effect._process(0.3)
  check(is_equal_approx(effect.age,0.3),"Local flame respects visual time")
 b.effects_layer.clear()
 var edge_models=original.duplicate(true)
 edge_models[0].p=Vector2i.ZERO
 var clipped=CombatRules.linked_skill_cells(edge_models,caster,skill,context,b.board.columns,b.board.rows)
 check(clipped.size()==4,"Corner field is clipped to four board cells")
 var state: int=b.rng.state
 var logs: Array=[]
 for enabled in [false,true]:
  b.units=original.duplicate(true)
  b.combat_log.clear()
  b.rng.state=state
  b.effects_layer.link_flames_enabled=enabled
  fx.reset_sequence()
  var before: int=fx.play_count
  await b._perform_links(group,context,acts,false)
  logs.append(b.combat_log.duplicate(true))
  check(fx.play_count==before,"Link 1 never triggers the deferred large screen")
 check(logs[0].size()==2 and logs[0]==logs[1],"Screen presentation preserves all damage amounts and activation order")
 fx.enabled=true
 fx.reset_sequence()
 b.units=original.duplicate(true)
 b.units[2].element=SkillDefinition.Element.WATER
 var count: int=fx.play_count
 await b._perform_links(group,context,acts,false)
 check(fx.play_count==count,"Non-fire magic never triggers fire screen")
 fx.play_fire()
 b._restart(false)
 check(not fx.playing and not fx.used_in_sequence,"Battle restart clears presentation and sequence gate")
 b.queue_free()
 await process_frame
 await create_timer(0.2).timeout
 print("FIRE SCREEN / REAL LINKS / DAMAGE PARITY / PAUSE: %d failures" % failures)
 quit(1 if failures else 0)
