extends Node2D

const SUMMON_ENEMY_LIMIT = 8

const GOLD = Color("ccb789")
const BLUE = Color("8acbd2")
const RED = Color("e97353")
const DIRS = [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]
const STATUS_MARK_RULES = preload("res://scripts/units/status_mark_rules.gd")
var _pincer_status_buffs: Dictionary = {}
var units: Array = []
var wave = 1
var turn = 1
var selected = -1
var last_mover_id = -1
var rng = RandomNumberGenerator.new()
var combat_log: Array = []
var dragging = false
var _low_latency_drag: bool = false
var _saved_accumulated_input: bool = true
var _drag_center: Vector2
var _grab_offset: Vector2
var _touch_index: int = -1
var _press_active: bool = false
var _hold_unit_id: int = -1
var _hold_elapsed: float = 0.0
var _hold_origin: Vector2
var _press_previous_snapshot: Dictionary = {}
var _press_undo_saved: bool = false
var _press_message: String = ""
var _inspection_message: String = ""
var _suppress_release: bool = false
var _suppressed_touch_index: int = -1
var moved = false
var busy = false
var ended = false
var remaining = 6.0
var snapshot: Dictionary = {}
var clock = 0.0
var shake = 0.0
var flash = 0.0
var message = "Drag an ally to pincer an enemy."
var banner = "Ashen Ruins"
var combo = 0
var battle_speed: float = 1.0
var next_summon_id: int = 1000
var audio: AudioStreamPlayer
var sound: AudioStreamWAV

@export_group("Battle Rules")
@export_range(1, 30) var move_time: float = 6.0
@export_range(0, 100) var wave_healing: int = 25
@export var cutins_enabled: bool = true
@export_range(0.05, 0.4) var drop_settle_time: float = 0.14
@export_group("Combat Pacing")
@export_range(0.0, 1.5) var resolution_lead_time: float = 0.45
@export_range(0.0, 1.5) var attack_warning_time: float = 0.35
@export_range(0.0, 1.0) var attack_recovery_time: float = 0.18
@export_group("Combat Text")
@export_range(0.05, 0.6, 0.01) var basic_hit_interval: float = 0.32
@export_range(0.0, 0.5, 0.01) var link_text_lead: float = 0.30
@export_range(0.05, 0.8, 0.01) var link_hit_interval: float = 0.55
@export_range(0.0, 1.5, 0.05) var link_cut_hold: float = 0.65
@export_range(0.0, 1.5, 0.05) var link_cut_before_damage: float = 0.50
@export_group("Unit Inspection")
@export_range(0.25, 1.5) var inspect_hold_time: float = 0.5
@export_range(4, 30) var inspect_motion_tolerance: float = 12.0
@export_group("Scene and Data")
@export var unit_scene: PackedScene
## Runtime compatibility lookup; the managed content catalog is the authoring source.
@export_storage var unit_catalog: Array[UnitDefinition] = []
@export var content_catalog: GameContentCatalog
@export_group("Campaign")
@export var campaign: CampaignDefinition
## Resume the first uncleared stage. Disable to use the Inspector stage/wave entry.
@export var resume_campaign: bool = true
## Select an authored stage; unimplemented numbers fail validation instead of reusing content.
@export_range(0, 30) var stage_number: int = 1
## One-based entry wave for playtesting. Restart returns here; normal waves remain continuous.
@export_range(1, 99) var start_wave: int = 1
@export_group("Progression and Testing")
@export var progression_enabled: bool = true
## Zero uses saved levels. Positive values override only this test encounter and never award XP.
@export_range(0, 30) var test_party_level: int = 0
@export var advanced_ai_enabled: bool = true
var story_flow_enabled := false
var tutorial_practice := false
var active_stage: StageDefinition
var waves: Array[WaveDefinition] = []
const MAX_DEPLOYED_UNITS: int = 6
@onready var recorder = $Systems/BattleRecorder
@onready var progress = $Systems/CampaignProgress
@onready var tutorial = $Systems/TutorialDirector
@onready var encounter_director = $Systems/EncounterDirector
@onready var enemy_ai = $Systems/EnemyAI
@onready var wave_controller = $Systems/WaveController
@onready var battlefield = $Battlefield
@onready var board = $Battlefield/Board
@onready var range_preview = $Battlefield/RangePreview
@onready var party = $Battlefield/Units/Party
@onready var enemies_container = $Battlefield/Units/Enemies
@onready var effects_layer = $Battlefield/Effects
@onready var attacker_cuts = $Battlefield/AttackerLinkCuts
@onready var fire_screen = $FireScreenEffect
@onready var hud = $BattleHUD
@onready var cutin = $SkillCutin
@onready var flash_overlay = $Battlefield/Flash
@onready var unit_details = $UnitDetails
var _party_setup: Array = []
var _views: Dictionary = {}
var _field_origin: Vector2

func _ready():
	GameSession.configure_battle(self)
	if content_catalog != null:
		unit_catalog = content_catalog.units.duplicate()
	var issues := ContentValidator.campaign_errors(campaign)
	issues.append_array(ContentValidator.catalog_errors(unit_catalog))
	if content_catalog != null: issues.append_array(content_catalog.validation_errors())
	progress.initialize(self)
	$BattleRewards.continue_requested.connect(continue_campaign)
	if campaign != null and issues.is_empty() and resume_campaign and progression_enabled and test_party_level == 0:
		var resume: StageDefinition = progress.resume_stage(campaign)
		if resume != null:
			stage_number = resume.stage_number
			start_wave = 1
	if campaign != null: active_stage = campaign.find_stage(stage_number)
	if active_stage != null and active_stage.is_tutorial:
		progression_enabled = false
		test_party_level = 1
	if active_stage == null: issues.append("Stage %d is not authored in this campaign." % stage_number)
	elif start_wave < 1 or start_wave > active_stage.waves.size():
		issues.append("Start Wave %d is outside stage %d's authored range (1-%d)." % [start_wave,stage_number,active_stage.waves.size()])
	issues.append_array(ContentValidator.party_errors(party.get_children(), MAX_DEPLOYED_UNITS))
	if not issues.is_empty():
		for issue in issues: push_error(issue)
		set_process(false)
		set_process_input(false)
		set_process_unhandled_input(false)
		return
	waves = active_stage.waves.duplicate()
	if test_party_level > 0: progression_enabled = false
	rng.randomize()
	_field_origin = battlefield.position
	audio = $Audio/HitSound
	_build_sound()
	for view in party.get_children():
		_party_setup.append({"id": view.unit_id, "definition": view.definition, "position": view.grid_position})
		_views[view.unit_id] = view
	for view in enemies_container.get_children():
		_views[view.unit_id] = view
	hud.undo_requested.connect(_button.bind(0))
	hud.restart_requested.connect(_button.bind(1))
	hud.boss_practice_requested.connect(_button.bind(2))
	hud.inspect_requested.connect(_show_unit_details)
	hud.next_stage_requested.connect(continue_campaign)
	unit_details.closed.connect(_on_unit_details_closed)
	_restart(false)
	_sync_views()
	RenderingServer.frame_pre_draw.connect(_flush_touch_drag_input)

