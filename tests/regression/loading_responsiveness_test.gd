extends SceneTree
var failures:=0
func check(ok:bool,label:String):
 if not ok:
  failures+=1
  push_error(label)
func _initialize(): run.call_deferred()
func run():
 var session=root.get_node("GameSession")
 var file:=FileAccess.open(session.SAVE_PATH,FileAccess.WRITE)
 file.store_string(JSON.stringify({"version":1,"tutorial_completed":true,"unit_xp":{},"cleared":[]}))
 file.close()
 session.to_title()
 await process_frame
 await process_frame
 var samples:Array=[]
 var packed_id:=0
 for attempt in range(2):
  var start:=Time.get_ticks_usec()
  session.continue_game()
  var returned_ms:=float(Time.get_ticks_usec()-start)/1000.0
  check(session.loading and session._loading_overlay.visible,"Continue displays loading feedback immediately")
  var panel:Control=session._loading_overlay.get_node("Screen/Center/Panel")
  check(panel.custom_minimum_size.x>=500,"Loading panel keeps a readable phone width")
  session.launch(5)
  var frames:=0
  var maximum_frame_ms:=0.0
  var previous:=Time.get_ticks_usec()
  while session.loading and Time.get_ticks_usec()-start<30000000:
   await process_frame
   var now:=Time.get_ticks_usec()
   maximum_frame_ms=maxf(maximum_frame_ms,float(now-previous)/1000.0)
   previous=now
   frames+=1
  check(not session.loading,"Loading completes")
  check(current_scene!=null and current_scene.name=="CampScreen" and session.hub_stage==1,"Repeated click cannot replace the pending resume camp")
  check(not session._loading_overlay.visible,"Loading overlay dismisses after ready")
  current_scene._depart()
  while session.loading: await process_frame
  check(current_scene.get("stage_number")==1,"Camp departure enters the prepared stage")
  if attempt==0: packed_id=session._battle_scene.get_instance_id()
  else: check(session._battle_scene.get_instance_id()==packed_id,"Warm entry reuses the loaded battle resource")
  samples.append({"attempt":attempt,"callback_ms":returned_ms,"elapsed_ms":float(Time.get_ticks_usec()-start)/1000.0,"frames_processed":frames,"maximum_frame_ms":maximum_frame_ms})
  session.to_title()
  await process_frame
  await process_frame
 var report:=FileAccess.open("res://docs/simulation/continue_loading_after.json",FileAccess.WRITE)
 report.store_string(JSON.stringify({"samples":samples,"method":"desktop headless actual Continue flow, cold then warm; not Android timing"},"\t"))
 print(JSON.stringify(samples))
 print("CONTINUE LOADING / RESPONSIVENESS / CACHED REENTRY: %d failures" % failures)
 quit(1 if failures else 0)
