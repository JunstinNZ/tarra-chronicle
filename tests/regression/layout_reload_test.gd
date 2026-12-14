extends SceneTree
var failures := 0
func check(ok: bool, label: String):
 if not ok: failures += 1; push_error(label)
func _initialize(): call_deferred("run")
func run():
 var game = load("res://scenes/battle/battle.tscn").instantiate()
 game.progression_enabled = false
 game.advanced_ai_enabled = false
 root.add_child(game)
 await process_frame
 var layout = game.get_node("BattleLayout")
 var parent = game.get_node("BattleHUD/Layout")
 var legend = parent.get_node("TimerText")
 var expected = legend.position
 parent.remove_child(legend)
 for i in range(100): layout.apply_layout()
 await process_frame
 check(not parent.has_node("TimerText"), "Reload fixture actually removes the missing node")
 legend.position = Vector2(-999,-999)
 parent.add_child(legend)
 await process_frame
 check(legend.position == expected, "Restored HUD node automatically receives layout again")
 var hud = game.get_node("BattleHUD")
 game.remove_child(hud)
 for i in range(100): layout.apply_layout()
 game.add_child(hud)
 await process_frame
 check(parent.get_node("TimerText").position == expected, "Entire HUD reload is safe")
 game.queue_free()
 await process_frame
 print("LAYOUT RELOAD: %d failures" % failures)
 quit(1 if failures else 0)
