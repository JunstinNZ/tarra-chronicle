@tool
class_name TerrainPlacement
extends Resource

enum Kind { ROCK, WATER, FOREST, SWAMP, LAVA }
@export var kind: Kind = Kind.ROCK
@export var cell: Vector2i = Vector2i.ZERO
@export var texture: Texture2D
@export var blocks_movement: bool = false
