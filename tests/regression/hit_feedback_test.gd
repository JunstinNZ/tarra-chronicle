extends SceneTree
var failures := 0
func check(ok: bool, message: String):
 if not ok: failures+=1; push_error(message)
func _initialize(): run.call_deferred()
func run():
 var b=load("res://scenes/battle/battle.tscn").instantiate()
 b.progression_enabled=false
 b.resume_campaign=false
 root.add_child(b)
 await process_frame
 var target=b.units[0]
 var before: int=target.hp
 var cell: Vector2i=target.p
 b._hurt(target.id,12,b.GOLD,{"source_id":b.units[1].id,"sound":&"sword_slash"})
 var effect=b.effects_layer.get_child(b.effects_layer.get_child_count()-1)
 check(target.hp==before-12,"Feedback does not modify damage amount")
 check(effect.impact_style==&"sword_slash","Actual damage chooses the weapon impact")
 check(effect.get_node("DamageNumber").get_theme_font("font").resource_path.ends_with("damage_font.tres"),"Real damage numbers use the impact font")
 check(effect.get_node("DamageNumber").text=="12","Actual damage label is exact")
 var view=b._views[target.id]
 view._process(0.02)
 check(view.get_node("Visuals").position.length()>0,"Hit has a local card recoil")
 var material=view.get_node("Visuals/Portrait").material
 check(float(material.get_shader_parameter("hit_flash"))>0,"Hit has a local portrait flash")
 b.get_node("PauseMenu").open()
 var age: float=effect.age
 var reaction: float=view._hit_remaining
 await create_timer(0.08).timeout
 check(effect.age==age and view._hit_remaining==reaction,"Pause freezes numbers and local recoil")
 b.get_node("PauseMenu").close()
 view._process(0.5)
 check(view.get_node("Visuals").position==Vector2.ZERO,"Recoil returns to its exact origin")
 check(float(material.get_shader_parameter("hit_flash"))==0,"Local flash clears completely")
 check(target.p==cell,"Hit never displaces the gameplay unit")
 for style in [&"sword_slash",&"axe_impact",&"arrow_release",&"fire_burst",&"water_pulse",&"lightning_crack",&"holy_heal"]:
  b.effects_layer.spawn({"kind":"hit","p":Vector2(100,100),"color":b.GOLD,"text":"1234","impact_style":style})
  var hit=b.effects_layer.get_child(b.effects_layer.get_child_count()-1)
  hit._process(0.05)
  check(hit.get_node("DamageNumber").scale.x>0.9,"Number has a bounded pop and settle")
  var randomizer: AudioStreamRandomizer=b.get_node("Audio/Effects/"+String(style)).stream
  check(randomizer.streams_count==3,"Every impact type has three editable variants")
  for i in range(3):
   check(randomizer.get_stream(i).get_length()>0.12 and randomizer.get_stream(i).get_length()<0.6,"Short impact sample duration stays bounded")
 b.effects_layer.spawn({"kind":"heal","p":Vector2.ZERO,"color":b.GOLD,"text":"공포","font_size":22})
 var notice=b.effects_layer.get_child(b.effects_layer.get_child_count()-1)
 check(not notice.numeric and notice.get_node("DamageNumber").get_theme_font("font").resource_path.ends_with("body_font.tres"),"Korean status notices retain the readable body font")
 check(AudioServer.get_bus_effect_count(0)>0 and AudioServer.get_bus_effect(0,0) is AudioEffectHardLimiter,"Overlapping sounds have a Master peak limiter")
 b.effects_layer.clear()
 b.queue_free()
 await process_frame
 print("HIT FEEDBACK / FONT / RECOIL / VARIANTS / PAUSE: %d failures" % failures)
 quit(1 if failures else 0)
