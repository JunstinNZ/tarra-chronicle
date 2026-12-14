extends Node

# A battle-local system. Definitions are shared; mutable state belongs to this battle.
@onready var battle: Node2D = get_parent().get_parent()

func _reachable(u):
	var paths = {u.p: []}
	var queue: Array = [u.p]
	var cursor = 0
	while cursor < queue.size():
		var p: Vector2i = queue[cursor]
		cursor += 1
		for d in battle.DIRS:
			var n = p + d
			if not paths.has(n) and battle._free(n, u.size, u.id):
				paths[n] = paths[p] + [n]
				queue.append(n)
	return paths


func _ai_score(u, p):
	var old: Vector2i = u.p
	u.p = p
	var score = -1000.0
	var pressure = 0.0
	var in_range = [] if BasicAttackRules.is_boss(u) else BasicAttackRules.targets(battle.units, u, battle.board.columns, battle.board.rows)
	for target_id in in_range:
		var target = battle.units[battle._by_id(target_id)]
		if BasicAttackRules.healing(u):
			pressure += minf(u.matk, target.max_hp - target.hp)
		else:
			pressure += 18.0 + (30.0 if target.hp <= u.atk else 0.0)
	for ally in battle.units:
		if ally.enemy or ally.hp <= 0:
			continue
		var distance = absi(ally.p.x - p.x) + absi(ally.p.y - p.y)
		score = maxf(score, -distance * 2.0)
		if BasicAttackRules.is_boss(u) and distance == 1:
			pressure += 18.0 + (30.0 if ally.hp <= u.atk else 0.0)
	u.p = old
	return score + pressure


func _enemy_turn_legacy():
	battle.recorder.record("ENEMY PHASE")
	var ids = battle.units.filter(func(u): return u.enemy).map(func(u): return u.id)
	for id in ids:
		var i = battle._by_id(id)
		if i < 0:
			continue
		var u = battle.units[i]
		if battle.encounter_director.handles(u):
			await battle.encounter_director.enemy_turn(u)
			continue
		if BossRules.is_king(u):
			await _king_turn(u)
			continue
		if is_teacher(u):
			await _teacher_turn(u)
			continue
		u["action_in"] = maxi(0,int(u.get("action_in",1))-1)
		battle.recorder.record("COUNTDOWN", {"unit": u.name, "id": u.id, "remaining": u.action_in})
		if u.action_in > 0: continue
		battle.recorder.record("ENEMY ACT", {"unit": u.name, "id": u.id})
		# Boss attacks the advertised cells BEFORE moving to keep telegraphs honest.
		if u.size == 2:
			var danger = _boss_cells(u)
			battle.range_preview.begin_boss(danger)
			battle.message = u.name + " · " + _boss_pattern(u)
			for p in danger:
				battle.effects_layer.spawn({"kind": "fire", "p": battle._center(p), "life": 0.9, "max": 0.9, "color": battle.RED})
			for ally in battle.units.duplicate():
				if not ally.enemy and ally.p in danger:
					var multiplier = CombatRules.affinity(u, ally, true)
					var raw = u.atk + (12 if u.hp <= u.max_hp / 2 else 0)
					battle._hurt(ally.id, roundi(raw * multiplier), battle.RED, {"caster": u.name, "sound": battle.get_node("Audio").effect_for(u), "action": _boss_pattern(u), "ATK": u.atk, "affinity": multiplier, "formula": "fixed base damage times elemental affinity"})
			await battle.wait_for_battle(0.8)
			battle.range_preview.clear_action()
			battle._clean()
		var paths = _reachable(u)
		var best: Vector2i = u.p
		var best_score = _ai_score(u, best)
		for p in paths:
			var score = _ai_score(u, p) - paths[p].size() * 0.015
			if score > best_score:
				best = p
				best_score = score
		for p in paths[best]:
			u.p = p
			await battle.wait_for_battle(0.065)
		if not BasicAttackRules.is_boss(u):
			await battle._perform_basic(u)
			# Legacy movement still shares the authored on-hit status rules.
			for target_id in BasicAttackRules.targets(battle.units,u,battle.board.columns,battle.board.rows):
				var target_index: int = battle._by_id(target_id)
				if target_index>=0: _apply_hit_statuses(u,battle.units[target_index])
		u["action_in"] = maxi(1,int(u.get("action_interval",1)))
	battle._clean()

