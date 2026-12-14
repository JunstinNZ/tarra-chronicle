extends SceneTree
var failures := 0
func check(ok: bool,label: String):
 if not ok:
  failures+=1
  push_error(label)
func _initialize(): run.call_deferred()
func run():
 var b=load("res://scenes/battle/battle.tscn").instantiate()
 b.progression_enabled=false
 b.resume_campaign=false
 root.add_child(b)
 await process_frame
 for weapon in [SkillDefinition.Weapon.SWORD,SkillDefinition.Weapon.AXE,SkillDefinition.Weapon.BOW]:
  b.effects_layer.clear()
  await process_frame
  b.effects_layer.show_link_weapon([Vector2i(1,2),Vector2i(2,2),Vector2i(3,2)],b.board.cell_size,weapon,Vector2i(2,2),[Vector2i(2,2)])
  check(b.effects_layer.get_child_count()==2,"Weapon field excludes attacker")
  var effect=b.effects_layer.get_child(0)
  check(effect.sword_texture.get_height()>effect.sword_texture.get_width() and effect.axe_texture.get_height()>effect.axe_texture.get_width() and effect.arrow_texture.get_width()>effect.arrow_texture.get_height(),"Weapon silhouettes expose separate upright sword/axe and horizontal arrow textures")
  effect.set_process(false)
  effect.playback_speed=3
  effect._process(0.1)
  check(is_equal_approx(effect.age,0.3),"Weapon presentation follows speed")
 b.battle_speed=100
 for role in ["sword","axe","bow"]:
  for slot in [1,3]:
   var a=b._unit(0,"Kain",Vector2i(2,2),false,1000,30,0)
   var z=b._unit(1,"Lena",Vector2i(4,4),false,1000,30,1)
   var caster=b._unit(2,"Linker",Vector2i(2,0),false,1000,30,0)
   var target_cell:=Vector2i(3,2) if role=="axe" else Vector2i(2,3)
   var enemy=b._unit(100,"Target",target_cell,true,10000,0,6)
   var original: Array=[a,z,caster,enemy]
   var context={"leaders":[0,1],"participants":[0,1,2],"owners":{0:0,1:1,2:0},"edges":[]}
   var group={"leaders":[0,1],"victims":[100]}
   var skill: SkillDefinition=load("res://data/skills/role_links/%s_%d.tres" % [role,slot])
   var state: int=b.rng.state
   var logs: Array=[]
   for enabled in [false,true]:
    b.units=original.duplicate(true)
    b.combat_log.clear()
    b.rng.state=state
    b.effects_layer.link_weapons_enabled=enabled
    await b._perform_links(group,context,[{"caster":2,"skill":skill,"link_count":3}],false)
    logs.append(b.combat_log.duplicate(true))
   check(not logs[0].is_empty() and logs[0]==logs[1],"Weapon slots 1/3 preserve damage and activation count")
 b.effects_layer.clear()
 await process_frame
 var buff: SkillDefinition=load("res://data/skills/role_links/sword_2.tres")
 await b._perform_links({"victims":[]},{},[{"caster":2,"skill":buff}],false)
 check(b.effects_layer.get_child_count()==0,"Attack-up buffs never play area strikes")
 b.queue_free()
 await process_frame
 await create_timer(0.2).timeout
 print("LINK WEAPON VFX: %d failures" % failures)
 quit(1 if failures else 0)
