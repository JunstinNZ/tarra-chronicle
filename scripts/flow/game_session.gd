extends Node

const SAVE_PATH = "user://campaign_progress_v1.json"
const CAMPAIGN_PATH = "res://data/campaigns/main_campaign.tres"
var pending_stage: int = -1
var practice: bool = false
var combat_speed: float = 1.0
var story_stage: StageDefinition
var loading: bool = false
var _phase: String = ""
var _resource_path: String = ""
var _resource_kind: String = ""
var _flow_mode: String = ""
var _resume_data: Dictionary = {}
var _queued_stage: int = 0
var _old_scene_id: int = 0
var _wait_frames: int = 0
var _script_warmup: Array[Script] = []
const BATTLE_SCRIPT_PATHS = [
 "res://scripts/battle/basic_attack_rules.gd",
 "res://scripts/battle/battle_controller.gd",
 "res://scripts/battle/boss_rules.gd",
 "res://scripts/battle/combat_rules.gd",
 "res://scripts/battle/grid_movement.gd",
 "res://scripts/battle/link_rules.gd",
 "res://scripts/battle/pincer_rules.gd",
 "res://scripts/battle/status_rules.gd",
 "res://scripts/battle/wave_spawn_rules.gd",
 "res://scripts/battle/systems/battle_recorder.gd",
 "res://scripts/battle/systems/encounter_director.gd",
 "res://scripts/battle/systems/enemy_ai.gd",
 "res://scripts/battle/systems/tutorial_director.gd",
 "res://scripts/battle/systems/wave_controller.gd",
 "res://scripts/battle/tutorial_markers.gd",
 "res://scripts/board/board.gd",
 "res://scripts/board/range_preview.gd",
 "res://scripts/board/telegraph.gd",
 "res://scripts/board/terrain_layout.gd",
 "res://scripts/board/terrain_piece.gd",
 "res://scripts/content/campaign_definition.gd",
 "res://scripts/content/camp_shop_definition.gd",
 "res://scripts/content/content_validator.gd",
 "res://scripts/content/encounter_action.gd",
 "res://scripts/content/game_content_catalog.gd",
 "res://scripts/content/skill_definition.gd",
 "res://scripts/content/stage_definition.gd",
 "res://scripts/content/terrain_placement.gd",
 "res://scripts/content/unit_definition.gd",
 "res://scripts/content/wave_definition.gd",
 "res://scripts/effects/attacker_link_cuts.gd",
 "res://scripts/effects/combat_effect.gd",
 "res://scripts/effects/effects_layer.gd",
 "res://scripts/effects/fire_screen_effect.gd",
 "res://scripts/effects/link_callout.gd",
 "res://scripts/effects/skill_cutin.gd",
 "res://scripts/flow/story_screen.gd",
 "res://scripts/flow/camp_screen.gd",
 "res://scripts/flow/camp_audio.gd",
 "res://scripts/flow/title_screen.gd",
 "res://scripts/localization/game_text.gd",
 "res://scripts/localization/language_settings.gd",
 "res://scripts/progression/campaign_progress.gd",
 "res://scripts/progression/campaign_economy.gd",
 "res://scripts/progression/progression_rules.gd",
 "res://scripts/ui/battle_audio.gd",
 "res://scripts/ui/battle_hud.gd",
 "res://scripts/ui/battle_layout.gd",
 "res://scripts/ui/party_card.gd",
 "res://scripts/ui/pause_menu.gd",
 "res://scripts/ui/skill_row.gd",
 "res://scripts/ui/unit_details.gd",
 "res://scripts/units/status_mark_rules.gd",
 "res://scripts/units/status_marks.gd",
 "res://scripts/units/unit_view.gd"
]
var _campaign: CampaignDefinition
var _battle_scene: PackedScene
var _hub_scene: PackedScene
var hub_stage: int = 0
var _loading_overlay: CanvasLayer
const LOADING_SCENE = preload("res://scenes/flow/loading_overlay.tscn")

func _ready():
	# Compile scripts on the main thread before threaded scene/resource loading.
	for path in BATTLE_SCRIPT_PATHS: _script_warmup.append(load(path))
	_loading_overlay = LOADING_SCENE.instantiate()
	add_child(_loading_overlay)
	get_viewport().size_changed.connect(_layout_loading)
	_layout_loading()
	_loading_overlay.get_node("Screen/Center/Panel/Body/Return").pressed.connect(func():
		_loading_overlay.hide()
		to_title())

func _begin_loading() -> bool:
	if loading: return false
	loading = true
	get_tree().paused = false
	_loading_overlay.show()
	_loading_overlay.get_node("Screen/Center/Panel/Body/Return").hide()
	_status("Preparing adventure",0.0)
	return true

func _status(message: String, progress: float):
	_loading_overlay.get_node("Screen/Center/Panel/Body/Title").text = tr("Loading...")
	_loading_overlay.get_node("Screen/Center/Panel/Body/Status").text = tr(message)
	_loading_overlay.get_node("Screen/Center/Panel/Body/Progress").value = progress*100.0

func _request_resource(path: String, kind: String, label: String):
	_resource_path = path
	_resource_kind = kind
	_phase = "request"
	_wait_frames = 2
	_status(label,0.0)