func _build_sound():
	if audio.stream != null:
		return
	sound = AudioStreamWAV.new()
	sound.format = AudioStreamWAV.FORMAT_16_BITS
	sound.mix_rate = 22050
	var data = PackedByteArray()
	data.resize(6600)
	for i in range(3300):
		var t = float(i) / 22050.0
		var sample = int((sin(t * (950.0 - t * 2200.0) * TAU) * 0.6 + sin(i * 83.7) * 0.25) * exp(-t * 32.0) * 17000)
		data.encode_s16(i * 2, sample)
	sound.data = data
	audio.stream = sound

func _from_definition(id: int, definition: UnitDefinition, p: Vector2i, enemy: bool):
	var art = unit_catalog.find(definition)
	var model = _unit(id, definition.display_name, p, enemy, definition.max_hp, definition.attack, art, definition.footprint)
	model["definition"] = definition
	model["action_in"] = definition.action_interval
	model["action_interval"] = definition.action_interval
	model["def"] = definition.defense
	model["matk"] = definition.magic_attack
	model["mdef"] = definition.magic_defense
	model["skills"] = definition.skills.duplicate()
	model["weapon"] = definition.weapon
	model["element"] = definition.element
	model["poison_turns"] = 0
	model["poison_damage"] = 0
	var level: int = definition.base_level if enemy else (test_party_level if test_party_level > 0 else progress.level_for(definition))
	ProgressionRules.apply(model,level)
	if not enemy: model["xp"] = int(progress.unit_xp.get(str(definition.unit_key),0))
	if not enemy and progression_enabled and progress.economy_enabled:
		var ownership = CampaignEconomy.read()
		var available: Array = model.skills.duplicate()
		for slot in range(available.size()):
			if not CampaignEconomy.unlocked(ownership,definition,slot): available[slot] = load("res://data/skills/none.tres")
		model.skills = available
	return model

func _button(i):
	if tutorial.active() and i==2: return
	if busy or dragging or unit_details.is_open():
		return
	if i == 0:
		_undo()
	else:
		_restart(i == 2)

func _unit(id, name_text, p, enemy, hp, attack, art, side = 1):
	var definition = unit_catalog[art] if art >= 0 and art < unit_catalog.size() else null
	return {"id": id, "name": name_text, "p": p, "enemy": enemy, "hp": hp, "max_hp": hp, "atk": attack, "def": definition.defense if definition else 24, "matk": definition.magic_attack if definition else attack, "mdef": definition.magic_defense if definition else 24, "skills": definition.skills.duplicate() if definition else [], "weapon": definition.weapon if definition else SkillDefinition.Weapon.NONE, "element": definition.element if definition else SkillDefinition.Element.NONE, "art": art, "size": side, "visual": Vector2(p), "definition": definition}

func _restart(boss):
	_pincer_status_buffs.clear()
	if tutorial.active(): tutorial.initialized=false
	var manual_blocks: Array = board.blocked_cells.filter(func(cell): return cell not in board._terrain_blocks)
	board.apply_terrain(TerrainLayout.build(active_stage,_party_setup,board.columns,board.rows,manual_blocks))
	_restore_drag_input()
	progress.begin_encounter()
	next_summon_id = 1000
	range_preview.clear()
	recorder.record("BATTLE RESTART", {"boss_practice": boss})
	unit_details.close()
	_clear_inspection_press()
	_suppress_release = false
	units.clear()
	combat_log.clear()
	last_mover_id = -1
	effects_layer.clear()
	cutin.clear()
	attacker_cuts.clear()
	fire_screen.reset_sequence()
	wave = waves.size() if boss else start_wave
	turn = 1
	ended = false
	busy = false
	dragging = false
	selected = -1
	_touch_index = -1
	_grab_offset = Vector2.ZERO
	snapshot.clear()
	for entry in _party_setup:
		units.append(_from_definition(entry.id, entry.definition, entry.position, false))
	_spawn_wave()
	_sync_views()
	if active_stage.background != null: $Background.texture = active_stage.background

# A battle can end with allies still standing (lone-survivor defeat), so victory is not "any ally alive".
func is_victory() -> bool:
	return ended and banner != "DEFEAT" and units.any(func(u): return not u.enemy)

func continue_campaign():
	if story_flow_enabled and is_victory():
		GameSession.open_story(active_stage)
		return
	if busy or not is_victory(): return
	var following: StageDefinition = campaign.find_stage(stage_number+1)
	if following == null: return
	stage_number = following.stage_number
	active_stage = following
	waves = following.waves.duplicate()
	start_wave = 1
	_restart(false)

func _spawn_wave():
	wave_controller._spawn_wave()

func _spawn_position(preferred: Vector2i, footprint: int) -> Vector2i:
	return wave_controller._spawn_position(preferred, footprint)

func _inside(p, side = 1):
	return p.x >= 0 and p.y >= 0 and p.x + side <= board.columns and p.y + side <= board.rows

func _at(p, ignore = -1):
	for i in range(units.size()):
		var u = units[i]
		if u.id == ignore or u.hp <= 0:
			continue
		if p.x >= u.p.x and p.y >= u.p.y and p.x < u.p.x + u.size and p.y < u.p.y + u.size:
			return i
	return -1

func _free(p, side, ignore):
	if not _inside(p, side):
		return false
	for y in range(side):
		for x in range(side):
			if p + Vector2i(x, y) in board.blocked_cells or _at(p + Vector2i(x, y), ignore) >= 0:
				return false
	return true

func _cell(pos):
	return Vector2i((battlefield.to_local(pos) / board.cell_size).floor())

func _center(p, side = 1):
	return Vector2(p) * board.cell_size + Vector2.ONE * board.cell_size * side / 2.0

func _input(event):
	if event is InputEventMouse and event.device == InputEvent.DEVICE_ID_EMULATION: return
	if _suppress_release:
		var mouse_release = _suppressed_touch_index < 0 and event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed
		var touch_release = event is InputEventScreenTouch and event.index == _suppressed_touch_index and not event.pressed
		if mouse_release or touch_release:
			_suppress_release = false
			get_viewport().set_input_as_handled()
			return
	# Capture an active drag, including release over UI or outside the board.
	if (not dragging and not _press_active) or busy or unit_details.is_open():
		return
	var handled = false
	if _touch_index < 0:
		if event is InputEventMouseMotion:
			_drag_pointer(event.position)
			handled = true
		elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
			_drag_pointer(event.position)
			_release()
			handled = true
	elif event is InputEventScreenDrag and event.index == _touch_index:
		_drag_pointer(event.position)
		handled = true
	elif event is InputEventScreenTouch and event.index == _touch_index and not event.pressed:
		_drag_pointer(event.position)
		_release()
		handled = true
	if handled:
		get_viewport().set_input_as_handled()

