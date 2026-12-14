extends CanvasLayer

# Public requests for battle/debug entry points; no bottom controls are rendered.
signal undo_requested
signal restart_requested
signal boss_practice_requested
signal inspect_requested(unit_id: int)
signal next_stage_requested
var inspection_open: bool = false
var _display_state: Array = []

func _ready():
	$Layout/NextStage.pressed.connect(func(): next_stage_requested.emit())

func update_state(title: String, wave: int, _wave_count: int, turn: int, message: String, boss_warning: String, busy: bool, dragging: bool, remaining: float, move_time: float, _models: Array, ended: bool = false):
	var state: Array = [title, wave, turn, message, boss_warning, busy, dragging, remaining if dragging else move_time, move_time, ended, TranslationServer.get_locale()]
	if state == _display_state: return
	_display_state = state
	$Layout/Header/Title.text = tr(title)
	$Layout/Header/Counters/Wave.text = GameText.text("WAVE %02d") % wave
	$Layout/Header/Counters/Turn.text = GameText.text("TURN %02d /") % turn
	$Layout/Warning.text = boss_warning
	$Layout/Warning.tooltip_text = boss_warning
	$Layout/Warning.visible = not ended
	$Layout/MoveTimer.max_value = move_time
	$Layout/MoveTimer.value = 0.0 if ended or busy else (remaining if dragging else move_time)
	var timer_text = get_node_or_null("Layout/TimerText")
	if timer_text != null:
		timer_text.text = "0" if ended else ("…" if busy else str(ceili(maxf(0.0,remaining if dragging else move_time))))
		timer_text.tooltip_text = GameText.text("DONE") if ended else (GameText.text("WAIT") if busy else GameText.text("%.1fs") % (remaining if dragging else move_time))
		timer_text.modulate = Color("ffb08c") if dragging and remaining <= 1.5 else Color.WHITE
	$Layout/MoveTimer.modulate = Color("e97353") if dragging and remaining <= 1.5 else Color.WHITE
	$Layout/Message.text = tr(message)
	$Layout/Message.visible = ended
	fit_plaques()

# Size the decorative header plaques to their current (localized) text.
func fit_plaques():
	var title := get_node_or_null("Layout/Header/Title") as Label
	var title_plaque := get_node_or_null("Layout/Header/TitlePlaque") as Control
	if title != null and title_plaque != null:
		var font := title.get_theme_font("font")
		var text_width := font.get_string_size(title.text,HORIZONTAL_ALIGNMENT_LEFT,-1,title.get_theme_font_size("font_size")).x
		title_plaque.size.x = clampf(text_width+44.0,260.0,title.position.x+title.size.x+24.0)
	var counters := get_node_or_null("Layout/Header/Counters") as Control
	var counter_plaque := get_node_or_null("Layout/Header/CounterPlaque") as Control
	if counters != null and counter_plaque != null:
		counter_plaque.size.x = clampf(counters.get_combined_minimum_size().x+30.0,160.0,counters.size.x+14.0)

# Keep debug callers on the same signal-based interface as visible HUD controls.
func request_undo():
	undo_requested.emit()

func request_restart():
	restart_requested.emit()

func request_boss_practice():
	boss_practice_requested.emit()

func request_inspection(unit_id: int):
	inspect_requested.emit(unit_id)
