extends SceneTree
var failures := 0
func check(ok: bool,label: String):
	if not ok:
		failures+=1
		push_error(label)
func _initialize(): call_deferred("run")
func run():
	var game=load("res://scenes/battle/battle.tscn").instantiate()
	game.progression_enabled = false
	game.advanced_ai_enabled = false
	root.add_child(game)
	await process_frame
	var log=game.recorder
	var snapshot=log.sequence
	log.record("PLAYER RESOLUTION")
	log.record("SKILL ROLL",{"caster":"Garr","skill":"Water Pulse","activated":true})
	log.record("SKILL USE",{"caster":"Garr","skill":"Water Pulse","links":2})
	log.record("DAMAGE",{"caster":"Garr","target":"Goblin","damage":30,"actual_hp_loss":20,"hp_before":20,"hp_after":0,"skill":"Water Pulse"})
	log.record("HEAL",{"caster":"Walter","target":"Lena","recovered":12,"hp_after":80,"skill":"Healing Prayer"})
	var text=log.text()
	check(text.contains("Garr uses Water Pulse (2 Linkers)."),"Readable actual cast and side link count")
	check(text.contains("30 damage [Water Pulse]") and text.contains("HP 20 -> 0 — defeated"),"Damage, HP and defeat are explicit")
	check(text.contains("HP 68 -> 80") and text.contains("+12 HP"),"Healing describes recovered HP")
	check(not text.contains("SKILL ROLL") and not text.contains("actual_hp_loss") and not text.contains("{"),"No raw event payloads in player-facing log")
	check(text.count("STAGE 01 / WAVE 01 / TURN 01")==1,"Group heading is not repeated per action")
	log.record("UNDO",{"revert_after_event":snapshot})
	check(log.text().contains("[Undone] Garr uses"),"Reverted actions are visibly marked")
	log.record("SKILL USE",{"caster":"Lena","skill":"Axe Cleave","links":1})
	check(not log.text().contains("[Undone] Lena uses"),"Actions after undo remain current")
	var raw=FileAccess.get_file_as_string(log.log_path)
	check(raw.contains('"actual_hp_loss":20') and raw.contains("SKILL ROLL"),"Raw diagnostic file is retained")
	check(raw.contains("attack * 100 / (100 + defense)") and not raw.contains("ATK^1.7"),"Diagnostic header uses the current formula")
	var menu=game.get_node("PauseMenu")
	menu.open()
	check(not menu.body.has_node("Tabs/Battle Log"),"Diagnostic recorder has no player-facing log panel")
	menu.close()
	game.queue_free()
	await process_frame
	print("READABLE BATTLE LOG: %d failures"%failures)
	quit(1 if failures else 0)