func _unhandled_input(event):
	if event is InputEventMouse and event.device == InputEvent.DEVICE_ID_EMULATION: return
	if dragging or _press_active or busy or unit_details.is_open():
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
		var index = _at(_cell(event.position))
		if index >= 0:
			_show_unit_details(units[index].id)
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		_begin_pointer(event.position)
	elif event is InputEventScreenTouch and event.pressed:
		_begin_pointer(event.position)
		if _press_active:
			_touch_index = event.index

func _begin_pointer(screen_position: Vector2):
	var index = _at(_cell(screen_position))
	if index < 0:
		return
	_press_previous_snapshot = snapshot.duplicate(true)
	_press_undo_saved = not units[index].enemy and not ended
	_press_message = message
	_begin(_cell(screen_position))
	_press_active = true
	_hold_unit_id = units[index].id
	_hold_origin = screen_position
	_hold_elapsed = 0.0
	_touch_index = -1
	if dragging:
		# Preserve the grab point instead of jumping the card under the cursor.
		_grab_offset = _drag_center - battlefield.to_local(screen_position)

func _begin(p):
	if dragging or busy or ended or unit_details.is_open():
		return
	var i = _at(p)
	if i < 0 or units[i].enemy:
		return
	if tutorial.active() and not tutorial.can_select(units[i].id): return
	if not StatusRules.can_control(units[i]):
		message = "This unit cannot be controlled this turn."
		return
	snapshot = {"units": units.duplicate(true), "wave": wave, "turn": turn, "rng_state": rng.state, "last_mover_id": last_mover_id, "journal_seq": recorder.sequence}
	selected = units[i].id
	$Audio.play_effect(&"unit_pickup")
	dragging = true
	_saved_accumulated_input = Input.use_accumulated_input
	Input.use_accumulated_input = false
	_low_latency_drag = true
	moved = false
	_touch_index = -1
	_grab_offset = Vector2.ZERO
	_drag_center = _center(p)
	remaining = move_time
	message = "Form a pincer within %.1f seconds." % move_time
	_sync_views()

func _drag_pointer(screen_position: Vector2):
	if _hold_unit_id >= 0 and screen_position.distance_to(_hold_origin) > inspect_motion_tolerance:
		_hold_unit_id = -1
	_drag_pointer_local(battlefield.to_local(screen_position) + _grab_offset)

func _drag_to(target):
	# Cell-based entry point also used by rule tests; live input uses exact pixels.
	if _inside(target):
		_drag_pointer_local(_center(target))

func _drag_pointer_local(desired: Vector2):
	if not dragging:
		return
	var i = _by_id(selected)
	if i < 0:
		return
	var previous_cell: Vector2i = units[i].p
	var half_cell = Vector2.ONE * board.cell_size / 2.0
	var extent = Vector2(board.columns, board.rows) * board.cell_size
	desired = desired.clamp(half_cell, extent - half_cell)
	var blocked = false
	for next in GridMovement.crossed_cells(_drag_center, desired, board.cell_size):
		if not _try_drag_step(next):
			blocked = true
			break
	var p: Vector2i = units[i].p
	if blocked:
		# Never retain a pointer position on the far side of a blocking enemy.
		desired = desired.clamp(Vector2(p) * board.cell_size + Vector2.ONE, Vector2(p + Vector2i.ONE) * board.cell_size - Vector2.ONE)
	_drag_center = _constrain_drag_center(desired, p)
	if p != previous_cell:
		_sync_views()
	elif _views.has(selected):
		_views[selected].follow_pointer(_drag_center - Vector2.ONE * board.cell_size / 2.0)

func _drag_blocked(p: Vector2i) -> bool:
	if not _inside(p) or p in board.blocked_cells:
		return true
	var index = _at(p, selected)
	return index >= 0 and units[index].enemy

func _try_drag_step(next: Vector2i) -> bool:
	var index = _by_id(selected)
	var previous: Vector2i = units[index].p
	var offset = next - previous
	if offset == Vector2i.ZERO:
		return true
	if absi(offset.x) > 1 or absi(offset.y) > 1 or _drag_blocked(next):
		return false
	if offset.x != 0 and offset.y != 0:
		# One open side permits a diagonal; two blockers close the corner.
		if _drag_blocked(previous + Vector2i(offset.x, 0)) and _drag_blocked(previous + Vector2i(0, offset.y)):
			return false
	var other = _at(next, selected)
	if other >= 0:
		units[other].p = previous
	units[index].p = next
	moved = true
	_hold_unit_id = -1
	_press_undo_saved = false
	_press_previous_snapshot.clear()
	return true

func _constrain_drag_center(desired: Vector2, p: Vector2i) -> Vector2:
	var center = _center(p)
	# Stop at occupied boundaries before the card overlaps a blocked cell.
	if _drag_blocked(p + Vector2i.LEFT):
		desired.x = maxf(desired.x, center.x)
	if _drag_blocked(p + Vector2i.RIGHT):
		desired.x = minf(desired.x, center.x)
	if _drag_blocked(p + Vector2i.UP):
		desired.y = maxf(desired.y, center.y)
	if _drag_blocked(p + Vector2i.DOWN):
		desired.y = minf(desired.y, center.y)
	return desired

func _release():
	if not dragging:
		_clear_inspection_press()
		return
	if not moved and _press_undo_saved:
		snapshot = _press_previous_snapshot.duplicate(true)
	dragging = false
	last_mover_id = selected
	selected = -1
	_touch_index = -1
	_clear_inspection_press()
	_sync_views()
	if moved:
		$Audio.play_effect(&"unit_place")
		busy = true
		# Let the card settle before attack effects appear at its grid center.
		if not is_inside_tree(): return
		await get_tree().create_timer(drop_settle_time, false).timeout
		await _resolve_turn()
	else:
		message = "Drag an ally to pincer an enemy."

func _clear_inspection_press():
	if not dragging: _restore_drag_input()
	_press_active = false
	_hold_unit_id = -1
	_hold_elapsed = 0.0
	_touch_index = -1
	_press_undo_saved = false
	_press_previous_snapshot.clear()

func _update_inspection(delta: float):
	if _press_active and _hold_unit_id >= 0 and not busy and not unit_details.is_open():
		_hold_elapsed += delta
		if _hold_elapsed >= inspect_hold_time:
			_show_unit_details(_hold_unit_id)