func _boss_pattern(u):
	if battle.encounter_director.handles(u): return battle.encounter_director.intent(u).label
	if BossRules.is_king(u): return king_intent(u).label
	if battle.advanced_ai_enabled: return BossRules.plan(u,battle.board.columns,battle.board.rows).label
	if u.hp <= u.max_hp / 2 and battle.turn % 3 == 0:
		return "Meteor · Entire Board"
	return "Flame · 2 Columns" if battle.turn % 2 else "Flame · 2 Rows"


func _boss_cells(u):
	if battle.encounter_director.handles(u): return battle.encounter_director.intent(u).cells
	if BossRules.is_king(u): return king_intent(u).cells
	if battle.advanced_ai_enabled: return BossRules.plan(u,battle.board.columns,battle.board.rows).cells
	var cells: Array = []
	for y in range(battle.board.rows):
		for x in range(battle.board.columns):
			if (u.hp <= u.max_hp / 2 and battle.turn % 3 == 0) or (battle.turn % 2 == 1 and x >= u.p.x and x < u.p.x + 2) or (battle.turn % 2 == 0 and y >= u.p.y and y < u.p.y + 2):
				cells.append(Vector2i(x, y))
	return cells

func _smart_score(u: Dictionary, p: Vector2i) -> float:
	var old: Vector2i = u.p
	u.p = p
	var score := 0.0
	var nearest := 100
	for ally in battle.units:
		if ally.enemy or ally.hp<=0: continue
		nearest = mini(nearest,absi(ally.p.x-p.x)+absi(ally.p.y-p.y))
	if u.definition.is_boss:
		for ally in battle.units:
			if not ally.enemy and ally.p in _boss_cells(u): score += 14.0
	else:
		for id in BasicAttackRules.targets(battle.units,u,battle.board.columns,battle.board.rows):
			var target = battle.units[battle._by_id(id)]
			if BasicAttackRules.healing(u): score += minf(u.matk,target.max_hp-target.hp)*1.6
			else:
				var expected := CombatRules.damage(u,target,1.0,BasicAttackRules.magical(u),1.0,BasicAttackRules.profile(u))
				score += expected + (35.0 if expected>=target.hp else 0.0) + (8.0 if BasicAttackRules.role(target)==UnitDefinition.Role.HOLY else 0.0)
	# Prefer attack positions that do not hand the player a free pincer.
	for direction in [Vector2i.RIGHT,Vector2i.DOWN]:
		var a: int = battle._at(p-direction)
		var b: int = battle._at(p+direction*u.size)
		if a>=0 and b>=0 and not battle.units[a].enemy and not battle.units[b].enemy: score -= 28.0
	if u.definition.tactic in [UnitDefinition.Tactic.RANGED,UnitDefinition.Tactic.HEALER] and nearest<2: score -= 16.0
	if u.definition.tactic==UnitDefinition.Tactic.HEALER:
		for friend in battle.units:
			if friend.enemy and friend.id!=u.id: score -= (absi(friend.p.x-p.x)+absi(friend.p.y-p.y))*0.1
	u.p = old
	return score-nearest*1.6

func _move_smart(u: Dictionary):
	var paths: Dictionary = _reachable(u)
	var best: Vector2i = u.p
	var best_score := _smart_score(u,best)
	for p in paths:
		if paths[p].size()>u.definition.move_steps: continue
		var score: float = _smart_score(u,p)-paths[p].size()*0.3
		if score>best_score:
			best=p
			best_score=score
	for p in paths[best]:
		u.p=p
		await battle.wait_for_battle(0.065)

