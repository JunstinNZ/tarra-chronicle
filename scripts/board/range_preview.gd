extends Node2D

@export var attack_color := Color(0.20, 0.78, 0.91, 0.23)
@export var heal_color := Color(0.24, 0.90, 0.54, 0.23)
@export var enemy_color := Color(0.97, 0.24, 0.20, 0.28)
@export var link_color := Color(0.35, 0.95, 0.76, 0.85)
@export_range(1, 8) var line_width: float = 3.0
@export_group("Target Pulse")
@export var pulse_color := Color("78dfff")
@export_range(0.3, 2.0, 0.05) var pulse_period: float = 0.8
@export_range(0.9, 1.0, 0.01) var pulse_min_scale: float = 0.98
@export_range(1.01, 1.3, 0.01) var pulse_max_scale: float = 1.12
@export_range(1.0, 5.0, 0.25) var pulse_line_width: float = 2.25
var pulse_elapsed: float = 0.0
var pulse_targets: Array = []
var action_target_ids: Array = []
var areas: Array = []
var connections: Array = []
var markers: Array = []
var action_cells: Array = []
var action_color := Color.WHITE
var _geometry_state: Array = []
var geometry_rebuilds: int = 0
@onready var battle = get_parent().get_parent()

func begin_action(caster: Dictionary, targets: Variant = null, pincer: bool = false):
	pulse_elapsed = 0.0
	action_target_ids = BasicAttackRules.targets(battle.units,caster,battle.board.columns,battle.board.rows) if targets==null else targets.duplicate()
	action_cells = BasicAttackRules.target_cells(battle.units,action_target_ids) if pincer else BasicAttackRules.cells(caster, battle.board.columns, battle.board.rows)
	action_color = enemy_color if caster.enemy else (heal_color if BasicAttackRules.healing(caster) else attack_color)
	refresh()

func begin_boss(cells: Array):
	pulse_elapsed = 0.0
	action_target_ids.clear()
	for unit in battle.units:
		if not unit.enemy and unit.hp > 0 and unit.p in cells: action_target_ids.append(unit.id)
	action_cells = cells.duplicate()
	action_color = enemy_color
	refresh()

func clear_action():
	action_target_ids.clear()
	action_cells.clear()
	refresh()

func clear():
	_geometry_state.clear()
	action_target_ids.clear()
	pulse_targets.clear()
	action_cells.clear()
	areas.clear()
	connections.clear()
	markers.clear()
	queue_redraw()

func show_skill_targets(ids: Array):
	pulse_elapsed = 0.0
	action_target_ids = ids.duplicate()
	action_color = attack_color
	refresh()

func _process(delta):
	pulse_elapsed += delta * battle.battle_speed
	var state: Array = [battle.dragging, battle.selected, battle.unit_details.is_open(), battle.board.columns, battle.board.rows, battle.board.cell_size, battle.board.blocked_cells.duplicate(), action_target_ids.duplicate(), action_cells.duplicate(), action_color, attack_color, heal_color]
	if battle.dragging or not action_target_ids.is_empty():
		for unit in battle.units:
			var definition = unit.get("definition")
			state.append([unit.id, unit.p, unit.hp > 0, unit.size, unit.enemy, unit.get("dominated",false), BasicAttackRules.role(unit), LinkRules._has_extension(unit), definition.basic_action if definition else -1, definition.basic_shape if definition else -1, definition.basic_reach if definition else 1])
	if state != _geometry_state:
		_geometry_state = state
		refresh()
	elif not pulse_targets.is_empty():
		# Only the animation follows every frame; targeting follows board changes.
		queue_redraw()

func pulse_scale() -> float:
	var wave = 0.5 - 0.5 * cos(TAU * pulse_elapsed / pulse_period)
	return lerpf(pulse_min_scale,pulse_max_scale,wave)

func _add_pulse(id: int, hostile: bool = false):
	var index = battle._by_id(id)
	if index < 0 or battle.units[index].hp <= 0: return
	for target in pulse_targets:
		if target.id == id: return
	pulse_targets.append({"id":id,"hostile":hostile})

