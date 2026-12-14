extends Control
const SafeArea = preload("res://scripts/ui/safe_area.gd")

@onready var menu = $Margin/Center/Menu
func _ready():
	_start_music()
	menu.get_node("NewGame").pressed.connect(_new_game)
	menu.get_node("Continue").pressed.connect(GameSession.continue_game)
	menu.get_node("Tutorial").pressed.connect(func(): GameSession.launch(0,true))
	menu.get_node("Language").pressed.connect(LanguageSettings.cycle_language)
	menu.get_node("Quit").pressed.connect(func(): get_tree().quit())
	$Confirm/Center/Panel/Body/Start.pressed.connect(_confirm_new_game)
	$Confirm/Center/Panel/Body/Cancel.pressed.connect(_cancel_new_game)
	LanguageSettings.language_changed.connect(_refresh)
	get_viewport().size_changed.connect(_layout)
	_add_version_label()
	_layout()
	_refresh()
	$Background.modulate.a = 0.0
	create_tween().tween_property($Background,"modulate:a",1.0,0.65)

func _new_game():
	if GameSession.has_save():
		$Confirm.show()
		$Confirm/Center/Panel/Body/Start.disabled = false
		$Confirm/Center/Panel/Body/Cancel.grab_focus()
	else: GameSession.new_game()

func _refresh():
	var can_continue := GameSession.has_save()
	menu.get_node("Continue").visible = can_continue
	menu.get_node("Continue").disabled = not can_continue
	menu.get_node("Language").text = tr("Language")+" · "+LanguageSettings.display_name()
	var data: Dictionary = GameSession.saved_data()
	var completed: int = data.get("cleared",[]).size()
	menu.get_node("Progress").text = tr("Stages cleared: %d / 5") % completed if GameSession.has_save() else tr("A new journey awaits.")
	$Confirm/Center/Panel/Body/Message.text = tr("Start a new journey? This replaces saved levels, gold, skills and stage progress.")
	if $Confirm.visible: $Confirm/Center/Panel/Body/Cancel.grab_focus()
	elif GameSession.has_save(): menu.get_node("Continue").grab_focus()
	else: menu.get_node("NewGame").grab_focus()
	_layout()

func _layout():
	var extent := get_viewport_rect().size
	var inset := SafeArea.insets(get_viewport())
	var width := minf(600,extent.x-64)
	var gap := 12.0
	var row := 80.0
	var height := 3*row+2*gap+38
	menu.position = Vector2((extent.x-width)/2,extent.y-height-SafeArea.padded(28.0,inset.bottom,12.0))
	menu.size = Vector2(width,height)
	menu.get_node("Progress").position = Vector2.ZERO
	menu.get_node("Progress").size = Vector2(width,26)
	var primary: Button = menu.get_node("Continue" if GameSession.has_save() else "NewGame")
	primary.position = Vector2(0,38)
	primary.size = Vector2(width,row)
	var names := ["NewGame","Tutorial","Language","Quit"] if GameSession.has_save() else ["Tutorial","Language","Quit"]
	# iOS apps must not offer a Quit control (App Store guideline); the system handles leaving the app.
	if OS.get_name() == "iOS":
		names.erase("Quit")
		menu.get_node("Quit").hide()
	for index in range(names.size()):
		var button: Button = menu.get_node(names[index])
		var line := floori(index/2.0)+1
		var full := names.size()==3 and index==2
		button.position = Vector2(0 if full else (index%2)*(width+gap)/2,38+line*(row+gap))
		button.size = Vector2(width if full else (width-gap)/2,row)
		button.add_theme_font_size_override("font_size",22)
	primary.add_theme_font_size_override("font_size",26)
	$Shade.position = Vector2(0,menu.position.y-12)
	$Shade.size = Vector2(extent.x,height+40)
	var version_label := get_node_or_null("VersionLabel") as Label
	if version_label:
		version_label.size = Vector2(240,20)
		version_label.position = Vector2(extent.x-version_label.size.x-maxf(12.0,inset.right),extent.y-version_label.size.y-maxf(6.0,inset.bottom))
	$Confirm/Center/Panel.custom_minimum_size.x = minf(600,get_viewport_rect().size.x-48)

func _cancel_new_game():
	$Confirm.hide()
	menu.get_node("NewGame").grab_focus()

func _confirm_new_game():
	$Confirm/Center/Panel/Body/Start.disabled = true
	GameSession.new_game()

func _unhandled_key_input(event: InputEvent):
	if $Confirm.visible and event.is_action_pressed("ui_cancel"):
		_cancel_new_game()
		get_viewport().set_input_as_handled()

func _start_music():
	var bus := AudioServer.get_bus_index("Music")
	if bus < 0:
		AudioServer.add_bus()
		bus = AudioServer.bus_count-1
		AudioServer.set_bus_name(bus,"Music")
	$Music.bus = &"Music"
	var settings := ConfigFile.new()
	var volume := 0.45
	if settings.load("user://audio_settings.cfg") == OK:
		volume = clampf(float(settings.get_value("audio","music",volume)),0.0,1.0)
	AudioServer.set_bus_volume_db(bus,linear_to_db(maxf(0.0001,volume)))
	AudioServer.set_bus_mute(bus,volume == 0.0)
	MusicDirector.play_track($Music.stream)

# Small build tag so testers can report which version they played.
func _add_version_label():
	var label := Label.new()
	label.name = "VersionLabel"
	label.text = "v" + str(ProjectSettings.get_setting("application/config/version","0.0.0"))
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size",14)
	label.modulate = Color(1,1,1,0.55)
	add_child(label)