func push_target(target: Dictionary, source: Dictionary, distance: int):
	var delta: Vector2 = Vector2(target.p)+Vector2.ONE*target.size*0.5-(Vector2(source.p)+Vector2.ONE*source.size*0.5)
	var direction := Vector2i(signi(int(delta.x)),0) if absf(delta.x)>=absf(delta.y) else Vector2i(0,signi(int(delta.y)))
	if direction==Vector2i.ZERO: direction=Vector2i.DOWN
	for step in range(distance):
		var destination: Vector2i = target.p+direction
		if not battle._free(destination,target.size,target.id): break
		target.p=destination
		await battle.wait_for_battle(0.10)

func apply_poison(target: Dictionary, turns: int, ratio: float):
	target["poison_turns"] = maxi(target.get("poison_turns",0),turns)
	target["poison_damage"] = maxi(target.get("poison_damage",0),maxi(1,roundi(target.max_hp*ratio)))

func _apply_hit_statuses(source: Dictionary, target: Dictionary):
	for status in StatusRules.apply_on_hit(source,target,battle.rng):
		battle.recorder.record("STATUS APPLY",{"caster":source.name,"target":target.name,"status":status})
		battle.effects_layer.spawn({"kind":"heal","p":battle._center(target.p,target.size),"max":0.8,"color":Color("ffbd77"),"text":battle.tr(status)})

func is_teacher(unit: Dictionary) -> bool:
	return unit.get("definition") != null and not unit.definition.is_boss and unit.enemy and unit.definition.enemy_technique!=UnitDefinition.EnemyTechnique.BASIC

func is_charge(unit: Dictionary) -> bool:
	return unit.definition.boss_style==UnitDefinition.BossStyle.SLIME_KING if unit.definition.is_boss else unit.definition.enemy_technique==UnitDefinition.EnemyTechnique.CHARGE

func king_intent(unit: Dictionary) -> Dictionary:
	if unit.get("boss_acting",false) and unit.has("boss_intent"): return unit.boss_intent
	var phase: int = int(unit.get("boss_step",0))+1
	var intent: Dictionary = unit.get("boss_intent",{})
	if intent.get("phase",0)!=phase:
		intent = {"phase":phase,"push":0,"poison":0,"cells":[],"physical":[],"magic":[]}
		if is_charge(unit):
			var choices: Array = []
			for direction in battle.DIRS:
				var capacity := 0
				for distance in range(1,unit.definition.charge_max_distance+1):
					if battle._inside(unit.p+direction*distance,unit.size): capacity=distance
				if capacity>=unit.definition.charge_min_distance: choices.append({"direction":direction,"capacity":capacity})
			intent["direction"] = Vector2i.ZERO
			intent["distance"] = 0
			if not choices.is_empty():
				var chosen: Dictionary = choices[battle.rng.randi_range(0,choices.size()-1)]
				intent.direction = chosen.direction
				intent.distance = battle.rng.randi_range(unit.definition.charge_min_distance,chosen.capacity)
			intent["label"] = "Royal Charge" if unit.definition.is_boss else "Short Charge"
		else:
			intent["label"] = "Royal Fireburst"
			intent["target_id"] = -1
	# Only the choice is cached: a marked ally's current position determines its blast.
	if is_charge(unit):
		intent.cells = BossRules.charge_cells(unit.p,unit.size,intent.direction,intent.distance,battle.board.columns,battle.board.rows)
	else:
		var index: int = battle._by_id(intent.target_id)
		if index<0 or battle.units[index].hp<=0:
			var living: Array = battle.units.filter(func(u): return not u.enemy and u.hp>0)
			if not living.is_empty(): intent.target_id = living[battle.rng.randi_range(0,living.size()-1)].id
			index = battle._by_id(intent.target_id)
		intent.magic = []
		if index>=0:
			for cell in CombatRules.area_cells(battle.units[index].p,SkillDefinition.AreaPattern.SQUARE,1,true):
				if battle._inside(cell): intent.magic.append(cell)
		intent.physical = []
		if unit.definition.is_boss and phase%unit.definition.physical_interval==0:
			var strike: int = int(phase / float(unit.definition.physical_interval))-1
			for y in range(battle.board.rows):
				for x in range(battle.board.columns):
					if (strike%2==0 and x>=unit.p.x and x<unit.p.x+unit.size) or (strike%2==1 and y>=unit.p.y and y<unit.p.y+unit.size): intent.physical.append(Vector2i(x,y))
		intent.cells = intent.magic.duplicate()
		for cell in intent.physical:
			if cell not in intent.cells: intent.cells.append(cell)
		intent.label = ("Royal Cleave + Royal Fireburst" if not intent.physical.is_empty() else "Royal Fireburst") if unit.definition.is_boss else "Marked Fireburst"
	unit["boss_intent"] = intent
	return intent

