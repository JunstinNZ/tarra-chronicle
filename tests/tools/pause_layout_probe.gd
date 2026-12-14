extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var game = load("res://scenes/battle/battle.tscn").instantiate()
 root.add_child(game)
 await process_frame
 var menu = game.get_node("PauseMenu")
 menu.open()
 await process_frame
 for path in ["Overlay", "Overlay/Panel", "Overlay/Panel/Margin", "Overlay/Panel/Margin/Body", "Overlay/Panel/Margin/Body/Tabs", "Overlay/Panel/Margin/Body/Tabs/Battle Log", "Overlay/Panel/Margin/Body/Tabs/Audio"]:
  var node = menu.get_node(path)
  print(path, " position=",node.position," size=",node.size," min=",node.get_combined_minimum_size())
 print("viewport=",root.get_visible_rect())
 quit()
