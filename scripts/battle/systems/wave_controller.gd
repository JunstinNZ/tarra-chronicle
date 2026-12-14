extends Node
const SPAWN_RULES = preload("res://scripts/battle/wave_spawn_rules.gd")
## Enemy level floor = median living party level minus this lead (authored wave level still wins).
const PARTY_LEVEL_LEAD: int = 2

# A battle-local system. Definitions are shared; mutable state belongs to this battle.
@onready var battle: Node2D = get_parent().get_parent()

func _spawn_wave():
	battle.encounter_director.clear_control()
	battle.units = battle.units.filter(func(u): return not u.enemy)
	battle.tutorial.prepare_wave()
	var data = battle.waves[battle.wave - 1]
	var pattern: int = SPAWN_RULES.choose(data.random_spawn_patterns,battle.rng)
	var variant: int = battle.rng.randi_range(0,7) if pattern>=0 else 0
	var allies: Array = battle.units.filter(func(unit): return unit.hp>0)
	var spawned_positions: Array = []
	for i in range(data.enemies.size()):
		var preferred: Vector2i = data.positions[i] if i < data.positions.size() else Vector2i.ZERO
		var definition = data.enemies[i]
		if pattern>=0: preferred = SPAWN_RULES.preferred(pattern,i,data.enemies.size(),battle.board.columns,battle.board.rows,definition.footprint,allies,variant)
		var p: Vector2i = _spawn_position(preferred, definition.footprint)
		if p == Vector2i(-1, -1):
			push_error("Wave %d enemy %d has no space for its footprint." % [battle.wave, i])
			continue
		var model = battle._from_definition(100 + i, definition, p, true)
		var level: int = maxi(definition.base_level,data.enemy_level)
		if battle.active_stage.scale_to_party:
			var levels: Array = []
			for ally in battle.units:
				if not ally.enemy and ally.hp>0: levels.append(int(ally.get("level",1)))
			levels.sort()
			# Allies may lead the floor by a few levels, so training is a real escape valve.
			if not levels.is_empty(): level = maxi(level,int(levels[floori(levels.size()*0.5)])-PARTY_LEVEL_LEAD)
		ProgressionRules.apply(model,level)
		model.max_hp = maxi(1,roundi(model.max_hp*data.hp_multiplier))
		model.atk = roundi(model.atk*data.offense_multiplier)
		model.matk = roundi(model.matk*data.offense_multiplier)
		if i < data.action_intervals.size() and data.action_intervals[i] > 0:
			model.action_interval = data.action_intervals[i]
			model.action_in = model.action_interval
		model.max_hp += data.bonus_hp
		model.hp = model.max_hp
		model.atk += data.bonus_attack
		battle.units.append(model)
		spawned_positions.append(p)
	battle.get_node("Audio").select_wave_music()
	battle.tutorial.on_wave_spawned()
	battle.get_node("BattleRewards").announce(battle.stage_number,battle.wave,battle.tutorial.active())
	battle.recorder.record("WAVE START", {"title": data.title,"formation":SPAWN_RULES.NAMES[pattern] if pattern>=0 else "Authored","positions":spawned_positions})
	battle.banner = data.title
	battle.message = "Pincer enemies. Allies in line join the chain."
	for unit in battle.units:
		if battle.encounter_director.handles(unit): battle.encounter_director.intent(unit)
		elif unit.enemy and BossRules.is_king(unit): battle.enemy_ai.king_intent(unit)
		elif battle.enemy_ai.is_teacher(unit): battle.enemy_ai.teacher_intent(unit)


func _spawn_position(preferred: Vector2i, footprint: int) -> Vector2i:
	# Keep allies in place. Relocate only arriving enemies whose preferred cell is occupied.
	if battle._free(preferred, footprint, -1):
		return preferred
	var best = Vector2i(-1, -1)
	var best_distance = 2147483647
	for y in range(battle.board.rows - footprint + 1):
		for x in range(battle.board.columns - footprint + 1):
			var candidate = Vector2i(x, y)
			var distance = absi(x - preferred.x) + absi(y - preferred.y)
			if distance < best_distance and battle._free(candidate, footprint, -1):
				best = candidate
				best_distance = distance
	return best


func _check_end():
	var allies = battle.units.filter(func(u): return not u.enemy)
	var enemies = battle.units.filter(func(u): return u.enemy)
	if allies.is_empty():
		battle.ended = true
		battle.banner = "DEFEAT"
		battle.message = "Use Undo Turn to try a different move."
		return true
	# A lone survivor cannot pincer, so the battle could never end; treat it as a defeat.
	# Clearing the last enemy on the same action still counts as a win (checked first).
	if allies.size()==1 and battle._party_setup.size()>=2 and not enemies.is_empty() and not battle.tutorial.active():
		battle.ended = true
		battle.banner = "DEFEAT"
		battle.message = "Only one ally remains. Use Undo Turn to try a different move."
		return true
	if enemies.is_empty():
		battle.encounter_director.clear_control()
		battle.progress.award_wave()
		if battle.wave == battle.waves.size():
			battle.ended = true
			battle.banner = battle.active_stage.victory_title
			battle.message = battle.active_stage.victory_message
		else:
			battle.wave += 1
			for u in allies:
				var before = u.hp
				u.hp = mini(u.max_hp, u.hp + battle.wave_healing)
				battle.recorder.record("WAVE RECOVERY", {"unit": u.name, "recovered": u.hp-before, "hp_before": before, "hp_after": u.hp})
			_spawn_wave()
		return true
	return false