func _king_hit(unit: Dictionary, target: Dictionary, magical: bool, action: String):
	var amount: int = CombatRules.damage(unit,target,1.0,magical,1.0)
	battle._hurt(target.id,amount,battle.RED,{"caster":unit.name,"action":action,"magic":magical,"sound":&"fire_burst" if magical else &"axe_impact"})
	battle.combat_log.append({"kind":"boss_magic" if magical else "boss_physical","caster":unit.id,"target":target.id,"amount":amount,"action":action})

func _charge_step(unit: Dictionary, direction: Vector2i) -> Array:
	var previous: Vector2i = unit.p
	var destination: Vector2i = previous+direction
	if not battle._inside(destination,unit.size): return []
	var footprint := Rect2i(destination,Vector2i.ONE*unit.size)
	for cell in battle.board.blocked_cells:
		if footprint.has_point(cell): return []
	var contacts: Array = battle.units.filter(func(u): return u.id!=unit.id and u.hp>0 and footprint.intersects(Rect2i(u.p,Vector2i.ONE*u.size)))
	var originals: Dictionary = {}
	# Reserve the next boss footprint while finding truly empty relocation cells.
	unit.p = destination
	for target in contacts:
		originals[target.id] = target.p
		var best := Vector2i(-1,-1)
		var best_score := 100000.0
		for y in range(battle.board.rows):
			for x in range(battle.board.columns):
				var cell := Vector2i(x,y)
				if not battle._free(cell,target.size,target.id): continue
				var score: float = absi(cell.x-target.p.x)+absi(cell.y-target.p.y)
				if cell==target.p+direction: score-=0.25
				if score<best_score:
					best = cell
					best_score = score
		if best==Vector2i(-1,-1):
			# Roll back the entire step if a completely full board prevents displacement.
			unit.p = previous
			for moved in contacts:
				if originals.has(moved.id): moved.p = originals[moved.id]
			return []
		target.p = best
	return contacts

func _royal_charge(unit: Dictionary, intent: Dictionary):
	var hit_ids: Array[int] = []
	for step in range(intent.distance):
		var before: Vector2i = unit.p
		var contacts: Array = _charge_step(unit,intent.direction)
		if unit.p==before: break
		for target in contacts:
			if target.enemy or target.id in hit_ids: continue
			hit_ids.append(target.id)
			_king_hit(unit,target,false,str(intent.label))
			if target.hp>0 and battle.rng.randf()*100.0<unit.definition.charge_stun_chance: StatusRules.force_stun(target,1)
		battle._clean()
		await battle.wait_for_battle(0.18)

func _king_summons(unit: Dictionary):
	var definition: UnitDefinition = unit.definition
	if definition.summon_interval<=0 or int(unit.boss_step)%definition.summon_interval!=0: return
	for group in range(definition.summon_groups.size()):
		for n in range(definition.summon_group_counts[group]):
			if battle.units.filter(func(u): return u.enemy and u.hp>0).size()>=mini(battle.SUMMON_ENEMY_LIMIT,definition.summon_cap): return
			var data: UnitDefinition = definition.summon_groups[group]
			var cells: Array[Vector2i] = []
			for y in range(battle.board.rows):
				for x in range(battle.board.columns):
					if battle._free(Vector2i(x,y),data.footprint,-1): cells.append(Vector2i(x,y))
			if cells.is_empty(): return
			var p: Vector2i = cells[battle.rng.randi_range(0,cells.size()-1)]
			var model: Dictionary = battle._from_definition(battle.next_summon_id,data,p,true)
			battle.next_summon_id += 1
			ProgressionRules.apply(model,maxi(1,unit.get("level",1)-1))
			model.action_in = 2
			model["summoned"] = true
			battle.units.append(model)
			battle.effects_layer.spawn({"kind":"heal","p":battle._center(p),"max":0.6,"color":Color("8acbd2"),"text":battle.tr("Summon")})

