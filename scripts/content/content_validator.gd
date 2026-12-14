class_name ContentValidator
extends RefCounted

static func campaign_errors(campaign: CampaignDefinition) -> PackedStringArray:
	var errors := PackedStringArray()
	if campaign == null:
		errors.append("Assign a CampaignDefinition to Battle.")
		return errors
	if campaign.campaign_key == &"": errors.append("Campaign key must not be empty.")
	if campaign.stages.is_empty(): errors.append("Campaign requires at least one authored stage.")
	if campaign.stages.size() > campaign.target_stage_count: errors.append("Authored stages exceed the planned campaign size.")
	var keys: Array[StringName] = []
	var numbers: Array[int] = []
	var authored: Array[StageDefinition] = campaign.stages.duplicate()
	if campaign.tutorial_stage!=null: authored.append(campaign.tutorial_stage)
	for stage in authored:
		if stage == null:
			errors.append("Campaign contains a missing stage.")
			continue
		if stage.stage_key == &"" or stage.stage_key in keys: errors.append("Stage keys must be unique and nonempty.")
		if (stage.stage_number < 1 and not (stage.stage_number==0 and stage.is_tutorial)) or stage.stage_number > campaign.target_stage_count or stage.stage_number in numbers: errors.append("Stage numbers must be unique and within campaign scope.")
		keys.append(stage.stage_key); numbers.append(stage.stage_number)
		if stage.waves.is_empty(): errors.append("%s has no waves." % stage.stage_key)
		var wave_keys: Array[StringName] = []
		for wave in stage.waves:
			if wave == null:
				errors.append("%s has a missing wave." % stage.stage_key)
				continue
			if wave.wave_key == &"" or wave.wave_key in wave_keys: errors.append("Wave keys must be unique within a stage and nonempty.")
			wave_keys.append(wave.wave_key)
			if wave.enemies.is_empty(): errors.append("%s has no enemies." % wave.wave_key)
			if wave.enemies.size() != wave.positions.size(): errors.append("%s enemy and spawn counts differ." % wave.wave_key)
			if wave.random_spawn_patterns<0 or wave.random_spawn_patterns>31: errors.append("Wave spawn patterns must use the five supported flags.")
			if stage.is_tutorial and wave.random_spawn_patterns!=0: errors.append("Tutorial formation must remain authored for its lessons.")
			if wave.action_intervals.size() > wave.enemies.size(): errors.append("Wave has more action intervals than enemies.")
			for interval in wave.action_intervals:
				if interval < 0 or interval > 99: errors.append("Wave action interval must be 0 (inherit) or 1-99.")
			for unit in wave.enemies:
				if unit == null or unit.unit_key == &"": errors.append("Wave contains an enemy without a definition or content key.")
				if unit == null: continue
				if not unit.encounter_enabled: errors.append("Encounter uses retired enemy: %s" % unit.unit_key)
				if not unit.allowed_stages.is_empty() and stage.stage_number not in unit.allowed_stages: errors.append("Enemy %s is not allowed in stage %d." % [unit.unit_key,stage.stage_number])
				for entry in unit.encounter_actions:
					if not entry is EncounterAction: continue
					var action := entry as EncounterAction
					if action.kind==EncounterAction.Kind.SUMMON and action.summon_definition is UnitDefinition:
						var data := action.summon_definition as UnitDefinition
						if not data.encounter_enabled or (not data.allowed_stages.is_empty() and stage.stage_number not in data.allowed_stages): errors.append("Encounter summon is retired or incompatible with the stage.")
				if unit.summon != null:
					if not unit.summon.encounter_enabled: errors.append("Boss summons a retired enemy: %s" % unit.summon.unit_key)
					if not unit.summon.allowed_stages.is_empty() and stage.stage_number not in unit.summon.allowed_stages: errors.append("Boss summon %s is not allowed in this stage." % unit.summon.unit_key)
				if unit.summon_groups.size()!=unit.summon_group_counts.size(): errors.append("Boss summon groups and counts must match.")
				for count in unit.summon_group_counts:
					if count<1 or count>48: errors.append("Boss summon group count must be 1-48.")
				for entry in unit.summon_groups:
					if not entry is UnitDefinition:
						errors.append("Boss summon group requires a definition.")
						continue
					var summoned := entry as UnitDefinition
					if not summoned.encounter_enabled or (not summoned.allowed_stages.is_empty() and stage.stage_number not in summoned.allowed_stages): errors.append("Boss summon group is retired or incompatible with the stage.")
	return errors

