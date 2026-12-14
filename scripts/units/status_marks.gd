extends Control

@export_range(12.0, 28.0, 1.0) var mark_size: float = 20.0
@export_range(0.6, 2.0, 0.1) var cycle_seconds: float = 1.1
@export_range(0.2, 0.8, 0.05) var minimum_opacity: float = 0.55
const RULES = preload("res://scripts/units/status_mark_rules.gd")
const ICONS = {
	"physical_up":preload("res://assets/ui/icons/status/physical_up.svg"),
	"magical_up":preload("res://assets/ui/icons/status/magical_up.svg"),
	"regeneration":preload("res://assets/ui/icons/status/regeneration.svg"),
	"immunity":preload("res://assets/ui/icons/status/immunity.svg"),
	"burn":preload("res://assets/ui/icons/status/burn.svg"),
	"stun":preload("res://assets/ui/icons/status/stun.svg"),
	"fear":preload("res://assets/ui/icons/status/fear.svg"),
	"domination":preload("res://assets/ui/icons/status/domination.svg"),
	"poison":preload("res://assets/ui/icons/status/poison.svg")
}
var marks: Array = []
var age: float = 0.0

func sync(model: Dictionary, temporary: Array = []):
	var next: Array = RULES.collect(model,temporary)
	if next != marks:
		var previous := current_mark()
		var phase := fposmod(age,cycle_seconds)
		marks = next
		age = float(maxi(0,marks.find(previous)))*cycle_seconds+phase if previous in marks else 0.0
	visible = not marks.is_empty()
	set_process(visible)
	queue_redraw()

func current_mark() -> String:
	return "" if marks.is_empty() else str(marks[int(floor(age/cycle_seconds))%marks.size()])

func pulse_opacity() -> float:
	# Switch at the dimmest point; the shape never disappears completely.
	return lerpf(minimum_opacity,1.0,sin(PI*fposmod(age,cycle_seconds)/cycle_seconds))

func _process(delta: float):
	age += delta
	queue_redraw()

func _draw():
	var key := current_mark()
	if key.is_empty(): return
	var texture: Texture2D = ICONS[key]
	var rect := Rect2(Vector2.ZERO,Vector2.ONE*mark_size)
	draw_texture_rect(texture,Rect2(Vector2(1,1.5),rect.size),false,Color(0.015,0.025,0.03,pulse_opacity()*0.9))
	draw_texture_rect(texture,rect,false,Color(1,1,1,pulse_opacity()))
