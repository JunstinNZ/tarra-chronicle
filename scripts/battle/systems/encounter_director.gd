extends Node

# Runtime decisions live only in unit dictionaries, so existing deep undo is atomic.
@onready var battle: Node2D = get_parent().get_parent()

func handles(unit: Dictionary) -> bool:
	return unit.enemy and unit.get("definition")!=null and not unit.definition.encounter_actions.is_empty()

func eligible(unit: Dictionary) -> bool:
	return not unit.enemy and unit.hp>0 and unit.get("stun_turns",0)<=0 and unit.get("fear_turns",0)<=0 and not unit.get("dominated",false) and unit.get("control_immunity",0)<=0

func release(unit: Dictionary):
	unit["fear_turns"] = 0
	unit["dominated"] = false
	unit.erase("controller_id")
	unit["control_immunity"] = 2

func cleanup():
	for unit in battle.units:
		if unit.get("dominated",false):
			var i: int = battle._by_id(unit.get("controller_id",-1))
			if unit.hp<=0 or i<0 or battle.units[i].hp<=0: release(unit)

func clear_control():
	for unit in battle.units:
		if unit.get("dominated",false) or unit.get("fear_turns",0)>0: release(unit)

func player_commit():
	for unit in battle.units:
		if unit.get("control_immunity",0)>0: unit.control_immunity -= 1

func on_damage(id: int, source_id: int):
	var source_index: int = battle._by_id(source_id)
	if source_index<0: return
	var source: Dictionary = battle.units[source_index]
	if source.enemy or source.get("dominated",false): return
	var index: int = battle._by_id(id)
	if index>=0:
		var cached_intent: Dictionary = battle.units[index].get("encounter_intent",{})
		for action in cached_intent.get("actions",[]):
			if action.data.kind==EncounterAction.Kind.DOMINATE and not action.cancelled:
				action["cancelled"] = true
				if not action.targets.is_empty(): _announce(battle.units[index],"Cast Interrupted")
	for unit in battle.units:
		if unit.get("dominated",false) and unit.get("controller_id",-1)==id:
			release(unit)
			_announce(unit,"Chain Broken")

func _announce(unit: Dictionary, text: String):
	var p: Vector2 = battle._center(unit.p,unit.size)
	var font: Font = battle.hud.get_node("Layout/Header/Title").get_theme_font("font")
	var width: float = font.get_string_size(battle.tr(text),HORIZONTAL_ALIGNMENT_LEFT,-1,22).x
	var edge: float = battle.board.columns*battle.board.cell_size-8.0
	var shift: float = maxf(0.0,8.0-(p.x-72.5))-maxf(0.0,p.x+(width-50.0)*1.45-edge)
	# Keep the status ring on its actual subject; only text shifts at screen edges.
	battle.effects_layer.spawn({"kind":"heal","p":p,"max":1.0,"color":Color("c09ae4"),"text":battle.tr(text),"font_size":22,"number_offset":Vector2(shift,0)})

func _choose(pool: Array, count: int) -> Array:
	var result: Array = []
	var remaining: Array = pool.duplicate()
	while not remaining.is_empty() and result.size()<count:
		var index: int = battle.rng.randi_range(0,remaining.size()-1)
		result.append(remaining.pop_at(index))
	return result

