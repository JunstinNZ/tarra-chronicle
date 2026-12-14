extends Node2D
var _state: Array = []
func _process(_delta: float):
	var battle = get_parent().get_parent()
	if not is_instance_valid(battle.tutorial): return
	var state: Array = [battle.tutorial.active(), battle.tutorial.complete, battle.wave, battle.board.cell_size]
	if state != _state:
		_state = state
		queue_redraw()
func _draw():
	var battle = get_parent().get_parent()
	if not is_instance_valid(battle.tutorial) or not battle.tutorial.active() or battle.tutorial.complete: return
	var data: WaveDefinition = battle.waves[battle.wave-1]
	var cell: float = battle.board.cell_size
	var rect := Rect2(Vector2(data.tutorial_goal)*cell+Vector2.ONE*4,Vector2.ONE*(cell-8))
	draw_style_box(_box(),rect)
	draw_circle(rect.get_center(),cell*0.21,Color(0.6,1,0.8,0.85),false,3)
func _box() -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = Color(0.2,0.9,0.6,0.3)
	box.set_border_width_all(3)
	box.border_color = Color(0.6,1,0.8,0.9)
	return box
