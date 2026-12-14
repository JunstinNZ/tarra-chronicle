extends SceneTree
func _initialize(): run.call_deferred()
func run():
 var b=load("res://scenes/battle/battle.tscn").instantiate()
 b.progression_enabled=false
 b.resume_campaign=false
 root.add_child(b)
 await process_frame
 # Synthetic simultaneous conditions exercise presentation only, not a real fight.
 b.units[0]["burn_turns"]=2
 b.units[0]["poison_turns"]=2
 b.units[0]["regeneration"]=[{"remaining":20,"ticks":3}]
 b.units[1]["stun_turns"]=1
 b.units[2]["control_immunity"]=2
 b.units[3]["fear_turns"]=1
 b._pincer_status_buffs={b.units[4].id:["physical_up"],b.units[5].id:["magical_up"]}
 b._sync_views()
 b.set_process(false)
 var directory="res://.godot/validation/status-mark-frames"
 DirAccess.make_dir_recursive_absolute(directory)
 for view in b._views.values(): view.get_node("Visuals/StatusMarks").set_process(false)
 for frame in range(3): await process_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("res://docs/previews/status-marks-live.png")
 if "--animate" in OS.get_cmdline_user_args():
  for index in range(102):
   for view in b._views.values():
    var marks=view.get_node("Visuals/StatusMarks")
    marks.age=float(index)/30.0
    marks.queue_redraw()
   for frame in range(2): await process_frame
   await RenderingServer.frame_post_draw
   root.get_texture().get_image().save_png(directory+"/frame-%03d.png" % index)
 b.queue_free()
 await process_frame
 await create_timer(0.2).timeout
 quit()