func intent(unit: Dictionary) -> Dictionary:
	var phase: int = int(unit.get("encounter_phase",0))+1
	var result: Dictionary = unit.get("encounter_intent",{})
	if result.get("phase",0)!=phase:
		result = {"phase":phase,"actions":[],"cells":[],"label":"Preparing","push":0,"poison":0}
		var reserved: Array = []
		for entry in unit.definition.encounter_actions:
			var data := entry as EncounterAction
			if not data.due(phase): continue
			var action := {"data":data,"targets":[],"lanes":[],"spawns":[],"cancelled":false,"cells":[]}
			var living: Array = battle.units.filter(func(u): return not u.enemy and u.hp>0)
			if data.kind in [EncounterAction.Kind.FIREBURST,EncounterAction.Kind.MAGIC_BOLT]:
				for target in _choose(living,1): action.targets.append(target.id)
			elif data.kind in [EncounterAction.Kind.FEAR,EncounterAction.Kind.DOMINATE]:
				var candidates: Array = living.filter(func(u): return eligible(u))
				var available: int = candidates.size()-(2 if data.kind==EncounterAction.Kind.DOMINATE else 1)
				if data.kind==EncounterAction.Kind.DOMINATE and battle.units.any(func(u): return u.get("dominated",false)): available = 0
				for target in _choose(candidates,mini(data.target_count,maxi(0,available))): action.targets.append(target.id)
			elif data.kind in EncounterAction.LANE_KINDS:
				var axis: int = data.lane_axis
				if axis==2: axis = int((phase-data.first_phase)/float(data.repeat_phases))%2
				action["axis"] = axis
				var limit: int = battle.board.columns if axis==0 else battle.board.rows
				var parity: int = battle.rng.randi_range(0,1)
				var lanes: Array = []
				for lane in range(parity,limit,2): lanes.append(lane)
				action.lanes = _choose(lanes,data.target_count)
			elif data.kind==EncounterAction.Kind.ECLIPSE:
				action["parity"] = battle.rng.randi_range(0,1)
			elif data.kind==EncounterAction.Kind.SUMMON:
				var cells: Array = []
				for y in range(battle.board.rows):
					for x in range(battle.board.columns):
						var cell := Vector2i(x,y)
						if cell not in reserved and battle._free(cell,1,-1): cells.append(cell)
				action.spawns = _formation(cells,data.target_count,data.spawn_pattern)
				reserved.append_array(action.spawns)
			result.actions.append(action)
		unit["encounter_intent"] = result
	if unit.get("encounter_acting",false): return result
	result.cells = []
	var labels: PackedStringArray = []
	for action in result.actions:
		var data: EncounterAction = action.data
		action.cells = []
		if action.cancelled: continue
		labels.append(battle.tr(data.display_name))
		match data.kind:
			EncounterAction.Kind.FIREBURST, EncounterAction.Kind.MAGIC_BOLT, EncounterAction.Kind.FEAR, EncounterAction.Kind.DOMINATE:
				for id in action.targets:
					var i: int = battle._by_id(id)
					if i<0 or battle.units[i].hp<=0: continue
					var target: Dictionary = battle.units[i]
					if data.kind==EncounterAction.Kind.FIREBURST:
						for cell in CombatRules.area_cells(target.p,SkillDefinition.AreaPattern.SQUARE,1,true):
							if battle._inside(cell): action.cells.append(cell)
					else: action.cells.append(target.p)
			EncounterAction.Kind.FIRE_LANES, EncounterAction.Kind.ARROW_LANES, EncounterAction.Kind.TIDE_LANES, EncounterAction.Kind.THUNDER_LANES:
				for y in range(battle.board.rows):
					for x in range(battle.board.columns):
						if (x if action.axis==0 else y) in action.lanes: action.cells.append(Vector2i(x,y))
			EncounterAction.Kind.SUMMON: action.cells = action.spawns.duplicate()
			EncounterAction.Kind.HEAVY, EncounterAction.Kind.SHOVE:
				for y in range(unit.size):
					for x in range(unit.size):
						for d in battle.DIRS:
							var cell: Vector2i = unit.p+Vector2i(x,y)+d
							if battle._inside(cell) and not Rect2i(unit.p,Vector2i.ONE*unit.size).has_point(cell) and cell not in action.cells: action.cells.append(cell)
			EncounterAction.Kind.SELF_HEAL: action.cells = [unit.p]
			EncounterAction.Kind.THORN_RING:
				var r: int = data.area_radius
				var own := Rect2i(unit.p,Vector2i.ONE*unit.size)
				for y in range(unit.p.y-r,unit.p.y+unit.size+r):
					for x in range(unit.p.x-r,unit.p.x+unit.size+r):
						var cell := Vector2i(x,y)
						if battle._inside(cell) and not own.has_point(cell): action.cells.append(cell)
			EncounterAction.Kind.ECLIPSE:
				for y in range(battle.board.rows):
					for x in range(battle.board.columns):
						if (x+y)%2==int(action.get("parity",0)): action.cells.append(Vector2i(x,y))
		for cell in action.cells:
			if cell not in result.cells: result.cells.append(cell)
	result.label = " + ".join(labels) if not labels.is_empty() else battle.tr("Preparing")
	var nearest := 99
	for entry in unit.definition.encounter_actions:
		var data := entry as EncounterAction
		for next_phase in range(phase,phase+100):
			if data.due(next_phase):
				nearest = mini(nearest,next_phase-phase+1)
				break
	unit.action_in = nearest
	return result

