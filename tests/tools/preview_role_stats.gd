extends SceneTree
func _initialize(): run.call_deferred()
func run():
 root.get_node("LanguageSettings").set_language("ko",false)
 var b=load("res://scenes/battle/battle.tscn").instantiate()
 b.progression_enabled=false
 b.resume_campaign=false
 root.add_child(b)
 await process_frame
 for sample in [["kain",1],["guard",10]]:
  var model: Dictionary=b.units.filter(func(u): return not u.enemy and str(u.definition.unit_key)==sample[0])[0]
  ProgressionRules.apply(model,sample[1])
  b._sync_views()
  b._show_unit_details(model.id)
  for frame in range(3): await process_frame
  await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png("res://docs/previews/role-stats-%s-lv%d.png" % sample)
  b.unit_details.close()
 b.queue_free()
 await process_frame
 await create_timer(0.2).timeout
 quit()
