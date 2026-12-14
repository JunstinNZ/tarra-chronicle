extends Control
## Plays the opening movie once at startup, then hands off to the title screen.
## Any tap, click or key press skips it.

const TITLE_SCENE := "res://scenes/flow/title_screen.tscn"

## Ignore input for a moment so the tap that launched the app does not skip the movie.
@export_range(0.0, 2.0, 0.05) var skip_guard_seconds: float = 0.4
@export_range(0.05, 2.0, 0.05) var fade_out_seconds: float = 0.35

var _elapsed := 0.0
var _leaving := false

func _ready():
	%Video.bus = &"Music"
	%Video.finished.connect(_go_to_title)
	if DisplayServer.get_name() == "headless" or %Video.stream == null:
		_go_to_title.call_deferred()
		return
	%Video.play()

func _process(delta: float):
	_elapsed += delta

func _input(event: InputEvent):
	if _leaving or _elapsed < skip_guard_seconds: return
	var pressed: bool = (event is InputEventScreenTouch and event.pressed) \
		or (event is InputEventMouseButton and event.pressed) \
		or (event is InputEventKey and event.pressed and not event.echo) \
		or (event is InputEventJoypadButton and event.pressed)
	if pressed:
		get_viewport().set_input_as_handled()
		_go_to_title()

func _go_to_title():
	if _leaving: return
	_leaving = true
	var fade := create_tween()
	fade.tween_property($Fade, "modulate:a", 1.0, fade_out_seconds)
	fade.parallel().tween_property(%Video, "volume_db", -40.0, fade_out_seconds)
	fade.tween_callback(func():
		%Video.stop()
		get_tree().change_scene_to_file(TITLE_SCENE))
