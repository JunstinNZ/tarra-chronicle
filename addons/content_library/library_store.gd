@tool
extends RefCounted

static func valid_key(value: String) -> bool:
	var pattern := RegEx.new()
	pattern.compile("^[a-z][a-z0-9_]*$")
	return pattern.search(value) != null

static func create_skill(catalog: GameContentCatalog, key: String, title: String, source: SkillDefinition = null, folder: String = "res://data/skills") -> Dictionary:
	if not valid_key(key) or title.strip_edges().is_empty(): return {"error": "Enter a lowercase key and a display name."}
	for skill in catalog.link_skills:
		if skill.skill_key == StringName(key): return {"error": "Skill key already exists."}
	var path := folder.path_join(key + ".tres")
	if FileAccess.file_exists(path): return {"error": "A file already exists at " + path}
	var skill := source.duplicate(false) as SkillDefinition if source != null else SkillDefinition.new()
	skill.skill_key = StringName(key)
	skill.display_name = title.strip_edges()
	var error := ResourceSaver.save(skill, path, ResourceSaver.FLAG_CHANGE_PATH)
	if error != OK: return {"error": "Could not save the new skill: %s" % error_string(error)}
	skill.take_over_path(path)
	catalog.link_skills.append(skill)
	catalog.emit_changed()
	return {"resource": skill}

static func create_unit(catalog: GameContentCatalog, key: String, title: String, enemy: bool, source: UnitDefinition = null, folder: String = "") -> Dictionary:
	if not valid_key(key) or title.strip_edges().is_empty(): return {"error": "Enter a lowercase key and a display name."}
	for unit in catalog.units:
		if unit.unit_key == StringName(key): return {"error": "Unit key already exists."}
	if folder.is_empty(): folder = "res://data/units/enemies" if enemy else "res://data/units/allies"
	var path := folder.path_join(key + ".tres")
	if FileAccess.file_exists(path): return {"error": "A file already exists at " + path}
	var unit := source.duplicate(false) as UnitDefinition if source != null else UnitDefinition.new()
	unit.unit_key = StringName(key)
	unit.display_name = title.strip_edges()
	unit.allegiance = UnitDefinition.Allegiance.ENEMY if enemy else UnitDefinition.Allegiance.ALLY
	if source == null:
		unit.weapon = SkillDefinition.Weapon.SWORD
		var defaults: Array[SkillDefinition] = []
		for default_key in [&"none", &"none", &"none"]:
			for skill in catalog.link_skills:
				if skill.skill_key == default_key: defaults.append(skill)
		unit.skills = defaults
	var error := ResourceSaver.save(unit, path, ResourceSaver.FLAG_CHANGE_PATH)
	if error != OK: return {"error": "Could not save the new unit: %s" % error_string(error)}
	unit.take_over_path(path)
	catalog.units.append(unit)
	catalog.emit_changed()
	return {"resource": unit}

static func remove_skill(catalog: GameContentCatalog, skill: SkillDefinition) -> String:
	if skill.skill_key == &"none": return "None is the reserved empty-slot skill and stays in the library."
	for unit in catalog.units:
		if skill in unit.skills: return "Still assigned to %s. Replace its slot first." % unit.display_name
	catalog.link_skills.erase(skill)
	catalog.emit_changed()
	return ""

static func save_all(catalog: GameContentCatalog) -> PackedStringArray:
	var errors := catalog.validation_errors()
	if not errors.is_empty(): return errors
	var resources: Array[Resource] = []
	resources.append_array(catalog.link_skills)
	resources.append_array(catalog.units)
	resources.append(catalog)
	for resource in resources:
		if resource.resource_path.is_empty() or "::" in resource.resource_path:
			errors.append("Create/register external .tres resources before saving the library.")
	if not errors.is_empty(): return errors
	for resource in resources:
		var error := ResourceSaver.save(resource, resource.resource_path)
		if error != OK: errors.append("Could not save %s: %s" % [resource.resource_path, error_string(error)])
	return errors