func _hit(unit: Dictionary, target: Dictionary, data: EncounterAction, magical: bool):
	var amount: int = CombatRules.damage(unit,target,data.power,magical,1.0)
	battle._hurt(target.id,amount,battle.RED,{"caster":unit.name,"action":data.display_name,"magic":magical,"sound":&"fire_burst" if magical else &"axe_impact"})
	battle.combat_log.append({"kind":"encounter_hit","caster":unit.id,"target":target.id,"amount":amount,"action":data.action_key})

func _push(target: Dictionary, source: Dictionary):
	var delta: Vector2i = target.p-source.p
	var d := Vector2i(signi(delta.x),0) if absi(delta.x)>=absi(delta.y) else Vector2i(0,signi(delta.y))
	if d==Vector2i.ZERO: d = Vector2i.DOWN
	var preferred: Vector2i = target.p+d
	if battle._free(preferred,target.size,target.id):
		target.p = preferred
		return
	var best: Vector2i = target.p
	var score := 99999
	for y in range(battle.board.rows):
		for x in range(battle.board.columns):
			var p := Vector2i(x,y)
			if p==target.p or not battle._free(p,target.size,target.id): continue
			var distance: int = absi(x-target.p.x)+absi(y-target.p.y)
			if distance<score:
				best = p
				score = distance
	target.p = best

func _poison(target: Dictionary, turns: int, ratio: float):
	# Same stacking rule as ordinary poison: longest duration, strongest tick.
	target["poison_turns"] = maxi(target.get("poison_turns",0),turns)
	target["poison_damage"] = maxi(target.get("poison_damage",0),maxi(1,roundi(target.max_hp*ratio)))

func _summon(unit: Dictionary, action: Dictionary):
	var data: EncounterAction = action.data
	var definition := data.summon_definition as UnitDefinition
	if definition==null: return
	for cell in action.spawns:
		if battle.units.filter(func(u): return u.enemy and u.hp>0).size()>=battle.SUMMON_ENEMY_LIMIT: break
		if battle.units.filter(func(u): return u.enemy and u.hp>0 and not BasicAttackRules.is_boss(u)).size()>=data.summon_cap: break
		if not battle._free(cell,definition.footprint,-1): continue
		var model: Dictionary = battle._from_definition(battle.next_summon_id,definition,cell,true)
		battle.next_summon_id += 1
		ProgressionRules.apply(model,maxi(1,int(unit.get("level",1))-1))
		model.action_in = maxi(2,model.action_interval)
		model["summoned"] = true
		battle.units.append(model)
		battle.effects_layer.spawn({"kind":"heal","p":battle._center(cell),"max":0.8,"color":battle.BLUE,"text":battle.tr("Summon")})

func before_enemy_phase():
	cleanup()
	# Resolve old control once. Newly applied control is excluded from this snapshot.
	for unit in battle.units.duplicate():
		if unit.hp<=0 or unit.enemy: continue
		if unit.get("fear_turns",0)>0:
			var cells: Array = []
			for d in battle.DIRS:
				if battle._free(unit.p+d,unit.size,unit.id): cells.append(unit.p+d)
			if not cells.is_empty(): unit.p = _choose(cells,1)[0]
			release(unit)
			await battle.wait_for_battle(0.15)
		elif unit.get("dominated",false):
			var temporary: Dictionary = unit.duplicate()
			temporary.enemy = true
			await battle._perform_basic(temporary)
			release(unit)
	cleanup()
	battle._clean()

func _apply_control(unit: Dictionary, action: Dictionary):
	var data: EncounterAction = action.data
	for id in action.targets:
		var index: int = battle._by_id(id)
		if index<0: continue
		var target: Dictionary = battle.units[index]
		if not eligible(target): continue
		var free_count: int = battle.units.filter(func(u): return eligible(u)).size()
		if free_count<=(2 if data.kind==EncounterAction.Kind.DOMINATE else 1): continue
		if data.kind==EncounterAction.Kind.DOMINATE:
			if battle.units.any(func(u): return u.get("dominated",false)): continue
			target["dominated"] = true
			target["controller_id"] = unit.id
		else: target["fear_turns"] = 1
		_announce(target,"Domination" if data.kind==EncounterAction.Kind.DOMINATE else "Fear")

