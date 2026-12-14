extends SceneTree
func _initialize(): run.call_deferred()
func run():
 root.get_node("LanguageSettings").set_language("ko",false)
 var b=load("res://scenes/battle/battle.tscn").instantiate()
 b.progression_enabled=false
 b.resume_campaign=false
 b.stage_number=2
 root.add_child(b)
 await process_frame
 AudioServer.set_bus_mute(AudioServer.get_bus_index("Music"),true)
 AudioServer.set_bus_mute(AudioServer.get_bus_index("SFX"),true)
 b.set_process(false)
 for view in b._views.values():view.set_process(false)
 var foes=b.units.filter(func(u):return u.enemy)
 for styles in [[&"sword_slash",&"axe_impact",&"arrow_release"],[&"fire_burst",&"water_pulse",&"lightning_crack"]]:
  b.effects_layer.clear()
  await process_frame
  for index in range(mini(3,foes.size())):
   var u=foes[index]
   u.p=Vector2i(1+index*2,3)
   var view=b._views[u.id]
   view.position=Vector2(u.p)*b.board.cell_size
   view.target_position=view.position
   var color=[Color("ffe7a6"),Color("ffc976"),Color("fff4cc")][index] if styles[0]==&"sword_slash" else [Color("ff9b51"),Color("7de0ff"),Color("dad0ff")][index]
   b._hurt(u.id,[128,94,76][index],color,{"sound":styles[index],"source_id":0})
   view._process(0.03)
  for e in b.effects_layer.get_children():
   e.age=0.065
   e._process(0)
   e.set_process(false)
  for frame in range(4):await process_frame
  await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png("res://docs/previews/impact-"+("weapons" if styles[0]==&"sword_slash" else "magic")+"-ko.png")
 b.queue_free()
 await process_frame
 quit()
