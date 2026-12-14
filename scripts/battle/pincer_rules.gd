class_name PincerRules
extends RefCounted

static func build(models: Array, team: bool, columns: int, rows: int, obstacles: Array, dragged_id: int = -1) -> Array:
	var groups: Array = []
	var seen: Dictionary = {}
	var bounds = Rect2i(Vector2i.ZERO, Vector2i(columns, rows))
	for leader in models:
		if leader.hp <= 0 or leader.enemy != team or leader.get("dominated",false):
			continue
		for axis in range(2):
			var direction = Vector2i.RIGHT if axis == 0 else Vector2i.DOWN
			for lane in range(leader.size):
				var p: Vector2i = leader.p + (Vector2i(leader.size, lane) if axis == 0 else Vector2i(lane, leader.size))
				var victims: Array = []
				while bounds.has_point(p) and not p in obstacles:
					var other = LinkRules._unit_at(models, p)
					if other.is_empty():
						break
					if other.get("dominated",false): break
					if other.enemy == team:
						if not victims.is_empty() and other.id != leader.id:
							var leaders = [leader.id, other.id] if axis == 0 else [other.id, leader.id]
							var key = str([leaders, victims])
							if not seen.has(key):
								seen[key] = true
								groups.append({"leaders": leaders, "victims": victims, "axis": axis, "p": leader.p})
						break
					if not other.id in victims:
						victims.append(other.id)
					p += direction
	# Corner pincers use the two accessible sides of a corner cell.
	for victim in models:
		if victim.hp <= 0 or victim.enemy == team or victim.size != 1:
			continue
		var p: Vector2i = victim.p
		if not (p.x in [0, columns - 1] and p.y in [0, rows - 1]):
			continue
		var horizontal = LinkRules._unit_at(models, p + (Vector2i.RIGHT if p.x == 0 else Vector2i.LEFT))
		var vertical = LinkRules._unit_at(models, p + (Vector2i.DOWN if p.y == 0 else Vector2i.UP))
		if not horizontal.is_empty() and not vertical.is_empty() and horizontal.enemy == team and vertical.enemy == team and not horizontal.get("dominated",false) and not vertical.get("dominated",false):
			groups.append({"leaders": [horizontal.id, vertical.id], "victims": [victim.id], "axis": 2, "p": p})
	groups.sort_custom(func(a, b):
		var a_leading = dragged_id in a.leaders
		var b_leading = dragged_id in b.leaders
		if a_leading != b_leading:
			return a_leading
		if a.axis != b.axis:
			return a.axis < b.axis
		if a.axis == 1:
			return a.p.x < b.p.x if a.p.x != b.p.x else a.p.y > b.p.y
		return a.p.y > b.p.y if a.p.y != b.p.y else a.p.x < b.p.x
	)
	return groups
