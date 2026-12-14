extends SceneTree
func _initialize(): run.call_deferred()
func run():
 var game=load("res://scenes/battle/battle.tscn").instantiate()
 game.progression_enabled=false
 game.resume_campaign=false
 root.add_child(game)
 await process_frame
 var cells: Array=[]
 for y in range(2,5):
  for x in range(1,4): cells.append(Vector2i(x,y))
 game.effects_layer.show_link_flames(cells,game.board.cell_size)
 for effect in game.effects_layer.get_children():
  effect.set_process(false)
  effect._process(0.28)
 for frame in range(3): await process_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("res://docs/previews/link-flames.png")
 if "--animate" in OS.get_cmdline_user_args():
  var directory="res://.godot/validation/link-flame-frames"
  DirAccess.make_dir_recursive_absolute(directory)
  for index in range(36):
   for effect in game.effects_layer.get_children():
    effect.age=float(index)/30.0
    effect.queue_redraw()
   for frame in range(2): await process_frame
   await RenderingServer.frame_post_draw
   root.get_texture().get_image().save_png(directory+"/frame-%03d.png" % index)
 game.queue_free()
 await process_frame
 await create_timer(0.2).timeout
 quit()