static func party_errors(views: Array, max_units: int = 6) -> PackedStringArray:
	var errors := PackedStringArray()
	if views.is_empty() or views.size() > max_units: errors.append("Battle party must contain 1 to %d units; owned roster size is separate." % max_units)
	var ids: Array[int] = []
	for view in views:
		if view.unit_id in ids or view.unit_id < 0 or view.unit_id >= 100: errors.append("Ally battle IDs must be unique and between 0 and 99.")
		ids.append(view.unit_id)
		if view.definition == null or view.definition.unit_key == &"": errors.append("Party unit requires a definition and permanent content key.")
	return errors

static func catalog_errors(definitions: Array[UnitDefinition]) -> PackedStringArray:
	var errors := PackedStringArray()
	var unit_keys: Array[StringName] = []
	var skill_sources: Dictionary = {}
	for unit in definitions:
		if unit == null:
			errors.append("Unit catalog contains a missing definition.")
			continue
		if unit.unit_key == &"" or unit.unit_key in unit_keys: errors.append("Unit keys must be unique and nonempty.")
		unit_keys.append(unit.unit_key)
		if not unit.role in UnitDefinition.Role.values(): errors.append("Unit role must be None, Sword, Axe, Bow, Mage or Holy.")
		if unit.burn_chance<0 or unit.burn_chance>100 or unit.stun_chance<0 or unit.stun_chance>100: errors.append("Status chances must be 0-100 percent.")
		if unit.basic_reach<1 or unit.basic_reach>2: errors.append("Enemy basic reach must be 1 or 2.")
		if unit.enemy_technique not in UnitDefinition.EnemyTechnique.values() or unit.basic_shape not in UnitDefinition.BasicShape.values(): errors.append("Invalid enemy technique or basic shape.")
		if unit.charge_min_distance<1 or unit.charge_max_distance>4 or unit.charge_min_distance>unit.charge_max_distance: errors.append("Charge distance must be ordered within 1-4.")
		if unit.enemy_technique==UnitDefinition.EnemyTechnique.SPLIT and (unit.summon_groups.is_empty() or unit.summon_interval<1): errors.append("Budding enemies require summon groups and a positive interval.")
		var action_keys: Array[StringName] = []
		for entry in unit.encounter_actions:
			if not entry is EncounterAction:
				errors.append("Encounter actions require EncounterAction resources.")
				continue
			var action := entry as EncounterAction
			if action.action_key==&"" or action.action_key in action_keys: errors.append("Encounter action keys must be unique within a unit.")
			action_keys.append(action.action_key)
			if action.kind not in EncounterAction.Kind.values() or action.first_phase<1 or action.repeat_phases<1 or action.target_count<1 or action.target_count>(12 if action.kind==EncounterAction.Kind.SUMMON else 3) or action.power<=0: errors.append("Invalid encounter action schedule, target count or power.")
			if action.kind==EncounterAction.Kind.SUMMON:
				if not action.summon_definition is UnitDefinition:
					errors.append("Encounter summons require an ordinary unit definition.")
				else:
					var summoned := action.summon_definition as UnitDefinition
					if summoned.is_boss or not summoned.encounter_enabled: errors.append("Cannot summon retired units or bosses.")
					for nested in summoned.encounter_actions:
						if nested is EncounterAction and nested.kind==EncounterAction.Kind.DOMINATE: errors.append("Cannot summon another controller.")
		for skill in unit.skills:
			if skill == null or skill.skill_key == &"":
				errors.append("Unit skill requires a definition and permanent content key.")
				continue
			if skill_sources.has(skill.skill_key) and skill_sources[skill.skill_key] != skill: errors.append("Different skill resources must not share a permanent skill key.")
			skill_sources[skill.skill_key] = skill
	return errors