func _details_model(id: int) -> Dictionary:
	var index = _by_id(id)
	var model: Dictionary = {}
	if index >= 0:
		model = units[index].duplicate(true)
	else:
		# Party portraits remain inspectable when an ally is knocked out.
		for entry in _party_setup:
			if entry.id == id:
				model = _from_definition(id, entry.definition, entry.position, false)
				model.hp = 0
				break
	if model.is_empty() or model.definition == null:
		return {}
	model["special_actions"] = []
	if not model.definition.is_boss:
		model.special_actions.append({"name": "Basic Action (No Slot)", "description": BasicAttackRules.description(model)})
	if model.enemy:
		if model.size == 2:
			var flame_damage = model.atk + (12 if model.hp <= model.max_hp / 2 else 0)
			model.special_actions = [
				{"name": "Flame 쨌 2 Columns", "description": tr("On odd-numbered turns, deals %d base damage before elemental affinity to allies in the two columns occupied by this boss. The highlighted cells show the next attack.") % flame_damage},
				{"name": "Flame 쨌 2 Rows", "description": tr("On even-numbered turns, deals %d base damage before elemental affinity to allies in the two rows occupied by this boss. Attacks before moving.") % flame_damage},
				{"name": "Meteor 쨌 Entire Board", "description": tr("Below half HP, every third turn deals %d base damage before elemental affinity to all allies on the board. Next attack: %s.") % [model.atk + 12, tr(_boss_pattern(model))]}
			]
		else:
			model.special_actions.append({"name": "Action Countdown", "description": tr("Acts in %d enemy phase(s), then repeats every %d phase(s).") % [model.get("action_in",1),model.get("action_interval",1)]})
	if model.enemy and model.size != 2:
		if model.definition.burn_chance>0:
			model.special_actions.append({"name":"Burn on Hit","description":tr("Each surviving target hit has a %.0f%% chance of Burn for %d turn(s), dealing %.0f%% of maximum HP per turn after the next player action. Reapplication refreshes the duration without stacking damage.") % [model.definition.burn_chance,model.definition.burn_duration,model.definition.burn_ratio*100.0]})
		if model.definition.stun_chance>0:
			model.special_actions.append({"name":"Stun on Hit","description":tr("Each surviving target hit has a %.0f%% chance of Stun for %d player turn(s). Stunned allies cannot be dragged directly, but can swap positions and participate in pincers and links.") % [model.definition.stun_chance,model.definition.stun_duration]})
	if enemy_ai.is_teacher(model):
		var technique: int = model.definition.enemy_technique
		if technique in [UnitDefinition.EnemyTechnique.CHARGE,UnitDefinition.EnemyTechnique.MARKED_FIRE]: model.special_actions = model.special_actions.filter(func(a): return a.name!="Basic Action (No Slot)")
		if technique==UnitDefinition.EnemyTechnique.CHARGE:
			model.special_actions.append({"name":"Short Charge","description":tr("Every %d enemy phases, charges one cell in the highlighted direction. Contact deals physical damage once and has a %.0f%% chance of one-turn Stun. Blocked allies relocate to the nearest empty cell, exactly as with the Slime King.") % [model.action_interval,model.definition.charge_stun_chance]})
		elif technique==UnitDefinition.EnemyTechnique.SPLIT:
			model.special_actions.append({"name":"Slime Budding","description":tr("Every %d enemy phases, attacks nearby enemies and summons one Blue Slime in a random empty cell. The new slime cannot act immediately. Maximum %d enemies on the board.") % [model.action_interval,mini(SUMMON_ENEMY_LIMIT,model.definition.summon_cap)]})
		elif technique==UnitDefinition.EnemyTechnique.MARKED_FIRE:
			model.special_actions.append({"name":"Marked Fireburst","description":tr("Every %d enemy phases, strikes the marked ally and its surrounding 3 x 3 square with fire magic. The mark follows that ally. Surviving targets receive one-turn Burn for %.0f%% maximum HP after the next player action.") % [model.action_interval,model.definition.burn_ratio*100.0]})
		if technique in [UnitDefinition.EnemyTechnique.CHARGE,UnitDefinition.EnemyTechnique.SPLIT,UnitDefinition.EnemyTechnique.MARKED_FIRE]: model.special_actions.push_front(model.special_actions.pop_back())
	if model.get("burn_turns",0)>0:
		model.special_actions.append({"name":"Burn","description":tr("Burn: %d turn(s) remaining, %d HP damage after each committed player action.") % [model.burn_turns,model.burn_damage]})
	if model.get("stun_turns",0)>0:
		model.special_actions.append({"name":"Stun","description":tr("Stun: cannot be dragged for %d player turn(s). Pincer and link participation remain available.") % model.stun_turns})
	if advanced_ai_enabled and model.definition.is_boss:
		var plan: Dictionary = BossRules.plan(model,board.columns,board.rows)
		model.special_actions = [{"name":plan.label,"description":tr("Attacks the highlighted cells before moving. Push: %d tile(s). Poison: %d turns. Repositions after attacking.") % [plan.push,plan.poison]}]
		if model.definition.summon != null:
			model.special_actions.append({"name":"Summon","description":tr("Summons %d unit(s) every %d actions, up to %d enemies on the board. New summons wait until a later enemy phase.") % [model.definition.summon_count,model.definition.summon_interval,mini(SUMMON_ENEMY_LIMIT,model.definition.summon_cap)]})
	if BossRules.is_king(model):
		if model.definition.boss_style==UnitDefinition.BossStyle.SLIME_KING:
			model.special_actions = [{"name":"Royal Charge","description":tr("Every enemy phase, moves %d-%d cells in a random cardinal direction. Contacted allies take physical damage once per charge and have a %.0f%% chance of one-turn Stun. Allies are pushed ahead; if blocked, they move to the nearest empty cell so the boss can continue. Summoned enemies in the path relocate without damage.") % [model.definition.charge_min_distance,model.definition.charge_max_distance,model.definition.charge_stun_chance]}]
			var groups: PackedStringArray = []
			for i in range(model.definition.summon_groups.size()): groups.append("%d %s" % [model.definition.summon_group_counts[i],tr(model.definition.summon_groups[i].display_name)])
			model.special_actions.append({"name":"Royal Summoning","description":tr("Every %d boss turns, summons %s in random empty cells. New summons cannot act immediately. Limited only by the configured enemy cap and available space.") % [model.definition.summon_interval,", ".join(groups)] + " " + tr("Summoning stops at %d living enemies, including bosses.") % SUMMON_ENEMY_LIMIT})
		else:
			model.special_actions = [
				{"name":"Royal Cleave","description":tr("Every %d boss turns, alternates full-length vertical two-column and horizontal two-row physical strikes. Surviving targets always receive one-turn Stun. The boss stays in place.") % model.definition.physical_interval},
				{"name":"Royal Fireburst","description":tr("Every boss turn, marks a random living ally and deals fire magic damage in a 3 x 3 square centered on that ally. All surviving targets receive one-turn Burn for %.0f%% maximum HP. The mark follows its target; magic resolves before the physical strike.") % (model.definition.burn_ratio*100.0)}]
	if encounter_director.handles(model): model.special_actions = encounter_director.descriptions(model)
	for item in [["fear_turns","Fear"],["control_immunity","Control Immunity"]]:
		if model.get(item[0],0)>0: model.special_actions.append({"name":item[1],"description":tr("%s: %d turn(s) remaining.") % [tr(item[1]),model[item[0]]]})
	if model.get("dominated",false): model.special_actions.append({"name":"Domination","description":tr("Attack the controlling caster to release this ally before its forced basic attack.")})
	if model.enemy:
		for action in model.special_actions:
			if action.name=="Basic Action (No Slot)": action.name="Basic Attack"
	elif progress.economy_enabled and progression_enabled:
		# Inspection may preview locked skills; combat models still contain None there.
		model.skills = model.definition.skills.duplicate()
		model["locked_slots"] = []
		var ownership = CampaignEconomy.read()
		for slot in range(model.skills.size()):
			if not CampaignEconomy.unlocked(ownership,model.definition,slot): model.locked_slots.append(slot)
	return model