func _king_turn(unit: Dictionary):
	var intent: Dictionary = king_intent(unit)
	unit["boss_acting"] = true
	battle.range_preview.begin_boss(intent.cells)
	battle.message = battle.tr(intent.label)
	if battle.cutins_enabled: await battle.cutin.play_unit(unit.definition,0,intent.label)
	await battle.wait_for_battle(battle.attack_warning_time)
	if is_charge(unit):
		await _royal_charge(unit,intent)
	else:
		# Magic goes first, so its marked living target cannot die to this phase's cleave.
		for target in battle.units.duplicate():
			if target.enemy or target.hp<=0 or target.p not in intent.magic: continue
			_king_hit(unit,target,true,"Royal Fireburst")
			StatusRules.force_burn(target,1,unit.definition.burn_ratio)
		await battle.wait_for_battle(0.3)
		for target in battle.units.duplicate():
			if target.enemy or target.hp<=0 or target.p not in intent.physical: continue
			_king_hit(unit,target,false,"Royal Cleave")
			StatusRules.force_stun(target,1)
	unit["boss_step"] = int(unit.get("boss_step",0))+1
	unit.action_in = 1
	_king_summons(unit)
	battle._clean()
	await battle.wait_for_battle(0.3)
	battle.range_preview.clear_action()
	unit["boss_acting"] = false
	unit.erase("boss_intent")
	king_intent(unit)

func summon_units(caster: Dictionary):
	var definition: UnitDefinition = caster.definition
	if definition.summon==null: return
	var count: int = battle.units.filter(func(u):return u.enemy and u.hp>0).size()
	for n in range(mini(definition.summon_count,maxi(0,mini(battle.SUMMON_ENEMY_LIMIT,definition.summon_cap)-count))):
		var p: Vector2i = battle._spawn_position(caster.p+Vector2i(n,2),1)
		if p==Vector2i(-1,-1): return
		var id: int = battle.next_summon_id
		battle.next_summon_id += 1
		var model: Dictionary = battle._from_definition(id,definition.summon,p,true)
		ProgressionRules.apply(model,maxi(1,caster.get("level",1)-1))
		model.action_in=2
		model["summoned"] = true
		battle.units.append(model)
		battle.effects_layer.spawn({"kind":"heal","p":battle._center(p),"max":0.6,"color":Color("c0a4e8"),"text":battle.tr("Summon")})

