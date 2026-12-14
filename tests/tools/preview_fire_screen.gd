extends SceneTree
func _initialize(): run.call_deferred()
func run():
 root.get_node("LanguageSettings").set_language("ko",false)
 var game=load("res://scenes/battle/battle.tscn").instantiate()
 game.progression_enabled=false
 game.resume_campaign=false
 root.add_child(game)
 await process_frame
 game.fire_screen.play_fire()
 game.fire_screen.set_process(false)
 for t in [0.12,0.36,0.56,0.8]:
  game.fire_screen.age=t*game.fire_screen.duration
  game.fire_screen._update_material()
  for frame in range(3):await process_frame
  await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png("res://docs/previews/fire-screen-%02d.png" % roundi(t*100))
 if "--animate" in OS.get_cmdline_user_args():
  var directory="res://.godot/validation/fire-screen-frames"
  DirAccess.make_dir_recursive_absolute(directory)
  game.set_process(false)
  game.fire_screen.set_process(false)
  AudioServer.set_bus_mute(AudioServer.get_bus_index("SFX"),true)
  for index in range(90):
   var local_time:=float(index%45)/30.0
   if index%45==0:game.effects_layer.clear()
   if index%45==15:
    game._hurt(100,44,Color("ffb665"),{"source_id":3,"sound":&"fire_burst"})
    game._sync_views()
   for effect in game.effects_layer.get_children():
    effect.set_process(false)
    effect._process(1.0/30.0)
   game.fire_screen.get_node("Flames").visible=local_time<game.fire_screen.duration
   game.fire_screen.age=minf(local_time,game.fire_screen.duration)
   game.fire_screen._update_material()
   for frame in range(2):await process_frame
   await RenderingServer.frame_post_draw
   root.get_texture().get_image().save_png(directory+"/frame-%03d.png" % index)
 game.queue_free()
 await process_frame
 await create_timer(0.2).timeout
 quit()
