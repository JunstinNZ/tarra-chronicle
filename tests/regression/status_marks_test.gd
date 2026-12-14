extends SceneTree
const RULES = preload("res://scripts/units/status_mark_rules.gd")
var failures := 0
func check(ok: bool,label: String):
 if not ok:
  failures+=1
  push_error(label)
func _initialize(): run.call_deferred()
func run():
 var b=load("res://scenes/battle/battle.tscn").instantiate()
 b.progression_enabled=false
 b.resume_campaign=false
 root.add_child(b)
 await process_frame
 var model: Dictionary=b.units[0].duplicate(true)
 var view=b._views[model.id]
 var marks=view.get_node("Visuals/StatusMarks")
 var skills=[load("res://data/skills/role_links/sword_2.tres"),load("res://data/skills/role_links/mage_2.tres")]
 var buffs=RULES.pincer_buffs([{"caster":0,"skill":skills[0]},{"caster":0,"skill":skills[0]},{"caster":1,"skill":skills[1]}])
 check(buffs[0]==["physical_up"] and buffs[1]==["magical_up"],"Physical and magical holder-only buffs remain distinct and deduplicated")
 model["burn_turns"]=1
 model["stun_turns"]=1
 model["fear_turns"]=1
 model["dominated"]=true
 model["control_immunity"]=2
 model["poison_turns"]=2
 model["regeneration"]=[{"remaining":12,"ticks":3},{"remaining":6,"ticks":2}]
 var saved=model.duplicate(true)
 view.sync(model,false,b.board.cell_size,["physical_up","physical_up","magical_up"])
 check(marks.marks.size()==9,"Nine distinct types; multiple recovery pools and repeated buffs do not duplicate icons")
 check(model==saved,"Status presentation does not mutate combat state")
 check(marks.current_mark()=="physical_up","Stable initial order")
 marks.set_process(false)
 marks.age=marks.cycle_seconds-0.01
 marks._process(0.02)
 check(marks.current_mark()=="magical_up","One slot alternates to the next condition")
 check(marks.pulse_opacity()>=marks.minimum_opacity and marks.pulse_opacity()<=1.0,"Blink remains visible at changeover")
 var previous: float=marks.age
 view.sync(model,false,b.board.cell_size,["physical_up","magical_up"])
 check(marks.age==previous,"Repeated frame sync never restarts the cycle")
 view.sync(model,false,b.board.cell_size)
 check("physical_up" not in marks.marks and "magical_up" not in marks.marks and "regeneration" in marks.marks,"Pincer-only buffs disappear without clearing lasting recovery")
 check(marks.position.y+marks.mark_size*marks.scale.y<view.get_node("Visuals/HealthBar").position.y,"Mark sits above HP bar")
 marks.set_process(true)
 paused=true
 var frozen: float=marks.age
 await create_timer(0.06).timeout
 check(marks.age==frozen,"Pause freezes both blink and rotation")
 paused=false
 model.hp=0
 view.sync(model,false,b.board.cell_size)
 check(not marks.visible and marks.marks.is_empty(),"Dead unit clears marks")
 model.hp=model.max_hp
 for key in ["burn_turns","stun_turns","fear_turns","control_immunity","poison_turns"]: model[key]=0
 model.dominated=false
 model.regeneration=[{"remaining":0,"ticks":1},{"remaining":4,"ticks":0}]
 view.sync(model,false,b.board.cell_size)
 check(not marks.visible,"Expired statuses and exhausted pools do not leave marks")
 b._pincer_status_buffs={0:["physical_up"]}
 b._restart(false)
 check(b._pincer_status_buffs.is_empty(),"Restart clears ephemeral attack bonus presentation")
 b.queue_free()
 await process_frame
 await create_timer(0.2).timeout
 print("STATUS MARKS: %d failures" % failures)
 quit(1 if failures else 0)
