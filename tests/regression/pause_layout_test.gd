extends SceneTree
var failures := 0
func check(ok: bool, message: String):
 if not ok: failures += 1; push_error(message)
func _initialize(): run.call_deferred()
func run():
 var language=root.get_node("LanguageSettings")
 var game=load("res://scenes/battle/battle.tscn").instantiate()
 game.progression_enabled=false
 root.add_child(game)
 await process_frame
 var menu=game.get_node("PauseMenu")
 menu.open()
 for extent in [Vector2i(720,1280),Vector2i(720,1560),Vector2i(960,1280)]:
  root.size=extent
  for locale in ["en","ko"]:
   language.set_language(locale,false)
   menu.body.get_node("Tabs").current_tab=0
   for i in range(4):await process_frame
   var pause_button: Button=menu.get_node("PauseButton")
   var speed_button: Button=menu.get_node("SpeedButton")
   check(pause_button.size==Vector2(72,72) and speed_button.size==pause_button.size,"Header buttons share one square footprint")
   check(pause_button.position.y==speed_button.position.y and is_equal_approx(pause_button.position.x-speed_button.get_rect().end.x,12),"Header buttons align with a consistent gap")
   for speed in [1.0,2.0,3.0]:
    game.set_battle_speed(speed)
    menu.layout()
    check(speed_button.size==pause_button.size,"All speed labels retain the same square")
   var panel=menu.get_node("Overlay/Panel")
   var area=panel.get_global_rect().grow(-20)
   for name in ["Restart","Resume","TitleScreen","Tabs/Audio/Language"]:
    var control=menu.body.get_node(name)
    check(control.get_theme_font_size("font_size")==28,"Pause selection/action label size is consistent")
    check(control.size.y>=80,"Pause buttons retain mobile touch height")
    check(area.encloses(control.get_global_rect()),"Full button border fits inside panel padding")
    check(control.get_theme_font("font").get_string_size(control.text,HORIZONTAL_ALIGNMENT_LEFT,-1,28).x<control.size.x-40,"Translated label fits button content")
   check(menu.body.get_node("Tabs").get_tab_bar().get_theme_font_size("font_size")==28,"Tab font matches buttons")
   check(menu.body.get_node("Tabs/Audio/Language").get_popup().get_theme_font_size("font_size")==28,"Dropdown entries match selector")
   menu.body.get_node("Tabs").current_tab=1
   for i in range(3):await process_frame
   check(area.encloses(menu.body.get_node("TitleScreen").get_global_rect()),"Help tab keeps action buttons within panel")
 menu.close()
 game.queue_free()
 await process_frame
 print("PAUSE BUTTON FONTS / MOBILE BOUNDS / EN-KO: %d failures" % failures)
 quit(1 if failures else 0)
