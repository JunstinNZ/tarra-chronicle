extends Node

@export_range(0.05, 3.0, 0.05) var fade_out_seconds: float = 0.65
@export_range(0.05, 3.0, 0.05) var fade_in_seconds: float = 0.9
var pending: AudioStream
var phase: StringName = &"idle"
var transition: Tween
var gain: float = 0.0:
	set(value):
		gain = clampf(value,0.0,1.0)
		if is_node_ready(): $Player.volume_db = linear_to_db(maxf(0.0001,gain))

func _ready():
	$Player.bus = &"Music"
	gain = 0.0

func play_track(stream: AudioStream):
	if phase == &"out":
		pending = stream
		return
	if stream == $Player.stream: return
	pending = stream
	if transition != null: transition.kill()
	if $Player.stream == null or gain <= 0.001:
		_start_pending()
	else:
		phase = &"out"
		transition = create_tween()
		transition.tween_property(self,"gain",0.0,fade_out_seconds)
		transition.tween_callback(_start_pending)

func _start_pending():
	$Player.stop()
	$Player.stream = pending
	gain = 0.0
	if pending == null:
		phase = &"idle"
		return
	if DisplayServer.get_name() != "headless": $Player.play()
	phase = &"in"
	transition = create_tween()
	transition.tween_property(self,"gain",1.0,fade_in_seconds)
	transition.tween_callback(func(): phase = &"idle")
