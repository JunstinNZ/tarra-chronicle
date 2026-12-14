@tool
class_name GameContentCatalog
extends Resource

@export var units: Array[UnitDefinition] = []
@export var link_skills: Array[SkillDefinition] = []

func validation_errors() -> PackedStringArray:
	var errors := ContentValidator.catalog_errors(units)
	var keys: Dictionary = {}
	for skill in link_skills:
		if skill == null or skill.skill_key == &"":
			errors.append("Every library skill needs a permanent key.")
			continue
		if keys.has(skill.skill_key): errors.append("Duplicate library skill key: %s" % skill.skill_key)
		keys[skill.skill_key] = skill
		if skill.effect == SkillDefinition.Effect.EXTEND_CHAIN and skill.trigger != SkillDefinition.Trigger.EQUIP:
			errors.append("Extend Chain requires the Equip trigger.")
		if skill.trigger == SkillDefinition.Trigger.EQUIP and skill.effect != SkillDefinition.Effect.EXTEND_CHAIN:
			errors.append("Only Extend Chain currently supports Equip; damage/healing need Pincer or Chain.")
		var ready := true
		for field in ["activation_chance", "minimum_participants", "minimum_caster_hp_percent", "maximum_caster_hp_percent", "area_pattern", "area_reach", "caster_cross_reach"]:
			if not typeof(skill.get(field)) in [TYPE_INT, TYPE_FLOAT]: ready = false
		if not ready:
			errors.append("Skill fields are reloading. Reopen the project before saving.")
			continue
		if skill.activation_chance < 0 or skill.activation_chance > 100: errors.append("Skill chance must be 0-100 percent.")
		if skill.minimum_participants < 1 or skill.minimum_participants > 6: errors.append("Participant condition must be 1-6.")
		if skill.attack_stat not in SkillDefinition.AttackStat.values(): errors.append("Attack boost requires a valid physical or magical stat.")
		if skill.attack_bonus < 0 or skill.attack_bonus > 1: errors.append("Pincer attack bonus must be 0-1.")
		if skill.regeneration_turns < 1 or skill.regeneration_turns > 8: errors.append("Regeneration duration must be 1-8 turns.")
		if skill.minimum_caster_hp_percent < 0 or skill.maximum_caster_hp_percent > 100: errors.append("HP conditions must be within 0-100 percent.")
		if skill.minimum_caster_hp_percent > skill.maximum_caster_hp_percent:
			errors.append("%s has an inverted HP condition." % skill.display_name)
		if skill.target == SkillDefinition.Target.LINKED_ATTACKER:
			if skill.line_width not in [1,3,5]: errors.append("Linked line width must be 1, 3 or 5.")
			if skill.area_pattern not in SkillDefinition.AreaPattern.values() or skill.area_reach < 1 or skill.area_reach > 8 or skill.caster_cross_reach < 1 or skill.caster_cross_reach > 8:
				errors.append("Linked Attacker areas require a valid pattern and reach 1-8.")
			if skill.add_caster_cross and skill.effect != SkillDefinition.Effect.HEAL:
				errors.append("The additional caster cross currently supports healing only.")
		if skill.trigger == SkillDefinition.Trigger.EQUIP and (skill.minimum_participants != 1 or skill.minimum_caster_hp_percent != 0 or skill.maximum_caster_hp_percent != 100):
			errors.append("Equip is unconditional; HP/participant gates apply to active skills only.")
	for unit in units:
		if unit == null: continue
		if not unit.is_boss and unit.skills.size() != 3:
			errors.append("%s requires three assigned link skills." % unit.display_name)
		var assigned: Array[StringName] = []
		for skill in unit.skills:
			if skill != null:
				if skill.effect != SkillDefinition.Effect.NONE and skill.skill_key in assigned: errors.append("%s has duplicate skill slots." % unit.display_name)
				assigned.append(skill.skill_key)
			if skill != null and (not keys.has(skill.skill_key) or keys[skill.skill_key] != skill):
				errors.append("%s uses a skill outside the library: %s" % [unit.display_name, skill.display_name])
	return errors
