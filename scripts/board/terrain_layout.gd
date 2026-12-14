class_name TerrainLayout
extends RefCounted

static func connected(columns: int, rows: int, blocked: Array) -> bool:
	var open: Array = []
	for y in range(rows):
		for x in range(columns):
			var cell := Vector2i(x,y)
			if cell not in blocked: open.append(cell)
	if open.is_empty(): return false
	var seen: Dictionary = {open[0]:true}
	var queue: Array = [open[0]]
	while not queue.is_empty():
		var cell: Vector2i = queue.pop_front()
		for direction in [Vector2i.UP,Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT]:
			var next: Vector2i = cell+direction
			if next in open and not seen.has(next):
				seen[next] = true
				queue.append(next)
	return seen.size()==open.size()

static func pincer_possible(cell: Vector2i, footprint: int, columns: int, rows: int, blocked: Array) -> bool:
	var bounds := Rect2i(Vector2i.ZERO,Vector2i(columns,rows))
	for lane in range(footprint):
		var left := cell+Vector2i(-1,lane)
		var right := cell+Vector2i(footprint,lane)
		if bounds.has_point(left) and bounds.has_point(right) and left not in blocked and right not in blocked: return true
		var up := cell+Vector2i(lane,-1)
		var down := cell+Vector2i(lane,footprint)
		if bounds.has_point(up) and bounds.has_point(down) and up not in blocked and down not in blocked: return true
	# Match the actual one-cell corner exception in PincerRules.
	if footprint==1 and cell.x in [0,columns-1] and cell.y in [0,rows-1]:
		var horizontal := cell+(Vector2i.RIGHT if cell.x==0 else Vector2i.LEFT)
		var vertical := cell+(Vector2i.DOWN if cell.y==0 else Vector2i.UP)
		return horizontal not in blocked and vertical not in blocked
	return false

static func pincer_safe(columns: int, rows: int, blocked: Array) -> bool:
	for y in range(rows):
		for x in range(columns):
			var cell := Vector2i(x,y)
			if cell not in blocked and not pincer_possible(cell,1,columns,rows,blocked): return false
	# Do not remove the last valid pincer lane from a 2x2 footprint.
	# Existing corner-boss limitations without terrain belong to combat rules.
	for y in range(rows-1):
		for x in range(columns-1):
			var cell := Vector2i(x,y)
			var occupied := false
			for dy in range(2):
				for dx in range(2):
					if cell+Vector2i(dx,dy) in blocked: occupied=true
			if occupied or not pincer_possible(cell,2,columns,rows,[]): continue
			if not pincer_possible(cell,2,columns,rows,blocked): return false
	return true

static func build(stage: StageDefinition, party: Array, columns: int, rows: int, manual_blocks: Array = []) -> Array[TerrainPlacement]:
	var result: Array[TerrainPlacement] = stage.terrain.duplicate()
	if stage.random_rock_template==null or stage.random_rock_count==0: return result
	var reserved: Array = []
	for entry in party: reserved.append(entry.position)
	# Reserve every authored wave's footprint, including all four boss cells.
	for wave in stage.waves:
		for i in range(wave.positions.size()):
			for y in range(wave.enemies[i].footprint):
				for x in range(wave.enemies[i].footprint): reserved.append(wave.positions[i]+Vector2i(x,y))
	var blocked: Array = manual_blocks.duplicate()
	for placement in result:
		reserved.append(placement.cell)
		if placement.blocks_movement: blocked.append(placement.cell)
	var candidates: Array[Vector2i] = []
	for y in range(rows):
		for x in range(columns):
			var cell := Vector2i(x,y)
			if x>0 and y>0 and x<columns-1 and y<rows-1 and cell not in reserved and cell not in blocked: candidates.append(cell)
	var random := RandomNumberGenerator.new()
	if stage.terrain_seed==0: random.randomize()
	else: random.seed = stage.terrain_seed
	for i in range(candidates.size()-1,0,-1):
		var j := random.randi_range(0,i)
		var held := candidates[i]
		candidates[i] = candidates[j]
		candidates[j] = held
	var added := 0
	for cell in candidates:
		if added>=stage.random_rock_count: break
		if not connected(columns,rows,blocked+[cell]): continue
		if not pincer_safe(columns,rows,blocked+[cell]): continue
		var rock := stage.random_rock_template.duplicate() as TerrainPlacement
		rock.kind = TerrainPlacement.Kind.ROCK
		rock.blocks_movement = true
		rock.cell = cell
		result.append(rock)
		blocked.append(cell)
		added+=1
	return result