func _show_unit_details(id: int):
	if busy or (dragging and moved):
		return
	var model = _details_model(id)
	if model.is_empty():
		return
	_inspection_message = _press_message if _press_active else message
	if _press_undo_saved:
		snapshot = _press_previous_snapshot.duplicate(true)
	if _press_active:
		_suppress_release = true
		_suppressed_touch_index = _touch_index
	dragging = false
	moved = false
	selected = -1
	_clear_inspection_press()
	_sync_views()
	hud.inspection_open = true
	unit_details.show_unit(model)

func _on_unit_details_closed():
	hud.inspection_open = false
	message = _inspection_message

func _by_id(id):
	for i in range(units.size()):
		if units[i].id == id:
			return i
	return -1

func _pairs(victim, attackers_enemy):
	var pairs: Array = []
	for group in PincerRules.build(units, attackers_enemy, board.columns, board.rows, board.blocked_cells):
		if victim.id in group.victims:
			pairs.append(group.leaders)
	return pairs

func _chain_context(leader_ids, team):
	return LinkRules.build(units, leader_ids, team, board.columns, board.rows, board.blocked_cells)

func _chain(leader_ids, team):
	return _chain_context(leader_ids, team).participants

func _hurt(id, amount, color = RED, detail: Dictionary = {}):
	var i = _by_id(id)
	if i < 0:
		return
	var u = units[i]
	var before = u.hp
	u.hp = maxi(0, u.hp - amount)
	if before>u.hp: encounter_director.on_damage(id,int(detail.get("source_id",-1)))
	if u.hp == 0 and before > 0 and u.enemy: progress.award_enemy(u)
	var entry = detail.duplicate()
	entry.merge({"target": u.name, "target_id": id, "damage": amount, "actual_hp_loss": before-u.hp, "hp_before": before, "hp_after": u.hp, "DEF": u.def, "MDEF": u.mdef})
	recorder.record("DAMAGE", entry)
	var p = _center(u.p, u.size)
	var sound_key: StringName = detail.get("sound",&"axe_impact")
	var direction := Vector2(1,-0.75)
	var source_index: int = _by_id(int(detail.get("source_id",-1)))
	if source_index>=0: direction = p-_center(units[source_index].p,units[source_index].size)
	var strength := clampf(float(amount)/maxf(1.0,float(u.max_hp))*4.0,0.65,1.25)
	var periodic: bool = detail.get("action","") in ["Poison","Burn"]
	if periodic: strength = 0.5
	effects_layer.spawn({"kind":"hit","p":p,"max":0.95,"color":color,"text":str(amount),"impact_style":sound_key,"direction":direction,"intensity":strength})
	if _views.has(id) and is_instance_valid(_views[id]) and _views[id].has_method("play_hit"):
		_views[id].play_hit(direction,strength)
	if not periodic:
		shake = maxf(shake,effects_layer.shake_strength*strength*0.55)
		flash = maxf(flash,effects_layer.flash_duration*0.25)
	$Audio.play_effect(sound_key)

func _clean():
	encounter_director.cleanup()
	units = units.filter(func(u): return u.hp > 0)

func _resolve_turn():
	fire_screen.reset_sequence()
	if tutorial.active():
		await tutorial.resolve_turn()
		return
	busy = true
	encounter_director.player_commit()
	combo = 0
	recorder.record("PLAYER RESOLUTION")
	combat_log.clear()
	message = "Resolving pincers..."
	await wait_for_battle(resolution_lead_time)
	var groups = PincerRules.build(units, false, board.columns, board.rows, board.blocked_cells, last_mover_id)
	var plans: Array = []
	for group in groups:
		var live_victims: Array = []
		for id in group.victims:
			var index = _by_id(id)
			if index >= 0 and units[index].hp > 0:
				live_victims.append(id)
		if live_victims.is_empty():
			continue
		group.victims = live_victims
		var context = _chain_context(group.leaders, false)
		combo += 1
		plans.append({"group":group,"context":context,"activations":_prepare_pincer(group,context)})
	# Resolve damage globally before recovery, including multiple simultaneous pincers.
	for plan in plans: await _pincer_basics(plan.group,plan.context,false,plan.activations)
	for plan in plans:
		await _present_attacker_cuts(plan.group,plan.context,plan.activations)
		await _perform_links(plan.group,plan.context,plan.activations,false)
	for plan in plans: await _pincer_basics(plan.group,plan.context,true,plan.activations)
	for plan in plans:
		await _perform_links(plan.group,plan.context,plan.activations,true)
	attacker_cuts.clear()
	_tick_regeneration()
	_tick_player_statuses()
	_clean()
	if _check_end():
		busy = false
		return
	if advanced_ai_enabled:
		for u in units.duplicate():
			if u.enemy or u.get("poison_turns",0) <= 0: continue
			u.poison_turns -= 1
			_hurt(u.id,u.poison_damage,Color("b8a0dd"),{"action":"Poison"})
		_clean()
		if _check_end():
			busy = false
			return
	message = "Enemies are moving into attack positions."
	await _enemy_turn()
	_clean()
	turn += 1
	_check_end()
	busy = false
	if not ended:
		message = "Watch the attack warning and form a pincer."
		if not units.any(func(u): return StatusRules.can_control(u)):
			# No controllable ally must never leave input soft-locked.
			busy = true
			message = "All allies are stunned. Passing this turn."
			await wait_for_battle(0.8)
			await _resolve_turn()

func _tick_player_statuses():
	# Enemy-applied statuses expire after the following committed player action.
	for unit in units.duplicate():
		if unit.enemy or unit.hp <= 0: continue
		if unit.get("stun_turns",0)>0: unit.stun_turns -= 1
		if unit.get("burn_turns",0)>0:
			unit.burn_turns -= 1
			_hurt(unit.id,unit.burn_damage,Color("ff9c55"),{"action":"Burn","sound":&"fire_burst"})

