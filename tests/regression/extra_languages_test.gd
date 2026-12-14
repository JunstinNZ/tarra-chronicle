extends SceneTree
var failures := 0
var checks := 0
func check(ok: bool,label: String):
 checks+=1
 if not ok:
  failures+=1
  push_error(label)
func _initialize(): run.call_deferred()
func run():
 var settings=root.get_node("LanguageSettings")
 var b=load("res://scenes/battle/battle.tscn").instantiate()
 b.progression_enabled=false
 b.resume_campaign=false
 root.add_child(b)
 await process_frame
 b._process(0.0)
 b.set_process(false)
 var expected={"zh_TW":"選項","es":"Opciones","pt_BR":"Opções"}
 var ko: Translation=load("res://assets/localization/ko.po")
 var tc: Font=load("res://assets/fonts/NotoSansTC.ttf")
 var latin: Font=load("res://assets/fonts/Pretendard-Regular.otf")
 var glyphs: Dictionary={}
 var original=b.units.duplicate(true)
 var rng_state: int=b.rng.state
 var menu=b.get_node("PauseMenu")
 var selector=menu.body.get_node("Tabs/Audio/Language")
 check(selector.item_count==5,"Pause offers all five languages")
 for locale in ["zh_TW","es","pt_BR"]:
  check(settings.set_language(locale),"New locale is accepted and persisted")
  await process_frame
  check(GameText.text("Options")==expected[locale],"Registered locale is used instead of English fallback")
  check(selector.selected==settings.SUPPORTED.find(locale),"Selector follows locale")
  var translation: Translation=load("res://assets/localization/"+locale+".po")
  check(translation.locale==locale,"PO locale matches its language selector")
  check(translation.get_message_list().size()==ko.get_message_list().size(),"New locale covers every existing Korean source key")
  for key in ko.get_message_list():
   var value: String=translation.get_message(key)
   check(not value.is_empty(),"No untranslated entries in "+locale)
   for letter in value:
    var code:=letter.unicode_at(0)
    if code<32 or glyphs.has(str(locale)+letter): continue
    glyphs[str(locale)+letter]=true
    check(tc.has_char(code) if locale=="zh_TW" else latin.has_char(code),"Bundled font covers "+locale+" U+%04X" % code)
  menu.open()
  check(paused,"Pause stays active when changing languages")
  selector.item_selected.emit(settings.SUPPORTED.find(locale))
  check(settings.language==locale and paused,"Language selection works inside paused menu")
  menu.close()
  var config:=ConfigFile.new()
  config.load(settings.SETTINGS_PATH)
  check(config.get_value("interface","language")==locale,"Language survives saved settings")
  settings.language="en"
  settings.load_preferences()
  check(settings.language==locale,"Preference reload restores new locale")
  b._show_unit_details(0)
  check(b.unit_details.content.get_node("Header/Identity/Name").text==GameText.text("Kain"),"Unit names translate immediately")
  b.unit_details.close()
 check(b.units==original and b.rng.state==rng_state,"Language changes preserve all combat state and RNG")
 settings.set_language("en",false)
 for locale in ["ko","zh_TW","es","pt_BR","en"]:
  settings.cycle_language()
  check(settings.language==locale,"Title language cycling reaches every supported locale")
 b.queue_free()
 await process_frame
 await create_timer(0.2).timeout
 print("EXTRA LANGUAGES: %d checks, %d failures" % [checks,failures])
 quit(1 if failures else 0)
