class_name StatusRules
extends RefCounted

static func apply_on_hit(source: Dictionary, target: Dictionary, rng: RandomNumberGenerator) -> PackedStringArray:
	var applied := PackedStringArray()
	var definition: UnitDefinition = source.get("definition")
	if definition == null or definition.is_boss or target.hp <= 0 or source.enemy == target.enemy: return applied
	if definition.burn_chance > 0 and rng.randf() * 100.0 < definition.burn_chance:
		force_burn(target,definition.burn_duration,definition.burn_ratio)
		applied.append("Burn")
	if definition.stun_chance > 0 and rng.randf() * 100.0 < definition.stun_chance:
		if force_stun(target,definition.stun_duration): applied.append("Stun")
	return applied

static func force_burn(target: Dictionary, duration: int, ratio: float):
	if target.hp <= 0: return
	var previous_damage: int = target.get("burn_damage",0) if target.get("burn_turns",0)>0 else 0
	target["burn_turns"] = maxi(target.get("burn_turns",0),duration)
	target["burn_damage"] = maxi(previous_damage,maxi(1,roundi(target.max_hp*ratio)))

static func force_stun(target: Dictionary, duration: int) -> bool:
	if target.hp<=0 or target.get("dominated",false) or target.get("fear_turns",0)>0 or target.get("control_immunity",0)>0: return false
	target["stun_turns"] = maxi(target.get("stun_turns",0),duration)
	return true

static func can_control(unit: Dictionary) -> bool:
	return not unit.enemy and unit.hp > 0 and unit.get("stun_turns",0) <= 0 and unit.get("fear_turns",0)<=0 and not unit.get("dominated",false)