func _enemy_turn():
	if not battle.advanced_ai_enabled:
		await _enemy_turn_legacy()
		return
	var ids: Array = battle.units.filter(func(u):return u.enemy and u.hp>0).map(func(u):return u.id)
	# Summons are deliberately excluded from this phase's action snapshot.
	for id in ids:
		var index: int = battle._by_id(id)
		if index<0: continue
		var unit: Dictionary = battle.units[index]
		if battle.encounter_director.handles(unit):
			await battle.encounter_director.enemy_turn(unit)
			continue
		if BossRules.is_king(unit):
			await _king_turn(unit)
			continue
		if is_teacher(unit):
			await _teacher_turn(unit)
			continue
		unit.action_in=maxi(0,int(unit.get("action_in",1))-1)
		if unit.action_in>0: continue
		if unit.definition.is_boss:
			var plan: Dictionary = BossRules.plan(unit,battle.board.columns,battle.board.rows)
			battle.range_preview.begin_boss(plan.cells)
			battle.message=battle.tr(plan.label)
			if battle.cutins_enabled: await battle.cutin.play_unit(unit.definition,0,plan.label)
			await battle.wait_for_battle(battle.attack_warning_time)
			var targets: Array = battle.units.filter(func(u):return not u.enemy and u.hp>0 and u.p in plan.cells)
			for target in targets:
				var damage: int = CombatRules.damage(unit,target,1.15,true,1.0)
				battle._hurt(target.id,damage,battle.RED,{"caster":unit.name,"sound":battle.get_node("Audio").effect_for(unit),"action":plan.label})
				if target.hp>0:
					if plan.poison>0: apply_poison(target,plan.poison,unit.definition.poison_ratio)
					if plan.push>0: await push_target(target,unit,plan.push)
			unit["boss_step"]=int(unit.get("boss_step",0))+1
			if unit.definition.summon_interval>0 and unit.boss_step%unit.definition.summon_interval==0: summon_units(unit)
			await battle.wait_for_battle(0.45)
			battle.range_preview.clear_action()
			battle._clean()
			await _move_smart(unit)
		else:
			await _move_smart(unit)
			var targets: Array = BasicAttackRules.targets(battle.units,unit,battle.board.columns,battle.board.rows)
			await battle._perform_basic(unit)
			for target_id in targets:
				var target_index: int = battle._by_id(target_id)
				if target_index<0: continue
				var target: Dictionary = battle.units[target_index]
				if target.enemy or target.hp<=0: continue
				_apply_hit_statuses(unit,target)
				if unit.definition.poison_turns>0: apply_poison(target,unit.definition.poison_turns,unit.definition.poison_ratio)
				if unit.definition.push_distance>0: await push_target(target,unit,unit.definition.push_distance)
		unit.action_in=maxi(1,unit.action_interval)
	battle._clean()

func teacher_intent(unit: Dictionary) -> Dictionary:
	match unit.definition.enemy_technique:
		UnitDefinition.EnemyTechnique.CHARGE, UnitDefinition.EnemyTechnique.MARKED_FIRE:
			return king_intent(unit)
		UnitDefinition.EnemyTechnique.SPLIT:
			return {"label":"Slime Budding","cells":BasicAttackRules.cells(unit,battle.board.columns,battle.board.rows)}
	return {"label":"Vertical Strike" if unit.definition.basic_shape==UnitDefinition.BasicShape.VERTICAL else "Horizontal Strike","cells":BasicAttackRules.cells(unit,battle.board.columns,battle.board.rows)}

func _teacher_turn(unit: Dictionary):
	unit.action_in = maxi(0,int(unit.get("action_in",1))-1)
	if unit.action_in>0: return
	var technique: int = unit.definition.enemy_technique
	var intent: Dictionary = teacher_intent(unit)
	unit["boss_acting"] = true
	battle.range_preview.begin_boss(intent.cells)
	battle.message = battle.tr(intent.label)
	await battle.wait_for_battle(battle.attack_warning_time)
	if technique==UnitDefinition.EnemyTechnique.CHARGE:
		await _royal_charge(unit,intent)
	elif technique==UnitDefinition.EnemyTechnique.MARKED_FIRE:
		for target in battle.units.duplicate():
			if target.enemy or target.hp<=0 or target.p not in intent.cells: continue
			_king_hit(unit,target,true,"Marked Fireburst")
			StatusRules.force_burn(target,unit.definition.burn_duration,unit.definition.burn_ratio)
	else:
		var targets: Array = BasicAttackRules.targets(battle.units,unit,battle.board.columns,battle.board.rows)
		await battle._perform_basic(unit)
		for id in targets:
			var index: int = battle._by_id(id)
			if index>=0: _apply_hit_statuses(unit,battle.units[index])
	unit["boss_step"] = int(unit.get("boss_step",0))+1
	if technique==UnitDefinition.EnemyTechnique.SPLIT: _king_summons(unit)
	battle._clean()
	await battle.wait_for_battle(0.3)
	battle.range_preview.clear_action()
	unit["boss_acting"] = false
	unit.erase("boss_intent")
	unit.action_in = maxi(1,unit.action_interval)
	# Move after the advertised attack, never invalidate its preview before striking.
	if technique in [UnitDefinition.EnemyTechnique.DIRECTIONAL,UnitDefinition.EnemyTechnique.SPLIT]: await _move_smart(unit)
	teacher_intent(unit)
