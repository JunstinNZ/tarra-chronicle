@tool
extends Node

@export_range(8.0, 60.0, 2.0) var screen_margin: float = 20.0
## Left/right gap around the board only (HUD keeps screen_margin). 0 = edge to edge.
@export_range(0.0, 60.0, 1.0) var board_side_margin: float = 0.0
@export_range(160.0, 360.0, 2.0) var header_height: float = 176.0
@export_range(0.0, 1.0, 0.05) var vertical_alignment: float = 0.3
var _signature := ""
func _ready():
	get_viewport().size_changed.connect(apply_layout)
	apply_layout.call_deferred()
func place(path: String, position: Vector2, extent: Vector2) -> void:
	# Tool scripts can run while an instanced scene is being reloaded.
	var control = get_parent().get_node_or_null(path) as Control
	if control == null: return
	control.position = position
	control.size = extent
func _process(_delta: float):
	var board = get_parent().get_node_or_null("Battlefield/Board")
	if board == null: return
	var hud = get_parent().get_node_or_null("BattleHUD/Layout")
	var signature := str([hud.get_instance_id() if hud else 0, hud.get_child_count() if hud else 0, get_viewport().get_visible_rect().size,screen_margin,board_side_margin,header_height,vertical_alignment,board.get("columns"),board.get("rows"),board.get("cell_size")])
	if signature != _signature:
		_signature = signature
		apply_layout()
func apply_layout() -> void:
	var battle = get_parent()
	if battle == null or not is_inside_tree(): return
	var field = battle.get_node_or_null("Battlefield") as Node2D
	if field == null: return
	var board = battle.get_node_or_null("Battlefield/Board")
	if board == null or not board.is_node_ready(): return
	var cell = board.get("cell_size")
	if not (typeof(cell) in [TYPE_INT,TYPE_FLOAT]) or cell <= 0: return
	var columns = board.get("columns")
	var rows = board.get("rows")
	if typeof(columns) != TYPE_INT or typeof(rows) != TYPE_INT or columns <= 0 or rows <= 0: return
	var viewport_size := get_viewport().get_visible_rect().size
	# The editor viewport may not yet have adopted project dimensions.
	if Engine.is_editor_hint(): viewport_size = Vector2(720,1280)
	var top := screen_margin
	var bottom := screen_margin
	if OS.get_name() in ["Android","iOS"]:
		var safe := DisplayServer.get_display_safe_area()
		var screen := DisplayServer.screen_get_size()
		if screen.y > 0 and safe.size.y > 0:
			top = maxf(top,float(safe.position.y)/screen.y*viewport_size.y)
			bottom = maxf(bottom,float(screen.y-safe.end.y)/screen.y*viewport_size.y)
	var field_extent := Vector2(board.columns,board.rows)*float(cell)
	var tutorial_panel = battle.get_node_or_null("TutorialOverlay/Panel") as Control
	var tutorial_height := 220.0
	if tutorial_panel!=null:
		tutorial_panel.size.x = viewport_size.x-screen_margin*2
		tutorial_height = maxf(tutorial_height,tutorial_panel.get_combined_minimum_size().y)
	var tutorial_extra := tutorial_height+16.0 if not Engine.is_editor_hint() and battle.active_stage!=null and battle.active_stage.is_tutorial else 0.0
	var reserved := header_height+tutorial_extra
	var free_height := viewport_size.y-top-bottom-reserved
	var ratio := minf((viewport_size.x-board_side_margin*2)/field_extent.x,free_height/field_extent.y)
	var origin := Vector2((viewport_size.x-field_extent.x*ratio)/2,top+reserved+(free_height-field_extent.y*ratio)*vertical_alignment)
	field.scale = Vector2.ONE*ratio
	field.position = origin
	if not Engine.is_editor_hint(): battle._field_origin = origin
	var frame = field.get_node_or_null("BoardFrame") as Control
	if frame != null:
		# Ornate rim sits in the side margin and overlaps only the outer edge of the board.
		var pad := 14.0/ratio
		frame.position = -Vector2.ONE*pad
		frame.size = field_extent+Vector2.ONE*pad*2
		for crest_name in ["TopCrest","BottomCrest"]:
			var crest = frame.get_node_or_null(crest_name) as Control
			if crest == null: continue
			crest.size = Vector2(128,48)
			var band_y: float = 10.0 if crest_name == "TopCrest" else frame.size.y-10.0
			crest.position = Vector2((frame.size.x-crest.size.x)/2,band_y-crest.size.y/2)
	place("Background",Vector2.ZERO,viewport_size)
	var backdrop = battle.get_node_or_null("Background") as Control
	if backdrop != null and backdrop.material is ShaderMaterial:
		backdrop.material.set_shader_parameter("board_rect",Vector4(origin.x/viewport_size.x,origin.y/viewport_size.y,field_extent.x*ratio/viewport_size.x,field_extent.y*ratio/viewport_size.y))
	var width := viewport_size.x-screen_margin*2
	place("TutorialOverlay/Panel",Vector2(screen_margin,top+80),Vector2(width,tutorial_height))
	place("BattleHUD/Layout/Header",Vector2(screen_margin,top),Vector2(width,106))
	place("BattleHUD/Layout/Header/Title",Vector2(0,27),Vector2(width-220,44))
	place("BattleHUD/Layout/Header/TitlePlaque",Vector2(-14,-12),Vector2(width-196,92))
	var status_y := origin.y - 54.0
	place("BattleHUD/Layout/Header/Counters",Vector2(8,status_y-top),Vector2(width*0.5-20,36))
	place("BattleHUD/Layout/Header/CounterPlaque",Vector2(-6,status_y-top-4),Vector2(width*0.5-8,44))
	var timer_width := minf(260.0,width*0.45)
	var timer_left := viewport_size.x-screen_margin-timer_width
	place("BattleRewards/Wallet",Vector2(timer_left+34,status_y-34),Vector2(timer_width-34,30))
	place("BattleHUD/Layout/TimerGroove",Vector2(timer_left+34,status_y+5),Vector2(timer_width-34,24))
	place("BattleHUD/Layout/MoveTimer",Vector2(timer_left+46,status_y+11),Vector2(timer_width-50,12))
	place("BattleHUD/Layout/TimerDial",Vector2(timer_left,status_y-5),Vector2(44,44))
	place("BattleHUD/Layout/TimerText",Vector2(timer_left,status_y-5),Vector2(44,44))
	var groove = battle.get_node_or_null("BattleHUD/Layout/TimerGroove") as Control
	if groove != null and groove.material is ShaderMaterial:
		groove.material.set_shader_parameter("groove_size",groove.size)
	place("BattleHUD/Layout/Warning",Vector2(screen_margin,origin.y-94),Vector2(width-timer_width-16,24))
	place("BattleHUD/Layout/Message",Vector2(screen_margin,top+86),Vector2(width,42))

	var hud_node = battle.get_node_or_null("BattleHUD")
	if hud_node != null and hud_node.has_method("fit_plaques"): hud_node.fit_plaques()
	place("BattleHUD/Layout/NextStage",Vector2(screen_margin+width*0.2,viewport_size.y*0.46),Vector2(width*0.6,72))


