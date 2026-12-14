extends SceneTree
func _initialize(): run.call_deferred()
func run():
 var b=load("res://scenes/battle/battle.tscn").instantiate()
 b.progression_enabled=false
 b.resume_campaign=false
 root.add_child(b)
 await process_frame
 var cells: Array=[]
 for y in range(2,5):
  for x in range(1,4): cells.append(Vector2i(x,y))
 var elements=[SkillDefinition.Element.WATER,SkillDefinition.Element.LIGHTNING,SkillDefinition.Element.HOLY]
 var names=["water","lightning","heal"]
 var directory="res://.godot/validation/link-magic-frames"
 DirAccess.make_dir_recursive_absolute(directory)
 for kind in range(3):
  b.effects_layer.clear()
  await process_frame
  var healing: bool=kind==2
  var field: Array=cells
  if healing:
   field=CombatRules.area_cells(Vector2i(2,3),SkillDefinition.AreaPattern.CROSS,1,false)
  b.effects_layer.show_link_magic(field,b.board.cell_size,elements[kind],healing,[Vector2i(2,3)])
  for effect in b.effects_layer.get_children():
   effect.set_process(false)
   effect.age=0.28
   effect.queue_redraw()
  for frame in range(3): await process_frame
  await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png("res://docs/previews/link-"+names[kind]+".png")
  if "--animate" in OS.get_cmdline_user_args():
   for index in range(30):
    for effect in b.effects_layer.get_children():
     effect.age=float(index)/30.0
     effect.queue_redraw()
    for frame in range(2): await process_frame
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png(directory+"/frame-%03d.png" % (kind*30+index))
 b.queue_free()
 await process_frame
 await create_timer(0.2).timeout
 quit()
