extends SceneTree
const RULES = preload("res://scripts/battle/wave_spawn_rules.gd")
var failures := 0
var checks := 0
func check(ok: bool,label: String):
 checks+=1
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
 b.set_process(false)
 var party: Array=b.units.filter(func(u): return not u.enemy).duplicate(true)
 var layouts: Array=[ [Vector2i(0,0),Vector2i(1,0),Vector2i(2,0),Vector2i(3,0),Vector2i(4,0),Vector2i(5,0)], [Vector2i(1,3),Vector2i(2,3),Vector2i(3,3),Vector2i(1,4),Vector2i(2,4),Vector2i(3,4)], [Vector2i(0,7),Vector2i(1,7),Vector2i(2,7),Vector2i(3,7),Vector2i(4,7),Vector2i(5,7)] ]
 for stage in b.campaign.stages:
  b.active_stage=stage
  var waves: Array[WaveDefinition]=[]
  for original in stage.waves: waves.append(original.duplicate())
  b.waves=waves
  for wave_index in range(waves.size()):
   b.wave=wave_index+1
   for pattern in range(5):
    waves[wave_index].random_spawn_patterns=1<<pattern
    for layout in layouts:
     b.units=party.duplicate(true)
     for index in range(party.size()): b.units[index].p=layout[index]
     var before: Array=b.units.map(func(u): return u.p)
     b.rng.seed=1234
     b._spawn_wave()
     var allies: Array=b.units.filter(func(u): return not u.enemy)
     var enemies: Array=b.units.filter(func(u): return u.enemy)
     check(allies.map(func(u): return u.p)==before,"Formation never relocates party")
     check(enemies.size()==waves[wave_index].enemies.size(),"Every authored enemy fits, including bosses/crowds")
     var occupied: Array=[]
     for unit in b.units:
      for y in range(unit.p.y,unit.p.y+unit.size):
       for x in range(unit.p.x,unit.p.x+unit.size):
        var cell:=Vector2i(x,y)
        check(x>=0 and y>=0 and x<b.board.columns and y<b.board.rows and cell not in b.board.blocked_cells,"All footprints remain inside usable board")
        check(cell not in occupied,"No allied/enemy or enemy/enemy footprint overlap")
        occupied.append(cell)
 var rng:=RandomNumberGenerator.new()
 var seen: Array=[]
 for seed_value in range(40):
  rng.seed=seed_value
  var selected: int=RULES.choose(31,rng)
  if selected not in seen: seen.append(selected)
 check(seen.size()==5,"Different seeds exercise all five patterns")
 rng.seed=88
 var state: int=rng.state
 var first: int=RULES.choose(31,rng)
 rng.state=state
 check(RULES.choose(31,rng)==first,"Restored battle RNG reproduces pattern")
 var original_state: int=rng.state
 check(RULES.choose(0,rng)==-1 and rng.state==original_state,"Authored mode consumes no random rolls")
 var upper: Array=party.duplicate(true)
 var lower: Array=party.duplicate(true)
 for index in range(party.size()):
  upper[index].p=layouts[0][index]
  lower[index].p=layouts[2][index]
 check(RULES.preferred(4,0,4,6,8,1,upper,0)!=RULES.preferred(4,0,4,6,8,1,lower,0),"Surround follows live allied location")
 b.wave=1
 b.waves[0].random_spawn_patterns=31
 var blocked: Array[Vector2i]=[Vector2i(0,0),Vector2i(1,1),Vector2i(5,0)]
 b.board.blocked_cells=blocked
 var snapshots: Array=[]
 for repeat_index in range(2):
  b.units=party.duplicate(true)
  for index in range(party.size()): b.units[index].p=layouts[1][index]
  b.rng.seed=91
  b._spawn_wave()
  var spawned: Array=b.units.filter(func(u): return u.enemy)
  snapshots.append(spawned.map(func(u): return u.p))
  for enemy in spawned:
   for y in range(enemy.p.y,enemy.p.y+enemy.size):
    for x in range(enemy.p.x,enemy.p.x+enemy.size): check(Vector2i(x,y) not in blocked,"Blocked cells trigger free-position fallback")
 check(snapshots[0]==snapshots[1],"Full real spawn and intent initialization repeat for equal seed and party")
 for wave in b.campaign.tutorial_stage.waves: check(wave.random_spawn_patterns==0,"Tutorial puzzle remains reproducible")
 b.queue_free()
 await process_frame
 await create_timer(0.2).timeout
 print("WAVE FORMATIONS: %d checks, %d failures" % [checks,failures])
 quit(1 if failures else 0)
