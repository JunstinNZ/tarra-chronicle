class_name CampaignEconomy
extends RefCounted

const SAVE_PATH = "user://campaign_progress_v1.json"
const RULES = preload("res://data/campaigns/camp_shop.tres")

static func read() -> Dictionary:
	if not FileAccess.file_exists(SAVE_PATH): return {}
	var value = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
	return value if value is Dictionary and value.get("version",0)==1 else {}

static func commit(data: Dictionary) -> bool:
	var file = FileAccess.open(SAVE_PATH+".tmp",FileAccess.WRITE)
	if file==null: return false
	file.store_string(JSON.stringify(data))
	file.close()
	return DirAccess.rename_absolute(SAVE_PATH+".tmp",SAVE_PATH)==OK

static func migrate(data: Dictionary, party: Array) -> Dictionary:
	var result = data.duplicate(true)
	if result.is_empty(): return result
	if result.get("economy_version",0)==1: return result
	# Existing players keep all authored skills, in addition to earned XP/clears.
	var migrated_fragments: Dictionary = {}
	for unit in party:
		for slot in range(1,unit.skills.size()):
			if unit.skills[slot].effect==SkillDefinition.Effect.NONE: continue
			migrated_fragments[fragment_key(unit,slot)] = RULES.fragments_required
	result["economy_version"] = 1
	result["gold"] = 0
	result["skill_fragments"] = migrated_fragments
	return result

static func fragment_key(unit: UnitDefinition, slot: int) -> String:
	return "%s/%s" % [unit.unit_key,unit.skills[slot].skill_key]

static func fragments(data: Dictionary, unit: UnitDefinition, slot: int) -> int:
	var owned = data.get("skill_fragments",{})
	return clampi(int(owned.get(fragment_key(unit,slot),0)),0,RULES.fragments_required) if owned is Dictionary else 0

static func unlocked(data: Dictionary, unit: UnitDefinition, slot: int) -> bool:
	if unit.skills[slot].effect==SkillDefinition.Effect.NONE: return true
	return slot==0 or data.get("economy_version",0)!=1 or fragments(data,unit,slot)>=RULES.fragments_required

static func unit_level(data: Dictionary, unit: UnitDefinition) -> int:
	return maxi(unit.base_level,ProgressionRules.level_for_xp(int(data.get("unit_xp",{}).get(str(unit.unit_key),0))))

static func training_cost(data: Dictionary, unit: UnitDefinition) -> int:
	return RULES.training_cost+RULES.training_cost_per_level*(unit_level(data,unit)-1)

static func fragment_cost(data: Dictionary, unit: UnitDefinition, slot: int) -> int:
	var base: int = RULES.link_2_fragment_cost if slot==1 else RULES.link_3_fragment_cost
	var multiplier: float = 1.0+RULES.fragment_cost_per_level*(unit_level(data,unit)-1)+RULES.fragment_cost_per_owned*fragments(data,unit,slot)
	return ceili(float(base)*multiplier/10.0)*10

static func purchase(unit: UnitDefinition, slot: int = -1, quoted_cost: int = -1) -> bool:
	# Re-read at purchase time: stale UI balances cannot overspend.
	if unit==null or unit.allegiance!=UnitDefinition.Allegiance.ALLY or slot < -1: return false
	var data = read()
	if data.get("economy_version",0)!=1: return false
	if slot>=0 and (slot<1 or slot>=unit.skills.size() or unit.skills[slot].effect==SkillDefinition.Effect.NONE): return false
	var cost = training_cost(data,unit) if slot<0 else fragment_cost(data,unit,slot)
	# A stale confirmation may not silently charge a newly increased price.
	if quoted_cost>=0 and cost!=quoted_cost: return false
	var wallet = int(data.get("gold",0))
	if wallet<cost: return false
	if slot<0:
		var xp: Dictionary = data.get("unit_xp",{}).duplicate(true)
		var key = str(unit.unit_key)
		var current = int(xp.get(key,0))
		if current>=ProgressionRules.total_for_level(ProgressionRules.MAX_LEVEL): return false
		xp[key] = mini(ProgressionRules.total_for_level(ProgressionRules.MAX_LEVEL),current+RULES.training_xp)
		data.unit_xp = xp
	else:
		if slot<1 or slot>=unit.skills.size() or unit.skills[slot].effect==SkillDefinition.Effect.NONE: return false
		if fragments(data,unit,slot)>=RULES.fragments_required: return false
		var owned: Dictionary = data.get("skill_fragments",{}).duplicate(true)
		owned[fragment_key(unit,slot)] = fragments(data,unit,slot)+1
		data["skill_fragments"] = owned
	data.gold = wallet-cost
	return commit(data)

static func kill_gold(unit: UnitDefinition, stage: int) -> int:
	return RULES.boss_gold+RULES.boss_per_stage*stage if unit.is_boss else RULES.ordinary_gold+RULES.ordinary_per_stage*stage

static func wave_gold(stage: int) -> int:
	return RULES.wave_gold+RULES.wave_per_stage*stage

static func clear_gold(stage: int, first: bool) -> int:
	return RULES.clear_gold+RULES.clear_per_stage*stage+(RULES.first_clear_gold+RULES.first_clear_per_stage*stage if first else 0)
