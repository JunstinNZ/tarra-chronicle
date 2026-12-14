class_name GridMovement
extends RefCounted

static func crossed_cells(start: Vector2, finish: Vector2, cell_size: float) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	var cell = Vector2i((start / cell_size).floor())
	var destination = Vector2i((finish / cell_size).floor())
	var delta = finish - start
	var step = Vector2i(int(signf(delta.x)), int(signf(delta.y)))
	var next_x = INF
	var next_y = INF
	var stride_x = INF
	var stride_y = INF
	if step.x != 0:
		var boundary = (cell.x + (1 if step.x > 0 else 0)) * cell_size
		next_x = (boundary - start.x) / delta.x
		stride_x = cell_size / absf(delta.x)
	if step.y != 0:
		var boundary = (cell.y + (1 if step.y > 0 else 0)) * cell_size
		next_y = (boundary - start.y) / delta.y
		stride_y = cell_size / absf(delta.y)
	var maximum_steps = absi(destination.x - cell.x) + absi(destination.y - cell.y) + 2
	for i in range(maximum_steps):
		if cell == destination:
			break
		if absf(next_x - next_y) < 0.000001:
			cell += step
			next_x += stride_x
			next_y += stride_y
		elif next_x < next_y:
			cell.x += step.x
			next_x += stride_x
		else:
			cell.y += step.y
			next_y += stride_y
		result.append(cell)
	return result
