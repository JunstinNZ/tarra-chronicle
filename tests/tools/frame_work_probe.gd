extends SceneTree
func _initialize(): run.call_deferred()
func measure(action: Callable) -> float:
 var start := Time.get_ticks_usec()
 for i in range(1000): action.call()
 return float(Time.get_ticks_usec()-start)/1000.0/1000.0
func run():
 var b=load("res://scenes/battle/battle.tscn").instantiate()
 b.progression_enabled=false
 b.resume_campaign=false
 root.add_child(b)
 await process_frame
 b.set_process(false)
 b.active_stage=b.campaign.find_stage(5)
 b.waves=b.active_stage.waves.duplicate()
 b.start_wave=4
 b._restart(false)
 await process_frame
 var result={"units":b.units.size(),"idle_preview_ms":measure(func(): b.range_preview._process(0.016)),"board_ms":measure(func(): b.board._process(0.016)),"controller_ms":measure(func(): b._process(0.0))}
 b.dragging=true
 b.selected=b.units[0].id
 result.drag_preview_ms=measure(func(): b.range_preview._process(0.016))
 print(JSON.stringify(result))
 var args=OS.get_cmdline_user_args()
 if args.size()>0:
  var f=FileAccess.open(args[0],FileAccess.WRITE)
  f.store_string(JSON.stringify(result,"\t"))
 b.queue_free()
 await process_frame
 quit()
