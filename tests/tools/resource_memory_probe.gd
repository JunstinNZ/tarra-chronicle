extends SceneTree
var held: Array = []
func _initialize(): run.call_deferred()
func run():
 var results: Array = []
 for path in ["res://data/campaigns/main_campaign.tres", "res://data/catalogs/game_content.tres", "res://scenes/battle/battle.tscn"]:
  var start := Time.get_ticks_usec()
  held.append(load(path))
  await process_frame
  await process_frame
  results.append({"path":path,"milliseconds":float(Time.get_ticks_usec()-start)/1000.0,"static_bytes":OS.get_static_memory_usage(),"texture_bytes":Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED),"resources":Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)})
 print(JSON.stringify(results))
 var args:=OS.get_cmdline_user_args()
 if not args.is_empty():
  var file:=FileAccess.open(args[0],FileAccess.WRITE)
  file.store_string(JSON.stringify(results,"\t"))
 held.clear()
 quit()
