extends SceneTree
func _initialize(): run.call_deferred()
func run():
 var start:=Time.get_ticks_usec()
 var campaign=load("res://data/campaigns/main_campaign.tres")
 var campaign_ms:=float(Time.get_ticks_usec()-start)/1000.0
 start=Time.get_ticks_usec()
 var packed=load("res://scenes/battle/battle.tscn")
 var scene_ms:=float(Time.get_ticks_usec()-start)/1000.0
 start=Time.get_ticks_usec()
 var b=packed.instantiate()
 b.progression_enabled=false
 b.resume_campaign=false
 var instance_ms:=float(Time.get_ticks_usec()-start)/1000.0
 start=Time.get_ticks_usec()
 root.add_child(b)
 var ready_ms:=float(Time.get_ticks_usec()-start)/1000.0
 print(JSON.stringify({"campaign_load_ms":campaign_ms,"battle_scene_load_ms":scene_ms,"instantiate_ms":instance_ms,"ready_ms":ready_ms,"stages":campaign.stages.size()}))
 b.queue_free()
 await process_frame
 quit()
