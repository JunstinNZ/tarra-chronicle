extends RefCounted

const NAMES = ["Corners","Left Flank","Right Flank","Top and Bottom","Surround Allies"]

static func choose(mask: int, rng: RandomNumberGenerator) -> int:
	var enabled: Array[int] = []
	for index in range(NAMES.size()):
		if mask & (1 << index): enabled.append(index)
	return -1 if enabled.is_empty() else enabled[rng.randi_range(0,enabled.size()-1)]

static func preferred(pattern: int, index: int, count: int, columns: int, rows: int, footprint: int, allies: Array, variant: int) -> Vector2i:
	var limit := Vector2i(columns-footprint,rows-footprint)
	# Leave a cell outside the rank for pincers instead of trapping every foe on edges.
	var low := Vector2i(1 if limit.x>=2 else 0,1 if limit.y>=2 else 0)
	var high := limit-low
	var span := high-low
	var step := index if variant%2==0 else count-1-index
	var result := Vector2i.ZERO
	match pattern:
		0:
			var corners: Array[Vector2i] = [low,Vector2i(high.x,low.y),high,Vector2i(low.x,high.y)]
			result = corners[(step+variant)%4]
		1,2:
			# Distributed vertical ranks, including a second file for crowded waves.
			var ranks := mini(count,span.y+1)
			var rank := step%ranks
			var y := low.y+roundi(float(rank)*span.y/maxi(1,ranks-1))
			if count==1: y=low.y+variant%(span.y+1)
			var file := mini(1,floori(float(step)/float(ranks)))
			result = Vector2i(low.x+file if pattern==1 else high.x-file,y)
		3:
			var side := (step+variant)%2
			var rank := floori(float(step)/2.0)
			var ranks := ceili(float(count)/2.0)
			result = Vector2i(low.x+roundi(float(rank)*span.x/maxi(1,ranks-1)),low.y if side==0 else high.y)
			if count==1: result.x=low.x+variant%(span.x+1)
		4:
			var center := Vector2(columns-1,rows-1)*0.5
			if not allies.is_empty():
				center = Vector2.ZERO
				for ally in allies: center += Vector2(ally.p)+Vector2.ONE*float(ally.size-1)*0.5
				center /= allies.size()
			# The ring follows this wave's actual party, not the initial party setup.
			var angle := TAU*(float(step)/maxi(1,count)+float(variant)/8.0)
			var point := center+Vector2.from_angle(angle)*Vector2(2.4,2.2)-Vector2.ONE*float(footprint-1)*0.5
			result = Vector2i(roundi(point.x),roundi(point.y))
	return result.clamp(low,high)