func target_rect(id: int) -> Rect2:
	var index = battle._by_id(id)
	if index < 0: return Rect2()
	var unit = battle.units[index]
	var extent: float = battle.board.cell_size * unit.size
	var origin = Vector2(unit.p) * battle.board.cell_size
	# Follow the real interpolated card, including the card held under a finger.
	if battle._views.has(id) and is_instance_valid(battle._views[id]):
		origin = battle._views[id].position
	var inset = extent / 82.0
	var base = Rect2(origin+Vector2.ONE*inset,Vector2.ONE*(extent-inset*2))
	return Rect2(base.get_center()-base.size*pulse_scale()*0.5,base.size*pulse_scale())

func refresh():
	geometry_rebuilds += 1
	pulse_targets.clear()
	for id in action_target_ids: _add_pulse(id,action_color == enemy_color)
	areas.clear()
	connections.clear()
	markers.clear()
	if not action_cells.is_empty(): areas.append({"cells": action_cells, "color": action_color})
	if battle.dragging and not battle.unit_details.is_open():
		var attackers: Array = []
		var participants: Array = []
		var seen_edges: Array = []
		var pincer_victims: Dictionary = {}
		for group in PincerRules.build(battle.units, false, battle.board.columns, battle.board.rows, battle.board.blocked_cells, battle.selected):
			var context = battle._chain_context(group.leaders, false)
			for id in group.leaders:
				if id not in attackers: attackers.append(id)
				if not pincer_victims.has(id): pincer_victims[id] = []
				for victim_id in group.victims:
					if victim_id not in pincer_victims[id]: pincer_victims[id].append(victim_id)
			for id in context.participants:
				if id not in participants: participants.append(id)
				var participant_index: int = battle._by_id(id)
				if participant_index>=0 and BasicAttackRules.healing(battle.units[participant_index]) and id not in attackers: attackers.append(id)
			for edge in context.edges:
				var key = Vector2i(edge.from, edge.to)
				if key in seen_edges: continue
				seen_edges.append(key)
				connections.append({"from": battle._center(battle.units[battle._by_id(edge.from)].p), "to": battle._center(battle.units[battle._by_id(edge.to)].p)})
		# Offensive basics have no target until a pincer forms. A Cleric may still
		# preview his prospective self-centered recovery while being positioned.
		var selected_index: int = battle._by_id(battle.selected)
		if battle.selected not in participants and selected_index>=0 and BasicAttackRules.healing(battle.units[selected_index]): attackers.append(battle.selected)
		for id in attackers:
			var index = battle._by_id(id)
			if index < 0: continue
			var caster = battle.units[index]
			var tint = heal_color if BasicAttackRules.healing(caster) else attack_color
			var targets: Array = BasicAttackRules.targets(battle.units,caster,battle.board.columns,battle.board.rows) if BasicAttackRules.healing(caster) or not pincer_victims.has(id) else BasicAttackRules.pincer_targets(battle.units,caster,pincer_victims[id])
			var preview_cells = BasicAttackRules.cells(caster,battle.board.columns,battle.board.rows) if BasicAttackRules.healing(caster) or not pincer_victims.has(id) else BasicAttackRules.target_cells(battle.units,targets)
			areas.append({"cells": preview_cells, "color": tint})
			for target_id in targets: _add_pulse(target_id)
		for id in participants:
			_add_pulse(id)
			markers.append({"cell": battle.units[battle._by_id(id)].p, "attacker": id in pincer_victims})
	queue_redraw()

func _draw():
	if not is_instance_valid(battle) or not is_instance_valid(battle.board): return
	# No filled range rectangles: character art stays completely unobstructed.
	for target in pulse_targets:
		var rect = target_rect(target.id)
		if rect.size == Vector2.ZERO: continue
		var tint = Color(enemy_color,1.0) if target.hostile else pulse_color
		draw_rect(rect,Color(tint,0.10),false,pulse_line_width+7.0,true)
		draw_rect(rect,Color(tint,0.24),false,pulse_line_width+3.0,true)
		draw_rect(rect,Color(tint,0.95),false,pulse_line_width,true)
	var cell: float = battle.board.cell_size
	for edge in connections:
		var direction: Vector2 = (edge.to-edge.from).normalized()
		var start: Vector2 = edge.from + direction * cell * 0.28
		var end: Vector2 = edge.to - direction * cell * 0.28
		draw_line(start,end,Color(0.02,0.08,0.09,0.85),line_width+3,true)
		draw_line(start,end,link_color,line_width,true)
		draw_line(end,end-direction.rotated(0.55)*10,link_color,line_width,true)
		draw_line(end,end-direction.rotated(-0.55)*10,link_color,line_width,true)

