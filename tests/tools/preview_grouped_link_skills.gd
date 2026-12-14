extends SceneTree
func _initialize(): run.call_deferred()
func run():
 root.get_node("LanguageSettings").set_language("ko",false)
 var game=load("res://scenes/battle/battle.tscn").instantiate()
 game.progression_enabled=false
 game.resume_campaign=false
 root.add_child(game)
 await process_frame
 var skills: Array=[]
 for n in range(3):skills.append({"caster":"Garr","skill":"Arcane Field"})
 for n in range(3):skills.append({"caster":"Garr","skill":"Arcane Mastery"})
 skills.append({"caster":"Lena","skill":"Axe Mastery"})
 game.attacker_cuts.present([{"owner":game.units[1],"skills":skills},{"owner":game.units[5],"skills":skills}])
 game.attacker_cuts.announce(game.units[5],load("res://data/skills/role_links/mage_1.tres"),game.units[1])
 game.attacker_cuts._process(0.2)
 for n in range(5):await process_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("res://docs/previews/link-grouped-skills-ko.png")
 game.queue_free()
 await process_frame
 await create_timer(0.25).timeout
 quit()
