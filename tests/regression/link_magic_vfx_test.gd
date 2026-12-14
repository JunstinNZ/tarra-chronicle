extends SceneTree
var failures := 0
func check(ok: bool, label: String):
 if not ok:
  failures += 1
  push_error(label)
func _initialize(): run.call_deferred()
func run():
 var b=load("res://scenes/battle/battle.tscn").instantiate()
 b.progression_enabled=false
 b.resume_campaign=false
 root.add_child(b)
 await process_frame
 var cells: Array=[Vector2i(1,1),Vector2i(2,1),Vector2i(3,1)]
 var excluded: Array=[Vector2i(2,1)]
 for element in [SkillDefinition.Element.FIRE,SkillDefinition.Element.WATER,SkillDefinition.Element.LIGHTNING]:
  b.effects_layer.clear()
  await process_frame
  b.effects_layer.show_link_magic(cells,b.board.cell_size,element,false,excluded)
  check(b.effects_layer.get_child_count()==2,"Attack magic excludes attacker cell, preserves other cells")
  for effect in b.effects_layer.get_children():
   check(effect.position!=(Vector2(excluded[0])+Vector2.ONE*0.5)*b.board.cell_size,"No attack animation at attacker position")
 b.effects_layer.clear()
 await process_frame
 b.effects_layer.show_link_magic(cells,b.board.cell_size,SkillDefinition.Element.HOLY,true,excluded)
 check(b.effects_layer.get_child_count()==3,"Healing does not exclude attacker cell")
 var effect=b.effects_layer.get_child(0)
 check(effect.kind=="tile_holy" and effect.holy_animation.get_frame_count(&"default")==16,"Heal uses real 16-frame sheet")
 check(effect.water_animation.get_frame_count(&"default")==16,"Water uses real 16-frame sheet")
 check(effect.lightning_animation.get_frame_count(&"default")==11,"Lightning uses eleven original frames")
 b.get_node("PauseMenu").open()
 var frozen: float=effect.age
 await create_timer(0.06).timeout
 check(effect.age==frozen,"Pause freezes local magic")
 b.get_node("PauseMenu").close()
 effect.set_process(false)
 effect.playback_speed=3
 effect._process(0.1)
 check(is_equal_approx(effect.age-frozen,0.3),"Magic follows battle playback speed")
 var a=b._unit(0,"Kain",Vector2i(2,2),false,1000,30,0)
 var z=b._unit(1,"Lena",Vector2i(2,3),false,1000,30,1)
 z.hp=400
 var caster=b._unit(2,"Mage",Vector2i(2,0),false,1000,10,3)
 caster.matk=40
 var enemy=b._unit(100,"Target",Vector2i(3,2),true,10000,0,6)
 var original: Array=[a,z,caster,enemy]
 var context={"leaders":[0,1],"participants":[0,1,2],"owners":{0:0,1:1,2:0},"edges":[]}
 var group={"leaders":[0,1],"victims":[100]}
 b.battle_speed=100
 for element in [SkillDefinition.Element.FIRE,SkillDefinition.Element.WATER,SkillDefinition.Element.LIGHTNING,SkillDefinition.Element.HOLY]:
  var healing: bool=element==SkillDefinition.Element.HOLY
  var skill: SkillDefinition=load("res://data/skills/role_links/holy_1.tres" if healing else "res://data/skills/role_links/mage_1.tres")
  var acts=[{"caster":2,"skill":skill,"link_count":1}]
  var state: int=b.rng.state
  var logs: Array=[]
  for enabled in [false,true]:
   b.units=original.duplicate(true)
   b.units[2].element=element
   b.rng.state=state
   b.combat_log.clear()
   b.effects_layer.link_magic_enabled=enabled
   b.effects_layer.link_flames_enabled=enabled
   await b._perform_links(group,context,acts,healing)
   logs.append(b.combat_log.duplicate(true))
  check(not logs[0].is_empty() and logs[0]==logs[1],"Element presentation preserves actual damage/heal amounts and activations")
 check(not b.fire_screen.playing,"Large-screen effect stays deferred")
 b.queue_free()
 await process_frame
 await create_timer(0.2).timeout
 print("LINK MAGIC VFX: %d failures" % failures)
 quit(1 if failures else 0)
