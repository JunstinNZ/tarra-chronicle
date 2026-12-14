extends SceneTree
func _initialize(): run.call_deferred()
func run():
 var b=load("res://scenes/battle/battle.tscn").instantiate()
 b.progression_enabled=false
 b.resume_campaign=false
 b.stage_number=3
 b.start_wave=3
 root.add_child(b)
 await process_frame
 b.waves=b.waves.duplicate()
 b.waves[2]=b.waves[2].duplicate()
 var positions: Array=[Vector2i(1,3),Vector2i(2,3),Vector2i(3,3),Vector2i(1,4),Vector2i(2,4),Vector2i(3,4)]
 var names=["corners","left","right","split","surround"]
 for pattern in range(5):
  for unit in b.units:
   if not unit.enemy: unit.p=positions[unit.id]
  b.waves[2].random_spawn_patterns=1<<pattern
  b.rng.seed=2026
  b._spawn_wave()
  b._sync_views()
  for view in b._views.values(): view.position=view.target_position
  for frame in range(3): await process_frame
  await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png("res://docs/previews/formation-"+names[pattern]+".png")
 b.queue_free()
 await process_frame
 await create_timer(0.2).timeout
 quit()
