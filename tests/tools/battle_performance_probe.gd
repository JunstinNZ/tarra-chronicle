extends SceneTree
func _initialize(): run.call_deferred()
func timed(action: Callable, count: int) -> float:
 var start:=Time.get_ticks_usec()
 for i in range(count): action.call()
 return float(Time.get_ticks_usec()-start)/count/1000.0
func run():
 var output:="res://docs/simulation/performance_before.json"
 for arg in OS.get_cmdline_user_args():
  if arg.begins_with("--output="): output=arg.get_slice("=",1)
 var b=load("res://scenes/battle/battle.tscn").instantiate()
 b.progression_enabled=false
 b.resume_campaign=false
 root.add_child(b)
 await process_frame
 b.set_process(false)
 var rows:Array=[]
 for cycle in range(3):
  for entry in [[1,1],[1,5],[3,3],[4,3],[5,4],[5,5],[1,1]]:
   b.active_stage=b.campaign.find_stage(entry[0])
   b.stage_number=entry[0]
   b.waves=b.active_stage.waves.duplicate()
   b.start_wave=entry[1]
   var start:=Time.get_ticks_usec()
   b._restart(false)
   var transition_ms:=float(Time.get_ticks_usec()-start)/1000.0
   await process_frame
   await process_frame
   var row:Dictionary={"cycle":cycle,"stage":entry[0],"wave":entry[1],"units":b.units.size(),"sync_ms":timed(b._sync_views,200),"controller_ms":timed(func():b._process(0.0),200),"transition_ms":transition_ms,"nodes":int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)),"resources":int(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)),"objects":int(Performance.get_monitor(Performance.OBJECT_COUNT))}
   rows.append(row)
   print(JSON.stringify(row))
 var file:=FileAccess.open(output,FileAccess.WRITE)
 file.store_string(JSON.stringify({"method":"isolated desktop headless CPU microbenchmark; 200 sync/controller calls per row; not Android frame rate","rows":rows},"\t"))
 b.queue_free()
 await process_frame
 quit()
