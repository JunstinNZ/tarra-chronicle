class_name LinkRules
extends RefCounted

const DIRECTIONS = [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.UP, Vector2i.DOWN]

static func _unit_at(models: Array, p: Vector2i) -> Dictionary:
	for u in models:
		if u.hp > 0 and Rect2i(u.p, Vector2i.ONE * u.size).has_point(p):
			return u
	return {}

static func _has_extension(u: Dictionary) -> bool:
	for skill in u.get("skills", []):
		if skill.trigger == SkillDefinition.Trigger.EQUIP and skill.effect == SkillDefinition.Effect.EXTEND_CHAIN:
			return true
	return false

static func _rays(u: Dictionary, owner_id: int) -> Array:
	var rays: Array = []
	for d in DIRECTIONS:
		for lane in range(u.size):
			var p: Vector2i = u.p + (Vector2i(0, lane) if d.x != 0 else Vector2i(lane, 0))
			if d.x > 0:
				p.x += u.size - 1
			if d.y > 0:
				p.y += u.size - 1
			rays.append({"cell": p + d, "direction": d, "from": u.id, "owner": owner_id})
	return rays

static func build(models: Array, seeds: Array, team: bool, columns: int, rows: int, obstacles: Array) -> Dictionary:
	var by_id: Dictionary = {}
	for u in models:
		if u.hp > 0:
			by_id[u.id] = u
	var leaders: Array = []
	for id in seeds:
		if by_id.has(id) and by_id[id].enemy == team and not by_id[id].get("dominated",false) and not id in leaders:
			leaders.append(id)
	# Left leader first for horizontal pincers; bottom leader first for vertical.
	if leaders.size() == 2:
		var a = by_id[leaders[0]]
		var b = by_id[leaders[1]]
		if (a.p.x == b.p.x and a.p.y < b.p.y) or (a.p.y == b.p.y and a.p.x > b.p.x):
			leaders.reverse()
	var participants = leaders.duplicate()
	var owners: Dictionary = {}
	var extension: Dictionary = {}
	var edges: Array = []
	var rays: Array = []
	for id in leaders:
		owners[id] = id
		extension[id] = _has_extension(by_id[id])
		rays.append_array(_rays(by_id[id], id))
	var bounds = Rect2i(Vector2i.ZERO, Vector2i(columns, rows))
	while not rays.is_empty():
		var next_rays: Array = []
		for ray in rays:
			var p: Vector2i = ray.cell
			while bounds.has_point(p) and not p in obstacles:
				var u = _unit_at(models, p)
				if u.is_empty():
					p += ray.direction
					continue
				if u.enemy != team or u.get("dominated",false):
					break
				if not owners.has(u.id):
					owners[u.id] = ray.owner
					participants.append(u.id)
					edges.append({"from": ray.from, "to": u.id})
					if _has_extension(u):
						extension[ray.owner] = true
					if extension[ray.owner]:
						next_rays.append_array(_rays(u, ray.owner))
					else:
						next_rays.append({"cell": p + ray.direction, "direction": ray.direction, "from": u.id, "owner": ray.owner})
					break
				# Previously assigned allies cannot be assigned to the other leader.
				p += ray.direction
		rays = next_rays
	return {"leaders": leaders, "participants": participants, "owners": owners, "edges": edges}
