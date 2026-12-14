extends SceneTree
func _initialize():
	ProjectSettings.set_setting("debug/gdscript/warnings/treat_warnings_as_errors",true)
	for path in ["res://scripts/flow/game_session.gd","res://scripts/flow/title_screen.gd","res://scripts/flow/story_screen.gd","res://scripts/battle/systems/tutorial_director.gd","res://scripts/battle/tutorial_markers.gd","res://scripts/ui/battle_layout.gd","res://scripts/content/stage_definition.gd","res://scripts/content/campaign_definition.gd","res://scripts/content/wave_definition.gd","res://scripts/battle/pincer_rules.gd","res://scripts/battle/link_rules.gd","res://scripts/progression/campaign_progress.gd","res://scripts/effects/combat_effect.gd","res://scripts/content/encounter_action.gd","res://scripts/battle/systems/encounter_director.gd","res://scripts/battle/boss_rules.gd","res://scripts/battle/systems/wave_controller.gd","res://scripts/battle/status_rules.gd","res://scripts/battle/basic_attack_rules.gd","res://scripts/battle/systems/enemy_ai.gd","res://scripts/content/unit_definition.gd","res://scripts/content/content_validator.gd","res://scripts/content/skill_definition.gd","res://scripts/content/game_content_catalog.gd","res://scripts/battle/combat_rules.gd","res://scripts/ui/unit_details.gd","res://scripts/board/board.gd","res://scripts/units/unit_view.gd","res://scripts/board/terrain_piece.gd","res://scripts/effects/attacker_link_cuts.gd","res://scripts/effects/effects_layer.gd","res://scripts/effects/link_callout.gd","res://scripts/ui/battle_hud.gd","res://scripts/battle/battle_controller.gd"]:
		var script
		if path=="res://scripts/flow/game_session.gd":
			script = GDScript.new()
			script.source_code = FileAccess.get_file_as_string(path)
		else: script = load(path)
		print(path," reload: ",script.reload())
	quit()
