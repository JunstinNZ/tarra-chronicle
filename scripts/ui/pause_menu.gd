extends CanvasLayer
const SafeArea = preload("res://scripts/ui/safe_area.gd")
@export var camp_mode: bool = false
## Opens this menu when a phone app goes to the background (call, notification, home swipe).
@export var pause_when_backgrounded: bool = true

@onready var battle = get_parent()
@onready var overlay = $Overlay
@onready var body = $Overlay/Panel/Margin/Body
var owns_pause := false
var _last_speed_request: int = -10000

func _ready():
	$PauseButton.pressed.connect(open)
	$SpeedButton.pressed.connect(_toggle_speed)
	body.get_node("Resume").pressed.connect(close)
	body.get_node("Restart").pressed.connect(restart)
	body.get_node("TitleScreen").pressed.connect(func(): close(); GameSession.to_title())
	var audio = battle.get_node("Audio")
	var settings = body.get_node("Tabs/Audio")
	settings.get_node("Music").value = audio.music_volume * 100
	settings.get_node("Effects").value = audio.effects_volume * 100
	settings.get_node("Music").value_changed.connect(audio.set_volume.bind(true))
	settings.get_node("Effects").value_changed.connect(audio.set_volume.bind(false))
	var language = settings.get_node("Language")
	for index in range(LanguageSettings.SUPPORTED.size()): language.add_item(LanguageSettings.NATIVE_NAMES[index],index)
	language.get_popup().add_theme_font_size_override("font_size",28)
	language.get_popup().add_theme_constant_override("v_separation",18)
	language.item_selected.connect(func(index): LanguageSettings.set_language(LanguageSettings.SUPPORTED[index]))
	LanguageSettings.language_changed.connect(_refresh_language)
	_refresh_language()
	get_viewport().size_changed.connect(layout)
	layout()
	if camp_mode:
		$PauseButton.hide()
		$SpeedButton.hide()
		body.get_node("Restart").hide()

func _refresh_language():
	var tabs = body.get_node("Tabs")
	tabs.set_tab_title(0,tr("Options"))
	tabs.set_tab_title(1,tr("Help"))
	body.get_node("Tabs/Audio/Language").select(maxi(0,LanguageSettings.SUPPORTED.find(LanguageSettings.language)))

func _process(_delta):
	layout()

func layout():
	var extent = get_viewport().get_visible_rect().size
	var inset := SafeArea.insets(get_viewport())
	var usable_height: float = extent.y - inset.top - inset.bottom
	var panel = $Overlay/Panel
	panel.size = Vector2(minf(680, extent.x - 40), minf(1040, usable_height - 64))
	panel.position = Vector2((extent.x - panel.size.x) / 2, inset.top + (usable_height - panel.size.y) / 2)
	var header = battle.get_node_or_null("BattleHUD/Layout/Header")
	if header != null:
		$PauseButton.size = Vector2(72,72)
		$SpeedButton.size = Vector2(72,72)
		$PauseButton.position = Vector2(extent.x - 92, header.position.y)
		$SpeedButton.position = Vector2(extent.x - 176, header.position.y)

func _notification(what):
	if what != NOTIFICATION_APPLICATION_FOCUS_OUT and what != NOTIFICATION_APPLICATION_PAUSED: return
	# Desktop windows losing focus keep running; only phones auto-pause.
	if not pause_when_backgrounded or camp_mode or owns_pause or not OS.has_feature("mobile"): return
	if not is_inside_tree() or GameSession.loading or battle == null or not is_instance_valid(battle): return
	if battle.unit_details.is_open(): return
	open()

func _toggle_speed():
	if camp_mode: return
	if owns_pause or battle.unit_details.is_open(): return
	# A native touch may also arrive as an emulated mouse/button press.
	var now = Time.get_ticks_msec()
	if now - _last_speed_request < 180: return
	_last_speed_request = now
	battle.set_battle_speed(float(int(battle.battle_speed)%3+1))

func _input(event):
	if GameSession.loading: return
	if camp_mode and battle.get_node("Dialog").visible: return
	if event is InputEventScreenTouch and event.pressed and not owns_pause and not battle.unit_details.is_open():
		if $SpeedButton.is_visible_in_tree() and $SpeedButton.get_global_rect().has_point(event.position):
			_toggle_speed()
			get_viewport().set_input_as_handled()
			return
	if event is InputEventKey and event.keycode == KEY_ESCAPE and event.pressed and not event.echo:
		if owns_pause: close()
		elif battle.unit_details.is_open(): battle.unit_details.close()
		else: open()
		get_viewport().set_input_as_handled()

func open():
	if owns_pause: return
	if not camp_mode:
		battle.cancel_drag_for_pause()
		body.get_node("Restart").disabled = battle.busy
	overlay.show()
	layout()
	owns_pause = true
	get_tree().paused = true

func close():
	overlay.hide()
	if owns_pause: get_tree().paused = false
	owns_pause = false

func restart():
	if camp_mode: return
	if battle.busy: return
	close()
	battle._restart(false)

func _exit_tree():
	if owns_pause: get_tree().paused = false