func _process(_delta: float):
	if not loading: return
	if _wait_frames>0:
		_wait_frames-=1
		return
	if _phase=="request":
		if ResourceLoader.load_threaded_request(_resource_path)!=OK:
			_loading_failed()
			return
		_phase = "resource"
	elif _phase=="resource":
		var progress: Array = []
		var status := ResourceLoader.load_threaded_get_status(_resource_path,progress)
		_loading_overlay.get_node("Screen/Center/Panel/Body/Progress").value = (float(progress[0])*100.0) if not progress.is_empty() else 0.0
		if status==ResourceLoader.THREAD_LOAD_LOADED:
			var resource := ResourceLoader.load_threaded_get(_resource_path)
			if _resource_kind=="campaign":
				_campaign = resource as CampaignDefinition
				if _campaign==null: _loading_failed()
				else: _select_stage()
			else:
				if _resource_kind=="hub": _hub_scene = resource as PackedScene
				else: _battle_scene = resource as PackedScene
				if resource==null: _loading_failed()
				else: _schedule_enter()
		elif status in [ResourceLoader.THREAD_LOAD_FAILED,ResourceLoader.THREAD_LOAD_INVALID_RESOURCE]: _loading_failed()
	elif _phase=="enter":
		_old_scene_id = get_tree().current_scene.get_instance_id() if get_tree().current_scene!=null else 0
		_phase = "scene"
		if get_tree().change_scene_to_packed(_hub_scene if _flow_mode=="hub" else _battle_scene)!=OK: _loading_failed()
	elif _phase=="scene":
		var scene := get_tree().current_scene
		if scene!=null and scene.get_instance_id()!=_old_scene_id and scene.is_node_ready():
			loading = false
			_phase = ""
			_loading_overlay.hide()

func _loading_failed():
	loading = false
	_phase = ""
	pending_stage = -1
	_status("Could not load the adventure. Please try again.",0.0)
	_loading_overlay.get_node("Screen/Center/Panel/Body/Return").show()

func _select_stage():
	if _flow_mode=="hub":
		hub_stage = 0
		if _resume_data.get("tutorial_completed",false) or not _resume_data.get("unit_xp",{}).is_empty() or not _resume_data.get("cleared",[]).is_empty():
			hub_stage = _campaign.stages.back().stage_number
			for stage in _campaign.stages:
				if str(stage.stage_key) not in _resume_data.get("cleared",[]):
					hub_stage = stage.stage_number
					break
		if _hub_scene==null: _request_resource("res://scenes/flow/camp_screen.tscn","hub","Loading camp")
		else: _schedule_enter()
		return
	if _flow_mode=="continue":
		_queued_stage = _campaign.stages.back().stage_number
		for stage in _campaign.stages:
			if str(stage.stage_key) not in _resume_data.get("cleared",[]):
				_queued_stage = stage.stage_number
				break
	else:
		_queued_stage = story_stage.stage_number+1
		if _campaign.find_stage(_queued_stage)==null:
			loading = false
			_phase = ""
			_loading_overlay.hide()
			to_title()
			return
	_enter_battle()

func _enter_battle():
	if _battle_scene==null: _request_resource("res://scenes/battle/battle.tscn","battle","Loading battlefield")
	else: _schedule_enter()

func _schedule_enter():
	pending_stage = -1 if _flow_mode=="hub" else _queued_stage
	_status("Entering camp" if _flow_mode=="hub" else "Entering battlefield",1.0)
	_phase = "enter"
	_wait_frames = 2

func saved_data() -> Dictionary:
	if not FileAccess.file_exists(SAVE_PATH): return {}
	var data = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
	return data if data is Dictionary and data.get("version",0)==1 else {}

func has_save() -> bool:
	return not saved_data().is_empty()

func new_game():
	if loading: return
	var temp_path := SAVE_PATH+".tmp"
	var file := FileAccess.open(temp_path,FileAccess.WRITE)
	if file==null:
		push_error("Could not create a new campaign save.")
		return
	file.store_string(JSON.stringify({"version":1,"economy_version":1,"gold":0,"skill_fragments":{},"unit_xp":{},"cleared":[],"tutorial_completed":false}))
	file.close()
	if DirAccess.rename_absolute(temp_path,SAVE_PATH)!=OK:
		push_error("Could not commit a new campaign save.")
		return
	open_hub()

func continue_game():
	if loading: return
	var data := saved_data()
	if data.is_empty():
		new_game()
		return
	open_hub()

func open_hub():
	if not _begin_loading(): return
	practice = false
	_flow_mode = "hub"
	_resume_data = saved_data()
	if _campaign==null: _request_resource(CAMPAIGN_PATH,"campaign","Loading campaign")
	else: _select_stage()

func launch(number: int, training: bool = false):
	if not _begin_loading(): return
	_flow_mode = "battle"
	_queued_stage = number
	practice = training
	_enter_battle()

func configure_battle(battle: Node):
	if pending_stage<0: return
	battle.stage_number = pending_stage
	battle.start_wave = 1
	battle.resume_campaign = false
	battle.story_flow_enabled = true
	battle.tutorial_practice = practice
	battle.set_battle_speed(combat_speed)
	pending_stage = -1

func finish_tutorial(battle: Node):
	if battle.tutorial_practice:
		to_title()
		return
	battle.progress.tutorial_completed = true
	battle.progress.save()
	open_story(battle.active_stage)

func open_story(stage: StageDefinition):
	story_stage = stage
	get_tree().change_scene_to_file("res://scenes/flow/story_screen.tscn")

func finish_story():
	open_hub()

func to_title():
	get_tree().paused = false
	pending_stage = -1
	get_tree().change_scene_to_file("res://scenes/flow/title_screen.tscn")


func _exit_tree():
	_battle_scene = null
	_hub_scene = null
	_campaign = null
	story_stage = null
	_script_warmup.clear()

func _layout_loading():
	if is_instance_valid(_loading_overlay):
		_loading_overlay.get_node("Screen/Center/Panel").custom_minimum_size.x = minf(600,get_viewport().get_visible_rect().size.x*0.86)
