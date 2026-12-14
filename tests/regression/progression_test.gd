extends SceneTree
var failures := 0
const SAVE_PATH="user://campaign_progress_v1.json"
func check(ok: bool,label: String):
	if not ok:
		failures+=1
		push_error(label)
func _initialize(): call_deferred("run")
func run():
	var existed := FileAccess.file_exists(SAVE_PATH)
	var original := FileAccess.get_file_as_bytes(SAVE_PATH) if existed else PackedByteArray()
	var scene=load("res://scenes/battle/battle.tscn")
	var game=scene.instantiate()
	game.progression_enabled=false
	root.add_child(game)
	await process_frame
	game.progression_enabled=true
	game.progress.unit_xp.clear()
	var ally: Dictionary=game.units[game._by_id(0)]
	var enemy: Dictionary=game.units.filter(func(u):return u.enemy)[0]
	var definition: UnitDefinition=ally.definition
	var source_hp: int=definition.max_hp
	game.snapshot={"test":true}
	game._hurt(enemy.id,99999)
	var earned: int=game.progress.unit_xp[str(definition.unit_key)]
	check(earned==enemy.definition.xp_reward and game.snapshot.is_empty(),"Kill XP commits immediately and blocks pre-reward Undo")
	game.progress.award_enemy(enemy)
	check(game.progress.unit_xp[str(definition.unit_key)]==earned,"Same enemy cannot pay twice")
	game.progress.award(300,"fixture_level_up")
	check(ally.level==4 and ally.max_hp>source_hp and definition.max_hp==source_hp,"Level growth is permanent data but runtime stats stay separate")
	ally.hp=0
	game.progress.award(300,"fixture_ko")
	check(ally.hp==0,"XP does not accidentally revive a defeated ally")
	game._restart(false)
	check(game.units[game._by_id(0)].level>=4,"Retry retains earned XP and levels")
	var data=JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
	check(data.version==1 and data.unit_xp[str(definition.unit_key)]>=600,"Versioned save is committed across multiple rewards")
	var other=scene.instantiate()
	root.add_child(other)
	await process_frame
	check(other.units[other._by_id(0)].level==game.units[game._by_id(0)].level,"New battle loads saved growth")
	other.queue_free()
	game.queue_free()
	await process_frame
	await create_timer(0.25).timeout
	if existed:
		var file=FileAccess.open(SAVE_PATH,FileAccess.WRITE)
		file.store_buffer(original)
		file.close()
	else: DirAccess.remove_absolute(SAVE_PATH)
	print("LEVELS / XP / RETRY / SAVE / REWARD SAFETY: %d failures" % failures)
	quit(1 if failures else 0)
