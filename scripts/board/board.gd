@tool
extends Node2D

@export_range(1, 16) var columns: int = 6
@export_range(1, 16) var rows: int = 8
@export_range(32, 160) var cell_size: float = 82.0
@export var frame_color: Color = Color("73634a")
@export var landscape_mode: bool = true
@export var grid_color: Color = Color(0.08, 0.15, 0.19, 0.46)
@export var danger_color: Color = Color("e97353")
@export var tile_texture: Texture2D = preload("res://assets/art/boards/stone.png")
@export var blocked_cells: Array[Vector2i] = []
@export var terrain: Array[TerrainPlacement] = []
@export var terrain_piece_scene: PackedScene = preload("res://scenes/board/terrain_piece.tscn")
var _terrain_blocks: Array[Vector2i] = []
var _terrain_signature: String = ""
var danger_cells: Array = []
var elapsed: float = 0.0
# Variant accepts old editor state during script hot reload; validate before comparing.
var _layout_signature = []
var _draw_state: Array = []
var _telegraph_state: Array = []

func _ready():
	_layout_signature = [columns, rows, cell_size, tile_texture,landscape_mode]
	_refresh_tiles()
	apply_terrain(terrain)

func _process(delta):
	elapsed += delta
	var signature = [columns, rows, cell_size, tile_texture,landscape_mode]
	if (not _layout_signature is Array or signature != _layout_signature) and has_node("Tiles"):
		_layout_signature = signature
		_refresh_tiles()
	var terrain_signature := str([cell_size,columns,rows,terrain.map(func(tile): return [tile.kind,tile.cell,tile.texture,tile.blocks_movement] if tile!=null else [])])
	if terrain_signature != _terrain_signature:
		_terrain_signature = terrain_signature
		apply_terrain(terrain)
	var draw_state: Array = [columns, rows, cell_size, landscape_mode, grid_color, frame_color]
	if not _draw_state is Array or draw_state != _draw_state:
		_draw_state = draw_state
		queue_redraw()
	var telegraph_state: Array = [cell_size, danger_color, blocked_cells.duplicate(), danger_cells.duplicate(), _terrain_signature]
	if has_node("Telegraph") and (not danger_cells.is_empty() or not _telegraph_state is Array or telegraph_state != _telegraph_state):
		_telegraph_state = telegraph_state
		$Telegraph.queue_redraw()

func _draw():
	var extent = Vector2(columns, rows) * cell_size
	if landscape_mode:
		var tint = grid_color if grid_color is Color else Color(0.08,0.15,0.19,0.46)
		for x in range(columns+1): draw_line(Vector2(x*cell_size,0),Vector2(x*cell_size,extent.y),tint,1.2,true)
		for y in range(rows+1): draw_line(Vector2(0,y*cell_size),Vector2(extent.x,y*cell_size),tint,1.2,true)
		draw_rect(Rect2(Vector2.ZERO,extent),Color(0.73,0.80,0.75,0.7),false,2.0)
	else:
		draw_rect(Rect2(Vector2(-6, -6), extent + Vector2(12, 12)), frame_color, false, 6)

func _refresh_tiles():
	for tile in $Tiles.get_children():
		tile.visible = false
	for y in range(rows):
		for x in range(columns):
			var tile_name = "Tile_%d_%d" % [x, y]
			var tile = $Tiles.get_node_or_null(tile_name)
			if tile == null:
				tile = TextureRect.new()
				tile.name = tile_name
				tile.mouse_filter = Control.MOUSE_FILTER_IGNORE
				tile.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				$Tiles.add_child(tile)
				if Engine.is_editor_hint():
					tile.owner = self
			tile.visible = true
			tile.texture = tile_texture
			tile.modulate.a = 0.0 if landscape_mode else 1.0
			tile.position = Vector2(x, y) * cell_size + Vector2(2, 2)
			tile.size = Vector2.ONE * (cell_size - 4)

func apply_terrain(placements: Array[TerrainPlacement]):
	for cell in _terrain_blocks: blocked_cells.erase(cell)
	_terrain_blocks.clear()
	terrain = placements.duplicate()
	var layer = get_node_or_null("Terrain")
	if layer==null: return
	for child in layer.get_children():
		layer.remove_child(child)
		child.queue_free()
	for placement in terrain:
		if placement==null or placement.texture==null: continue
		if not Rect2i(Vector2i.ZERO,Vector2i(columns,rows)).has_point(placement.cell): continue
		if placement.blocks_movement and placement.cell not in blocked_cells:
			blocked_cells.append(placement.cell)
			_terrain_blocks.append(placement.cell)
		var tile = terrain_piece_scene.instantiate()
		tile.name = "%s_%d_%d" % [TerrainPlacement.Kind.keys()[placement.kind].capitalize(),placement.cell.x,placement.cell.y]
		tile.position = Vector2(placement.cell)*cell_size
		layer.add_child(tile)
		tile.configure(placement.texture,cell_size)

func has_terrain_art(cell: Vector2i) -> bool:
	return terrain.any(func(tile): return tile!=null and tile.cell==cell and tile.texture!=null)