func enemy_turn(unit: Dictionary):
	var plan: Dictionary = intent(unit)
	unit["encounter_acting"] = true
	if not plan.actions.is_empty():
		battle.range_preview.begin_boss(plan.cells)
		battle.message = plan.label
		if battle.cutins_enabled: await battle.cutin.play_unit(unit.definition,0,plan.label)
		await battle.wait_for_battle(battle.attack_warning_time)
	var move_after := 0
	for action in plan.actions:
		if action.cancelled: continue
		var data: EncounterAction = action.data
		move_after = maxi(move_after,data.reposition_steps)
		if data.kind==EncounterAction.Kind.SUMMON:
			_summon(unit,action)
		elif data.kind==EncounterAction.Kind.SELF_HEAL:
			var amount: int = mini(roundi(unit.max_hp*data.heal_ratio),unit.max_hp-unit.hp)
			unit.hp += amount
			battle.combat_log.append({"kind":"self_heal","caster":unit.id,"amount":amount})
			battle.effects_layer.spawn({"kind":"heal","p":battle._center(unit.p,unit.size),"max":0.8,"color":Color("8ee6af"),"text":"+%d" % amount})
		elif data.kind in [EncounterAction.Kind.FEAR,EncounterAction.Kind.DOMINATE]:
			_apply_control(unit,action)
		else:
			for target in battle.units.duplicate():
				if target.enemy or target.hp<=0 or target.p not in action.cells: continue
				var magical: bool = data.kind in EncounterAction.MAGIC_KINDS
				_hit(unit,target,data,magical)
				if target.hp>0:
					if data.kind in [EncounterAction.Kind.FIREBURST,EncounterAction.Kind.FIRE_LANES]: StatusRules.force_burn(target,1,data.burn_ratio)
					if data.poison_turns>0: _poison(target,data.poison_turns,data.poison_ratio)
					if data.stun_turns>0: StatusRules.force_stun(target,data.stun_turns)
					var pushes: int = maxi(1,data.push_cells) if data.kind==EncounterAction.Kind.SHOVE else data.push_cells
					for _step in range(pushes): _push(target,unit)
		await battle.wait_for_battle(0.15)
	unit["encounter_phase"] = plan.phase
	unit["encounter_acting"] = false
	unit.erase("encounter_intent")
	battle.range_preview.clear_action()
	battle._clean()
	if move_after>0 and unit.hp>0:
		var cells: Array = []
		for d in battle.DIRS:
			if battle._free(unit.p+d,unit.size,unit.id): cells.append(unit.p+d)
		if not cells.is_empty(): unit.p = _choose(cells,1)[0]
	var next: Dictionary = intent(unit)
	var nearest := 99
	for entry in unit.definition.encounter_actions:
		var data := entry as EncounterAction
		for phase in range(int(next.phase),int(next.phase)+100):
			if data.due(phase):
				nearest = mini(nearest,phase-int(next.phase)+1)
				break
	unit.action_in = nearest