func _prepare_pincer(group: Dictionary, context: Dictionary) -> Array:
	var activations: Array = []
	# Roll once per skill per pincer, never once per enemy or per link path.
	for id in context.participants:
		var index = _by_id(id)
		if index < 0:
			continue
		var caster = units[index]
		if caster.get("dominated",false): continue
		var extra_links = CombatRules.attacker_link_count(context,id)
		var unlocked_slots = CombatRules.unlocked_link_slots(context,id)
		for slot_index in range(mini(unlocked_slots, caster.skills.size())):
			var skill: SkillDefinition = caster.skills[slot_index]
			if skill.effect == SkillDefinition.Effect.NONE: continue
			var activated = CombatRules.roll(skill, id in group.leaders, rng, caster, context.participants.size())
			recorder.record("SKILL ROLL", {"caster": caster.name, "skill": skill.display_name, "slot": slot_index + 1, "extra_links": extra_links, "chance": skill.activation_chance, "leading": id in group.leaders, "participants": context.participants.size(), "HP": caster.hp, "minimum_participants": skill.minimum_participants, "activated": activated})
			if activated:
				activations.append({"caster": id, "skill": skill, "link_count": extra_links})
	if not context.edges.is_empty(): $Audio.play_effect(&"link_activate")
	for edge in context.edges:
		var source = units[_by_id(edge.from)]
		var destination = units[_by_id(edge.to)]
		effects_layer.spawn({"kind": "bolt", "p": _center(source.p, source.size), "end": _center(destination.p, destination.size), "max": 0.5, "color": BLUE})
	return activations

func _pincer_basics(group: Dictionary, context: Dictionary, healing_phase: bool, activations: Array = []):
	_pincer_status_buffs = STATUS_MARK_RULES.pincer_buffs(activations)
	var actors: Array = context.participants if healing_phase else group.leaders
	var seen: Array = []
	for id in actors:
		if id in seen: continue
		seen.append(id)
		var index = _by_id(id)
		if index>=0 and units[index].hp>0 and not units[index].get("dominated",false) and BasicAttackRules.healing(units[index])==healing_phase:
			await _perform_basic(CombatRules.pincer_caster(units[index],activations),context.participants,true,group.victims)
	_pincer_status_buffs.clear()

func _perform_links(group: Dictionary, context: Dictionary, activations: Array, healing_phase: bool):
	_pincer_status_buffs = STATUS_MARK_RULES.pincer_buffs(activations)
	for activation in activations:
		var skill: SkillDefinition = activation.skill
		if skill.effect in [SkillDefinition.Effect.ATTACK_BOOST, SkillDefinition.Effect.REGEN_CONVERSION]: continue
		if (skill.effect == SkillDefinition.Effect.HEAL) != healing_phase:
			continue
		var index = _by_id(activation.caster)
		if index < 0:
			continue
		if units[index].get("dominated",false): continue
		var caster = CombatRules.pincer_caster(units[index],activations)
		if skill.inherit_caster_element:
			skill = skill.duplicate()
			skill.element = caster.element
		var targets = CombatRules.targets(units, caster, skill, context.participants, group.victims, context)
		if targets.is_empty():
			continue
		range_preview.show_skill_targets(targets)
		recorder.record("SKILL USE", {"caster":caster.name,"skill":skill.display_name,"links":activation.link_count,"attacker":CombatRules.attacker_id(context,caster.id)})
		var owner_id: int = CombatRules.attacker_id(context,caster.id)
		var owner_index: int = _by_id(owner_id)
		var attacker: Dictionary = units[owner_index] if owner_index>=0 else caster
		effects_layer.link_announced.emit(caster.id,attacker.id,skill.display_name)
		await wait_for_battle(link_text_lead)
		var ultimate_started: bool = fire_screen.play_skill(caster,skill)
		if ultimate_started: await wait_for_battle(fire_screen.contact_time)
		if skill.target == SkillDefinition.Target.LINKED_ATTACKER:
			range_preview.action_cells = CombatRules.linked_skill_cells(units,caster,skill,context,board.columns,board.rows)
			range_preview.action_color = range_preview.heal_color if healing_phase else range_preview.attack_color
			range_preview.refresh()
		if skill.target == SkillDefinition.Target.LINKED_ATTACKER:
			var excluded: Array = []
			for leader_id in context.leaders:
				var leader_index: int = _by_id(leader_id)
				if leader_index < 0: continue
				var leader: Dictionary = units[leader_index]
				for y in range(leader.p.y,leader.p.y+leader.size):
					for x in range(leader.p.x,leader.p.x+leader.size): excluded.append(Vector2i(x,y))
			var visual_cells: Array = CombatRules.linked_skill_cells(units,caster,skill,context,board.columns,board.rows)
			if skill.effect == SkillDefinition.Effect.PHYSICAL_DAMAGE:
				effects_layer.show_link_weapon(visual_cells,board.cell_size,skill.weapon,attacker.p,excluded)
			elif healing_phase or skill.effect == SkillDefinition.Effect.MAGIC_DAMAGE:
				effects_layer.show_link_magic(visual_cells,board.cell_size,skill.element,healing_phase,excluded)
		for id in targets:
			var target = units[_by_id(id)]
			if healing_phase:
				var heal_variance = rng.randf_range(0.75, 1.25)
				var amount = CombatRules.healing(caster, skill, heal_variance)
				if caster.link_regeneration_turns > 0:
					_queue_regeneration(target,caster,skill,amount,caster.link_regeneration_turns)
					continue
				var recovered = mini(amount, target.max_hp - target.hp)
				target.hp += recovered
				if recovered > 0: $Audio.play_effect(&"holy_heal")
				recorder.record("HEAL", {"caster": caster.name, "target": target.name, "skill": skill.display_name, "MATK": caster.matk, "multiplier": skill.heal_multiplier, "variance": heal_variance, "cap": skill.heal_cap, "calculated": amount, "recovered": recovered, "hp_after": target.hp})
				effects_layer.spawn({"kind": "heal", "p": _center(target.p, target.size), "max": 0.8, "color": Color("8ee6af"), "text": "+%d" % recovered})
				combat_log.append({"kind": "heal", "caster": caster.id, "target": id, "amount": recovered, "skill": skill.display_name})
			else:
				var magical = skill.effect == SkillDefinition.Effect.MAGIC_DAMAGE
				var variance = rng.randf_range(0.9, 1.1)
				var amount = CombatRules.damage(caster, target, skill.power, magical, variance, skill)
				var hit_color = BLUE if magical else GOLD
				if magical and skill.element == SkillDefinition.Element.FIRE: hit_color = Color("f4a064")
				if magical and skill.element == SkillDefinition.Element.WATER: hit_color = Color("72d7ee")
				_hurt(id, amount, hit_color, {"caster": caster.name, "source_id":caster.id, "skill": skill.display_name, "sound": $Audio.effect_for(caster,skill), "magic": magical, "ATK": caster.atk, "MATK": caster.matk, "power": skill.power, "variance": variance, "affinity": CombatRules.affinity(caster, target, magical, skill)})
				combat_log.append({"kind": "skill", "caster": caster.id, "target": id, "amount": amount, "skill": skill.display_name})
		await wait_for_battle(maxf(link_hit_interval,fire_screen.duration-fire_screen.contact_time) if ultimate_started else link_hit_interval)
		range_preview.clear_action()
	_pincer_status_buffs.clear()

