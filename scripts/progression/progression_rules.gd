class_name ProgressionRules
extends RefCounted

const MAX_LEVEL: int = 30

static func total_for_level(level: int) -> int:
	return 25 * (level-1) * level

static func level_for_xp(xp: int) -> int:
	var level := 1
	while level < MAX_LEVEL and xp >= total_for_level(level+1): level += 1
	return level

static func apply(model: Dictionary, level: int):
	var definition: UnitDefinition = model.definition
	var steps := maxi(0,level-1)
	model["level"] = level
	model.max_hp = roundi(definition.max_hp * (1.0+definition.hp_growth*steps))
	model.hp = model.max_hp
	var separate := definition.individual_stat_growth
	model.atk = roundi(definition.attack * (1.0+(definition.physical_attack_growth if separate else definition.offense_growth)*steps))
	model.matk = roundi(definition.magic_attack * (1.0+(definition.magical_attack_growth if separate else definition.offense_growth)*steps))
	model.def = roundi(definition.defense * (1.0+(definition.physical_defense_growth if separate else definition.defense_growth)*steps))
	model.mdef = roundi(definition.magic_defense * (1.0+(definition.magical_defense_growth if separate else definition.defense_growth)*steps))
