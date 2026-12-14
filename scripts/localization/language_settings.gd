extends Node

signal language_changed
const SETTINGS_PATH = "user://preferences.cfg"
const SUPPORTED = ["en", "ko", "zh_TW", "es", "pt_BR"]
const NATIVE_NAMES = ["English", "한국어", "繁體中文", "Español", "Português (Brasil)"]
var language: String = "en"

func cycle_language():
	set_language(SUPPORTED[(SUPPORTED.find(language)+1)%SUPPORTED.size()])

func display_name() -> String:
	return NATIVE_NAMES[maxi(0,SUPPORTED.find(language))]

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	load_preferences()

func load_preferences():
	var config := ConfigFile.new()
	config.load(SETTINGS_PATH)
	var saved := str(config.get_value("interface","language","en"))
	set_language(saved if saved in SUPPORTED else "en",false)

func set_language(value: String, persist: bool = true) -> bool:
	if value not in SUPPORTED: return false
	language = value
	TranslationServer.set_locale(language)
	if persist:
		var config := ConfigFile.new()
		config.load(SETTINGS_PATH)
		config.set_value("interface","language",language)
		if config.save(SETTINGS_PATH) != OK:
			push_warning("Could not save language preference.")
	language_changed.emit()
	return true
