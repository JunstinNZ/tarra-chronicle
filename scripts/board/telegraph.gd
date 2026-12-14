@tool
extends Node2D

func _render_state() -> Dictionary:
	var board = get_parent()
	if not is_instance_valid(board) or not board.is_node_ready():
		return {}
	# Tool scripts can redraw during reload before the parent's new fields initialize.
	var blocked = board.get("blocked_cells")
	var danger = board.get("danger_cells")
	var cell_size = board.get("cell_size")
	var tint = board.get("danger_color")
	var elapsed = board.get("elapsed")
	if not blocked is Array or not danger is Array:
		return {}
	if not (typeof(cell_size) in [TYPE_FLOAT, TYPE_INT]) or cell_size <= 0:
		return {}
	if not tint is Color or not (typeof(elapsed) in [TYPE_FLOAT, TYPE_INT]):
		return {}
	return {"blocked": blocked, "danger": danger, "cell_size": cell_size, "tint": tint, "elapsed": elapsed}

func _draw():
	var state = _render_state()
	if state.is_empty():
		return
	var cell_size: float = state.cell_size
	for p in state.blocked:
		if get_parent().has_method("has_terrain_art") and get_parent().has_terrain_art(p): continue
		if not p is Vector2i:
			continue
		var rect = Rect2(Vector2(p) * cell_size + Vector2(6, 6), Vector2.ONE * (cell_size - 12))
		draw_rect(rect, Color("11191c"))
		draw_line(rect.position, rect.end, Color("73634a"), 3)
		draw_line(rect.position + Vector2(rect.size.x, 0), rect.position + Vector2(0, rect.size.y), Color("73634a"), 3)
	for p in state.danger:
		if not p is Vector2i:
			continue
		var rect = Rect2(Vector2(p) * cell_size + Vector2(3, 3), Vector2.ONE * (cell_size - 6))
		draw_rect(rect, Color(state.tint, 0.19 + sin(state.elapsed * 3) * 0.05))
		draw_rect(rect.grow(-24), Color(state.tint, 0.35), false, 1)