func descriptions(unit: Dictionary) -> Array:
	var result: Array = []
	for entry in unit.definition.encounter_actions:
		var data := entry as EncounterAction
		var effect: String = battle.tr({EncounterAction.Kind.FIREBURST:"Tracked 3 x 3 fire magic and one-turn Burn.",EncounterAction.Kind.FIRE_LANES:"Full-length fire lanes and one-turn Burn.",EncounterAction.Kind.SUMMON:"Summon familiar guards at warned empty cells; newborns wait.",EncounterAction.Kind.HEAVY:"Physical damage to the warned adjacent cross.",EncounterAction.Kind.FEAR:"One-turn Fear: no direct dragging; one random free step before enemy attacks. Two-turn control immunity after release.",EncounterAction.Kind.DOMINATE:"One-turn Domination: no allied pincer or link participation. Damaging the caster breaks the chain. At least two uncontrolled allies remain.",EncounterAction.Kind.SELF_HEAL:"Recover a percentage of own maximum HP. No revival.",EncounterAction.Kind.SHOVE:"Physical cross hit and one-cell shove. Blocked allies relocate to the nearest empty cell.",EncounterAction.Kind.MAGIC_BOLT:"Magic damage to one marked ally.",EncounterAction.Kind.ARROW_LANES:"Full-length arrow lanes: physical damage.",EncounterAction.Kind.THORN_RING:"Physical damage to every warned cell around the caster.",EncounterAction.Kind.TIDE_LANES:"Full-length water lanes: magic damage and a push away from the caster.",EncounterAction.Kind.THUNDER_LANES:"Full-length lightning lanes: magic damage and Stun.",EncounterAction.Kind.ECLIPSE:"Eclipse checkerboard: magic damage on every warned tile."}.get(data.kind,"Action"))
		var tuning := ""
		if data.kind==EncounterAction.Kind.SELF_HEAL: tuning = battle.tr("Restores %.0f%% of maximum HP.") % (data.heal_ratio*100.0)
		elif data.kind==EncounterAction.Kind.SUMMON: tuning = battle.tr("Summons %d %s; at most %d ordinary enemies.") % [data.target_count,battle.tr(data.summon_definition.display_name),mini(data.summon_cap,battle.SUMMON_ENEMY_LIMIT)] + " " + battle.tr("Summoning stops at %d living enemies, including bosses.") % battle.SUMMON_ENEMY_LIMIT
		elif data.kind in [EncounterAction.Kind.FEAR,EncounterAction.Kind.DOMINATE]: tuning = battle.tr("Up to %d marked allies.") % data.target_count
		else:
			tuning = battle.tr("Damage multiplier: %.2f.") % data.power
			if data.kind in EncounterAction.LANE_KINDS: tuning += " "+battle.tr("Affected lanes: %d.") % data.target_count
			if data.kind in [EncounterAction.Kind.FIREBURST,EncounterAction.Kind.FIRE_LANES]: tuning += " "+battle.tr("Burn: %.0f%% maximum HP after the next player action.") % (data.burn_ratio*100.0)
		if data.poison_turns>0: tuning += " "+battle.tr("Poison: %d turns, %.0f%% maximum HP per turn.") % [data.poison_turns,data.poison_ratio*100.0]
		if data.stun_turns>0: tuning += " "+battle.tr("Stun: %d turn(s).") % data.stun_turns
		var push_total: int = maxi(1,data.push_cells) if data.kind==EncounterAction.Kind.SHOVE else data.push_cells
		if push_total>0 and (data.kind!=EncounterAction.Kind.SHOVE or push_total>1): tuning += " "+battle.tr("Push: %d tile(s).") % push_total
		result.append({"name":data.display_name,"description":battle.tr("First acts after %d enemy phase(s), then every %d phase(s). %s") % [data.first_phase,data.repeat_phases,effect]+" "+tuning})
	return result

func _formation(cells: Array, count: int, pattern: int) -> Array:
	if pattern==EncounterAction.SpawnPattern.RANDOM: return _choose(cells,count)
	if cells.is_empty(): return []
	var origin: Vector2i = cells[battle.rng.randi_range(0,cells.size()-1)]
	var ordered: Array = cells.duplicate()
	ordered.sort_custom(func(a: Vector2i,b: Vector2i):
		var av: int
		var bv: int
		if pattern==EncounterAction.SpawnPattern.ROW:
			av=absi(a.y-origin.y)*100+absi(a.x-origin.x)
			bv=absi(b.y-origin.y)*100+absi(b.x-origin.x)
		elif pattern==EncounterAction.SpawnPattern.COLUMN:
			av=absi(a.x-origin.x)*100+absi(a.y-origin.y)
			bv=absi(b.x-origin.x)*100+absi(b.y-origin.y)
		else:
			av=mini(a.x,battle.board.columns-1-a.x)*100+absi(a.y-origin.y)*2+(a.x%2)
			bv=mini(b.x,battle.board.columns-1-b.x)*100+absi(b.y-origin.y)*2+(b.x%2)
		return av<bv if av!=bv else a.y*battle.board.columns+a.x<b.y*battle.board.columns+b.x)
	return ordered.slice(0,mini(count,ordered.size()))
