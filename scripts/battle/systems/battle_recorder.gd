extends Node

const LOG_DIR = "user://battle_logs"
## Write a per-battle text log under user://battle_logs (debug aid; in-game log view does not need it).
@export var write_log_file: bool = true
## Older battle_*.txt files beyond this count are deleted when a battle starts.
@export_range(1, 100) var keep_log_files: int = 10

var sequence: int = 0
var lines: Array[String] = []
var events: Array[Dictionary] = []
var log_path: String
var _file: FileAccess

func _ready():
	if not write_log_file: return
	DirAccess.make_dir_recursive_absolute(LOG_DIR)
	_prune_old_logs(keep_log_files - 1)
	log_path = LOG_DIR + "/battle_%s_%s.txt" % [Time.get_datetime_string_from_system().replace(":", "-"), Time.get_ticks_usec()]
	_file = FileAccess.open(log_path, FileAccess.WRITE)
	var file = _file
	if file:
		file.store_line("Tarra Chronicle / Combat Record")
		file.store_line("Ordinary physical/magic = round(attack * 100 / (100 + defense) * power * variance * affinity).")
		file.store_line("Boss patterns retain fixed base damage with elemental affinity.")
		file.store_line("UNDO marks reverted history; earlier events remain for debugging.")
		file.flush()

func _exit_tree():
	if _file != null:
		_file.close()
		_file = null

func _prune_old_logs(keep: int):
	var names: Array = Array(DirAccess.get_files_at(LOG_DIR)).filter(func(n): return n.begins_with("battle_") and n.ends_with(".txt"))
	if names.size() <= keep: return
	# Names start with a sortable timestamp, so the oldest come first.
	names.sort()
	for index in range(names.size() - maxi(keep, 0)):
		DirAccess.remove_absolute(LOG_DIR + "/" + names[index])

func record(event: String, details: Dictionary = {}):
	sequence += 1
	var battle = get_parent().get_parent()
	var line = "#%04d | Stage %02d Wave %02d Turn %02d | %s | %s" % [sequence, battle.stage_number, battle.wave, battle.turn, event, JSON.stringify(details)]
	lines.append(line)
	events.append({"sequence":sequence,"stage":battle.stage_number,"wave":battle.wave,"turn":battle.turn,"event":event,"details":details.duplicate(true)})
	if lines.size() > 1000: lines.pop_front()
	if events.size() > 1000: events.pop_front()
	# Keep one handle per battle instead of reopening the file for every event.
	if _file != null:
		_file.store_line(line)
		_file.flush()

func text() -> String:
	var output: PackedStringArray = [GameText.text("Battle Log"), GameText.text("Damage and healing show HP before -> after.")]
	var undone: Dictionary = {}
	for entry in events:
		if entry.event == "UNDO":
			for earlier in events:
				if earlier.sequence > entry.details.get("revert_after_event",0) and earlier.sequence < entry.sequence:
					undone[earlier.sequence] = true
	var previous_heading := ""
	for entry in events:
		var message := describe(entry.event,entry.details)
		if message.is_empty(): continue
		var heading := GameText.text("STAGE %02d / WAVE %02d / TURN %02d") % [entry.stage,entry.wave,entry.turn]
		if heading != previous_heading or entry.event == "BATTLE RESTART":
			output.append("\n" + heading)
			previous_heading = heading
		output.append((GameText.text("[Undone] ") if undone.has(entry.sequence) else "") + message)
	return "\n".join(output)

static func describe(event: String, d: Dictionary) -> String:
	match event:
		"BATTLE RESTART": return GameText.text("Battle restarted.") + (GameText.text(" Boss practice.") if d.get("boss_practice",false) else "")
		"WAVE START": return GameText.text("Wave begins: %s.") % GameText.text(d.get("title",GameText.text("Battle")))
		"PLAYER RESOLUTION": return GameText.text("\nYOUR ATTACKS")
		"ENEMY PHASE": return GameText.text("\nENEMY ACTIONS")
		"SKILL USE":
			var links: int = d.get("links",0)
			return GameText.text("%s uses %s (%d %s).") % [GameText.text(d.get("caster",GameText.text("Unit"))),GameText.text(d.get("skill",GameText.text("Skill"))),links,GameText.text("Linker") if links == 1 else GameText.text("Linkers")]
		"SKILL ROLL":
			if d.get("activated",false): return ""
			return GameText.text("%s: %s did not activate.") % [GameText.text(d.get("caster",GameText.text("Unit"))),GameText.text(d.get("skill",GameText.text("Skill")))]
		"DAMAGE":
			var action: String = GameText.text(d.get("skill",d.get("action",GameText.text("Attack"))))
			var after: int = d.get("hp_after",0)
			return GameText.text("%s -> %s: %d damage [%s]\n  HP %d -> %d%s") % [GameText.text(d.get("caster",GameText.text("Unit"))),GameText.text(d.get("target",GameText.text("Target"))),d.get("damage",0),GameText.text(action),d.get("hp_before",0),after,GameText.text(" — defeated") if after == 0 else ""]
		"HEAL":
			var recovered: int = d.get("recovered",0)
			var after: int = d.get("hp_after",0)
			return GameText.text("%s -> %s: +%d HP [%s]\n  HP %d -> %d%s") % [GameText.text(d.get("caster",GameText.text("Unit"))),GameText.text(d.get("target",GameText.text("Ally"))),recovered,GameText.text(d.get("skill",d.get("action",GameText.text("Healing")))),after-recovered,after,GameText.text(" (already full)") if recovered == 0 else ""]
		"WAVE RECOVERY": return GameText.text("%s recovers %d HP between waves. HP %d -> %d") % [GameText.text(d.get("unit",GameText.text("Ally"))),d.get("recovered",0),d.get("hp_before",0),d.get("hp_after",0)]
		"COUNTDOWN":
			var remaining: int = d.get("remaining",0)
			if remaining == 1: return GameText.text("%s waits: acts next turn.") % GameText.text(d.get("unit",GameText.text("Enemy")))
			return GameText.text("%s waits: acts in %d turns.") % [GameText.text(d.get("unit",GameText.text("Enemy"))),remaining] if remaining > 0 else ""
		"ENEMY ACT": return GameText.text("%s acts.") % GameText.text(d.get("unit",GameText.text("Enemy")))
		"UNDO": return GameText.text("Undo: returned to the saved position. Actions marked [Undone] were reversed.")
	return event.capitalize().replace("_"," ") + "."