func _perform_pincer(group: Dictionary, context: Dictionary):
	fire_screen.reset_sequence()
	var activations: Array = _prepare_pincer(group,context)
	await _pincer_basics(group,context,false,activations)
	await _present_attacker_cuts(group,context,activations)
	await _perform_links(group,context,activations,false)
	await _pincer_basics(group,context,true,activations)
	await _perform_links(group,context,activations,true)
	attacker_cuts.clear()

func _queue_regeneration(target: Dictionary, caster: Dictionary, skill: SkillDefinition, total: int, duration: int):
	# Reapplications stack as separate finite pools; no instant full heal is added.
	if total <= 0: return
	if not target.has("regeneration"): target["regeneration"] = []
	target.regeneration.append({"caster":caster.id,"skill":skill.display_name,"remaining":total,"ticks":duration})
	recorder.record("REGEN APPLY",{"caster":caster.name,"target":target.name,"skill":skill.display_name,"total":total,"turns":duration})
	combat_log.append({"kind":"regen_apply","caster":caster.id,"target":target.id,"amount":total,"turns":duration,"skill":skill.display_name})

func _tick_regeneration():
	# Tick once per committed player resolution, before enemy actions and wave transitions.
	for target in units:
		if target.hp <= 0:
			target.erase("regeneration")
			continue
		var pending: Array = []
		for pool in target.get("regeneration",[]):
			var amount: int = ceili(float(pool.remaining) / pool.ticks)
			pool.remaining -= amount
			pool.ticks -= 1
			var recovered: int = mini(amount,target.max_hp-target.hp)
			target.hp += recovered
			if recovered > 0:
				$Audio.play_effect(&"holy_heal")
				effects_layer.spawn({"kind":"heal","p":_center(target.p,target.size),"max":0.8,"color":Color("8ee6af"),"text":"+%d" % recovered})
			recorder.record("REGEN TICK",{"target":target.name,"recovered":recovered,"remaining_turns":pool.ticks})
			combat_log.append({"kind":"regen","caster":pool.caster,"target":target.id,"amount":recovered,"skill":pool.skill})
			if pool.ticks > 0: pending.append(pool)
		target["regeneration"] = pending

func _perform_basic(caster: Dictionary, participants: Array = [], quick: bool = false, pincer_victims: Array = []):
	var targets: Array = BasicAttackRules.targets(units,caster,board.columns,board.rows) if pincer_victims.is_empty() or BasicAttackRules.healing(caster) else BasicAttackRules.pincer_targets(units,caster,pincer_victims)
	range_preview.begin_action(caster,targets,not pincer_victims.is_empty() and not BasicAttackRules.healing(caster))
	await wait_for_battle(basic_hit_interval if quick else attack_warning_time)
	var healing = BasicAttackRules.healing(caster)
	var magical = BasicAttackRules.magical(caster)
	var profile = BasicAttackRules.profile(caster)
	for id in targets:
		if _by_id(id)<0 or units[_by_id(id)].hp<=0: continue
		var target = units[_by_id(id)]
		if healing:
			var amount = roundi(caster.matk * rng.randf_range(0.9, 1.1))
			var recovered = mini(amount, target.max_hp - target.hp)
			target.hp += recovered
			if recovered > 0: $Audio.play_effect(&"holy_heal")
			recorder.record("HEAL", {"caster": caster.name, "target": target.name, "action": "Holy basic heal", "MATK": caster.matk, "recovered": recovered, "hp_after": target.hp})
			effects_layer.spawn({"kind": "heal", "p": _center(target.p, target.size), "max": 0.8, "color": Color("8ee6af"), "text": "+%d" % recovered})
			combat_log.append({"kind": "basic_heal", "caster": caster.id, "target": id, "amount": recovered})
		else:
			var variance = rng.randf_range(0.9, 1.1)
			var amount = CombatRules.damage(caster, target, 1.0, magical, variance, profile)
			var color = BLUE if magical else GOLD
			if profile.element == SkillDefinition.Element.FIRE: color = Color("f4a064")
			if profile.element == SkillDefinition.Element.WATER: color = Color("72d7ee")
			_hurt(id, amount, color, {"caster": caster.name, "source_id":caster.id, "action": UnitDefinition.role_label(BasicAttackRules.role(caster)) + " basic", "sound": $Audio.effect_for(caster,profile), "magic": magical, "ATK": caster.atk, "MATK": caster.matk, "power": 1.0, "variance": variance, "affinity": CombatRules.affinity(caster, target, magical, profile), "participants": participants})
			combat_log.append({"kind": "attack", "caster": caster.id, "target": id, "amount": amount, "magic": magical})
	await wait_for_battle(0.04 if quick else attack_recovery_time)
	range_preview.clear_action()

func _next_frame():
	# Pause -> Title (or any scene change) removes the battle while turn coroutines are
	# still awaiting. Park them on a signal that never fires again instead of touching
	# a null SceneTree; they are discarded when the battle node is freed.
	if is_inside_tree(): await get_tree().process_frame
	if not is_inside_tree(): await tree_entered

func wait_for_battle(seconds: float):
	# Read live speed each frame so changing speed also affects the current wait.
	var left = seconds
	var last_tick = Time.get_ticks_usec()
	while left > 0:
		await _next_frame()
		var now = Time.get_ticks_usec()
		var elapsed = float(now-last_tick)/1000000.0
		last_tick = now
		if get_tree().paused: continue
		left -= elapsed * battle_speed

func set_battle_speed(speed: float):
	battle_speed = clampf(roundf(speed),1.0,3.0)
	if story_flow_enabled: GameSession.combat_speed = battle_speed
	var button = get_node_or_null("PauseMenu/SpeedButton")
	if button != null: button.text = "%dx" % int(battle_speed)
	cutin.combat_speed = battle_speed
	cutin.get_node("AnimationPlayer").speed_scale = cutin.playback_speed * battle_speed
	effects_layer.playback_speed = battle_speed
	for effect in effects_layer.get_children(): effect.playback_speed = battle_speed

func _check_end():
	return wave_controller._check_end()

func _reachable(u):
	return enemy_ai._reachable(u)

func _ai_score(u, p):
	return enemy_ai._ai_score(u, p)

func _enemy_turn():
	await encounter_director.before_enemy_phase()
	if not units.any(func(u): return not u.enemy and u.hp>0): return
	await enemy_ai._enemy_turn()

func _boss_pattern(u):
	return enemy_ai._boss_pattern(u)

func _boss_cells(u):
	return enemy_ai._boss_cells(u)

