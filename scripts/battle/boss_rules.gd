class_name BossRules
extends RefCounted

static func is_king(unit: Dictionary) -> bool:
	return unit.get("definition") != null and unit.definition.is_boss and unit.definition.boss_style in [UnitDefinition.BossStyle.SLIME_KING,UnitDefinition.BossStyle.SKELETON_KING]

static func charge_cells(origin: Vector2i, size: int, direction: Vector2i, distance: int, columns: int, rows: int) -> Array:
	var cells: Array = []
	var starting := Rect2i(origin,Vector2i.ONE*size)
	for step in range(1,distance+1):
		var p := origin+direction*step
		for y in range(size):
			for x in range(size):
				var cell := p+Vector2i(x,y)
				if Rect2i(Vector2i.ZERO,Vector2i(columns,rows)).has_point(cell) and not starting.has_point(cell) and cell not in cells: cells.append(cell)
	return cells

static func plan(unit: Dictionary, columns: int, rows: int) -> Dictionary:
	if unit.get("definition")!=null and not unit.definition.encounter_actions.is_empty():
		return unit.get("encounter_intent",{"label":"Preparing","cells":[],"push":0,"poison":0})
	if is_king(unit):
		return unit.get("boss_intent",{"label":"Royal Charge" if unit.definition.boss_style==UnitDefinition.BossStyle.SLIME_KING else "Royal Fireburst","cells":[],"push":0,"poison":0})
	var style: int = unit.definition.boss_style
	var step: int = unit.get("boss_step",0)
	var phase := step % 3
	var result := {"label":"Flame · 2 Columns","cells":[],"push":0,"poison":0}
	if style == UnitDefinition.BossStyle.EMBER:
		result.label = "Meteor · Entire Board" if unit.hp <= unit.max_hp/2 and phase==2 else ("Flame · 2 Columns" if step%2==0 else "Flame · 2 Rows")
		result.push = 1 if step%2==1 else 0
	elif style == UnitDefinition.BossStyle.THORN:
		result.label = "Venom Cross" if phase!=1 else "Thorn Ring"
		result.poison = 3
	elif style == UnitDefinition.BossStyle.TIDE:
		result.label = "Tidal Rows" if phase!=2 else "Tidal Columns"
		result.push = 2
	elif style == UnitDefinition.BossStyle.TEMPEST:
		result.label = "Thunder Lanes" if phase!=2 else "Storm Cross"
		result.push = 1
	else:
		result.label = ["Eclipse Lanes","Venom Cross","Gravity Rows"][phase]
		result.push = 1 if phase==2 else 0
		result.poison = 3 if phase==1 else 0
	for y in range(rows):
		for x in range(columns):
			var same_columns: bool = x>=unit.p.x and x<unit.p.x+unit.size
			var same_rows: bool = y>=unit.p.y and y<unit.p.y+unit.size
			var hit := false
			match result.label:
				"Meteor · Entire Board": hit = true
				"Flame · 2 Columns", "Tidal Columns": hit = same_columns
				"Flame · 2 Rows", "Tidal Rows", "Gravity Rows": hit = same_rows
				"Venom Cross", "Storm Cross": hit = same_rows or same_columns
				"Thorn Ring": hit = x>=unit.p.x-1 and x<=unit.p.x+unit.size and y>=unit.p.y-1 and y<=unit.p.y+unit.size
				"Thunder Lanes": hit = x%2==step%2
				"Eclipse Lanes": hit = (x+y)%2==step%2
			if hit: result.cells.append(Vector2i(x,y))
	return result
