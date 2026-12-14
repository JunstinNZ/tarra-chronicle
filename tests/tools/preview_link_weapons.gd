extends SceneTree
func _initialize(): run.call_deferred()
func run():
 var b=load("res://scenes/battle/battle.tscn").instantiate()
 b.progression_enabled=false
 b.resume_campaign=false
 root.add_child(b)
 await process_frame
 var origin:=Vector2i(2,3)
 var names=["sword","axe","bow"]
 var directory="res://.godot/validation/link-weapon-frames"
 DirAccess.make_dir_recursive_absolute(directory)
 for kind in range(3):
  b.effects_layer.clear()
  await process_frame
  var skill: SkillDefinition=load("res://data/skills/role_links/"+names[kind]+"_1.tres")
  var cells=CombatRules.area_cells(origin,skill.area_pattern,skill.area_reach,false)
  b.effects_layer.show_link_weapon(cells,b.board.cell_size,skill.weapon,origin,[origin])
  for effect in b.effects_layer.get_children():
   effect.set_process(false)
   effect.age=0.2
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