func _undo():
	_pincer_status_buffs.clear()
	if tutorial.active(): return
	_restore_drag_input()
	if snapshot.is_empty():
		return
	dragging = false
	selected = -1
	_touch_index = -1
	recorder.record("UNDO", {"revert_after_event": snapshot.get("journal_seq", 0)})
	units = snapshot.units.duplicate(true)
	wave = snapshot.wave
	fire_screen.reset_sequence()
	$Audio.select_wave_music()
	turn = snapshot.turn
	rng.state = snapshot.get("rng_state", rng.state)
	last_mover_id = snapshot.get("last_mover_id", -1)
	combat_log.clear()
	ended = false
	effects_layer.clear()
	snapshot.clear()
	banner = waves[wave - 1].title
	message = "Turn restored. Try a different route."

func _process(delta):
	_update_inspection(delta)
	clock += delta
	shake = maxf(0, shake - delta * 26)
	flash = maxf(0, flash - delta)
	battlefield.position = _field_origin + Vector2(sin(clock * 97), cos(clock * 83)) * shake
	flash_overlay.modulate.a = flash * 1.4
	flash_overlay.size = Vector2(board.columns, board.rows) * board.cell_size
	if dragging and moved:
		remaining -= delta
		if remaining <= 0:
			_release()
	var danger: Array = []
	var warning = ""
	for unit in units: unit["incoming_control"] = ""
	for u in units:
		if encounter_director.handles(u):
			var plan: Dictionary = encounter_director.intent(u)
			danger.append_array(plan.cells)
			for action in plan.actions:
				if action.cancelled or action.data.kind not in [EncounterAction.Kind.FEAR,EncounterAction.Kind.DOMINATE]: continue
				for id in action.targets:
					var target_index: int = _by_id(id)
					if target_index>=0: units[target_index]["incoming_control"] = "Fear Mark" if action.data.kind==EncounterAction.Kind.FEAR else "Domination Mark"
		elif u.size == 2 and u.enemy:
			danger.append_array(_boss_cells(u))
			warning = tr("Incoming: %s") % tr(_boss_pattern(u))
		elif enemy_ai.is_teacher(u):
			danger.append_array(enemy_ai.teacher_intent(u).cells)
	board.danger_cells = danger
	_sync_views()
	hud.update_state(banner, wave, waves.size(), turn, message, warning, busy, dragging, remaining, move_time, units, ended)
	hud.get_node("Layout/NextStage").text = GameText.text("Go to Camp") if story_flow_enabled else GameText.text("Next Stage")
	hud.get_node("Layout/NextStage").visible = not tutorial.active() and is_victory() and (campaign.find_stage(stage_number+1) != null or story_flow_enabled)
	$BattleRewards.update_wallet(progress.gold,progress.encounter_rewards,progress.encounter,progression_enabled and progress.economy_enabled)
	if is_victory() and progression_enabled and progress.economy_enabled:
		$BattleRewards.show_clear()
		if $BattleRewards.get_node("Summary").visible:
			hud.get_node("Layout/NextStage").hide()
			hud.get_node("Layout/Message").hide()

func _sync_views():
	for id in _views.keys():
		if _by_id(id) < 0:
			if not _views[id].enemy:
				_views[id].visible = false
			else:
				_views[id].queue_free()
				_views.erase(id)
	for model in units:
		if not _views.has(model.id):
			var view = unit_scene.instantiate()
			view.unit_id = model.id
			view.definition = model.definition
			view.grid_position = model.p
			view.enemy = model.enemy
			view.cell_size = board.cell_size
			view.name = "Enemy%d" % model.id if model.enemy else "Ally%d" % model.id
			(enemies_container if model.enemy else party).add_child(view)
			_views[model.id] = view
		var current_view = _views[model.id]
		if current_view.definition != model.definition:
			current_view.definition = model.definition
		current_view.combat_speed = battle_speed if busy else 1.0
		current_view.sync(model, dragging and model.id == selected, board.cell_size,_pincer_status_buffs.get(model.id,[]))
		if dragging and model.id == selected:
			current_view.follow_pointer(_drag_center - Vector2.ONE * board.cell_size * model.size / 2.0)


func cancel_drag_for_pause():
	if dragging:
		if moved:
			_undo()
		elif _press_undo_saved:
			snapshot = _press_previous_snapshot.duplicate(true)
		dragging = false
		moved = false
		selected = -1
		remaining = move_time
	_clear_inspection_press()
	_sync_views()


func _restore_drag_input():
	if _low_latency_drag:
		Input.use_accumulated_input = _saved_accumulated_input
		_low_latency_drag = false

func _flush_touch_drag_input():
	# Android may enqueue motion after the normal frame input flush.
	# Consume it before drawing; never predict positions or skip crossed cells.
	if dragging and _touch_index >= 0 and not busy and not get_tree().paused and not unit_details.is_open():
		Input.flush_buffered_events()

func _exit_tree():
	if RenderingServer.frame_pre_draw.is_connected(_flush_touch_drag_input):
		RenderingServer.frame_pre_draw.disconnect(_flush_touch_drag_input)
	_restore_drag_input()

func _present_attacker_cuts(group: Dictionary, context: Dictionary, activations: Array):
	if not cutins_enabled: return
	_pincer_status_buffs = STATUS_MARK_RULES.pincer_buffs(activations)
	var entries: Array = []
	for id in group.leaders:
		var owner_index: int = _by_id(id)
		if owner_index<0: continue
		var skills: Array = []
		for activation in activations:
			if CombatRules.attacker_id(context,activation.caster)!=id: continue
			var caster_index: int = _by_id(activation.caster)
			if caster_index<0: continue
			var caster: Dictionary = units[caster_index]
			if CombatRules.targets(units,caster,activation.skill,context.participants,group.victims,context).is_empty(): continue
			skills.append({"caster":caster.name,"skill":activation.skill.display_name,"healing":activation.skill.effect==SkillDefinition.Effect.HEAL})
		if not skills.is_empty(): entries.append({"owner":units[owner_index],"skills":skills,"slot":group.leaders.find(id)})
	if not entries.is_empty() and entries.map(func(entry): return entry.owner.id)!=attacker_cuts.owners:
		# Finish the previous figures before introducing a new portrait cut.
		await wait_for_battle(effects_layer.pending_number_time())
	if attacker_cuts.present(entries):
		# Gate damage on the actual visual entrance, not only an estimated timer.
		while attacker_cuts.visible and attacker_cuts.age<attacker_cuts.enter_duration:
			await _next_frame()
		await wait_for_battle(link_cut_before_damage)
		var longest_list: int = 1
		for entry in entries: longest_list = maxi(longest_list,entry.skills.size())
		# All rows are visible together; add reading time without changing pages.
		await wait_for_battle(link_cut_hold+maxi(0,longest_list-1)*0.20)
		attacker_cuts.dismiss()
		# All link damage/recovery is gated on the fully hidden portrait layer.
		while attacker_cuts.visible:
			await _next_frame()
	_pincer_status_buffs.clear()
