class_name CombatRules
extends RefCounted

# At 100 defense, an equal-power attack deals half its raw damage.
const DEFENSE_SCALE: float = 100.0
const ADVANTAGE: float = 1.5
const DISADVANTAGE: float = 0.5

static func extra_link_count(participants: Array, leaders: Array) -> int:
	# Aggregate diagnostic only; activation and popup counts use attacker_link_count.
	var extra: Array = []
	for id in participants:
		if id not in leaders and id not in extra: extra.append(id)
	return extra.size()

static func attacker_id(context: Dictionary, caster_id: int) -> int:
	if caster_id not in context.get("participants", []): return -1
	var owner = context.get("owners", {}).get(caster_id, caster_id if caster_id in context.get("leaders", []) else -1)
	return owner if owner in context.get("leaders", []) else -1

static func attacker_link_count(context: Dictionary, caster_id: int) -> int:
	var owner = attacker_id(context,caster_id)
	if owner < 0: return 0
	var counted: Array = []
	for id in context.get("participants", []):
		if id in context.get("leaders", []) or id in counted: continue
		if context.get("owners", {}).get(id, -1) == owner: counted.append(id)
	return counted.size()

static func unlocked_link_slots(context: Dictionary, caster_id: int) -> int:
	return mini(3, attacker_link_count(context, caster_id))

static func cycle_multiplier(source: Variant, target: Variant, cycle: Array) -> float:
	# Newly added exports may be null on existing instances during editor reload.
	if typeof(source) != TYPE_INT or typeof(target) != TYPE_INT:
		return 1.0
	var index := cycle.find(source)
	if index < 0 or not target in cycle or source == target:
		return 1.0
	return ADVANTAGE if cycle[(index + 1) % cycle.size()] == target else DISADVANTAGE

static func affinity(attacker: Dictionary, victim: Dictionary, magical: bool, skill: SkillDefinition = null) -> float:
	if magical:
		var element = skill.element if skill != null and not skill.inherit_caster_element else attacker.get("element", SkillDefinition.Element.NONE)
		return cycle_multiplier(element, victim.get("element", SkillDefinition.Element.NONE), [SkillDefinition.Element.LIGHTNING, SkillDefinition.Element.WATER, SkillDefinition.Element.FIRE])
	var weapon = attacker.get("weapon", SkillDefinition.Weapon.NONE)
	if skill != null and typeof(skill.weapon) == TYPE_INT and skill.weapon != SkillDefinition.Weapon.NONE:
		weapon = skill.weapon
	return cycle_multiplier(weapon, victim.get("weapon", SkillDefinition.Weapon.NONE), [SkillDefinition.Weapon.SWORD, SkillDefinition.Weapon.AXE, SkillDefinition.Weapon.BOW])

static func can_activate(skill: SkillDefinition, leading: bool, caster: Dictionary = {}, participant_count: int = 1) -> bool:
	if skill.effect == SkillDefinition.Effect.NONE: return false
	if caster.get("level",1) < skill.minimum_level: return false
	if skill.allies_only and caster.get("enemy", false): return false
	if typeof(skill.minimum_participants) != TYPE_INT or not typeof(skill.minimum_caster_hp_percent) in [TYPE_INT, TYPE_FLOAT] or not typeof(skill.maximum_caster_hp_percent) in [TYPE_INT, TYPE_FLOAT]:
		return false
	if not (skill.trigger == SkillDefinition.Trigger.CHAIN or (leading and skill.trigger == SkillDefinition.Trigger.PINCER)):
		return false
	if participant_count < skill.minimum_participants: return false
	if not caster.is_empty():
		var hp_percent = 100.0 * caster.hp / maxf(1.0, caster.max_hp)
		if hp_percent < skill.minimum_caster_hp_percent or hp_percent > skill.maximum_caster_hp_percent: return false
	return true

static func roll(skill: SkillDefinition, leading: bool, rng: RandomNumberGenerator, caster: Dictionary = {}, participant_count: int = 1) -> bool:
	if not can_activate(skill, leading, caster, participant_count) or skill.activation_chance <= 0:
		return false
	return skill.activation_chance >= 100 or rng.randf() * 100 < skill.activation_chance

static func damage(attacker: Dictionary, victim: Dictionary, power: float, magical: bool, variance: float, skill: SkillDefinition = null) -> int:
	var attack_value = attacker.matk if magical else attacker.atk
	var defense_value = victim.mdef if magical else victim.def
	return maxi(0, int(round(attack_value * DEFENSE_SCALE / (DEFENSE_SCALE + maxf(0.0, defense_value)) * power * variance * affinity(attacker, victim, magical, skill))))

static func healing(caster: Dictionary, skill: SkillDefinition, variance: float) -> int:
	return mini(skill.heal_cap, maxi(0, int(round(caster.matk * skill.heal_multiplier * variance))))

static func area_cells(origin: Vector2i, pattern: int, reach: int, include_center: bool) -> Array[Vector2i]:
	if pattern == SkillDefinition.AreaPattern.SQUARE:
		var square: Array[Vector2i] = []
		for y in range(-reach, reach + 1):
			for x in range(-reach, reach + 1):
				if include_center or x != 0 or y != 0: square.append(origin + Vector2i(x, y))
		return square
	var directions: Array[Vector2i] = [Vector2i.UP, Vector2i.DOWN]
	if pattern == SkillDefinition.AreaPattern.HORIZONTAL: directions = [Vector2i.LEFT, Vector2i.RIGHT]
	elif pattern == SkillDefinition.AreaPattern.CROSS: directions = [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]
	var result: Array[Vector2i] = []
	if include_center: result.append(origin)
	for direction in directions:
		for step in range(1,reach+1): result.append(origin + direction*step)
	return result

static func pincer_caster(caster: Dictionary, activations: Array) -> Dictionary:
	# Work on a shallow model copy; never change saved stats or shared definitions.
	var result := caster.duplicate()
	var physical_bonus := 0.0
	var magical_bonus := 0.0
	var regeneration := 0
	for activation in activations:
		if activation.caster != caster.id: continue
		var skill: SkillDefinition = activation.skill
		if skill.effect == SkillDefinition.Effect.ATTACK_BOOST:
			if skill.attack_stat == SkillDefinition.AttackStat.MAGICAL: magical_bonus += skill.attack_bonus
			else: physical_bonus += skill.attack_bonus
		if skill.effect == SkillDefinition.Effect.REGEN_CONVERSION: regeneration = maxi(regeneration, skill.regeneration_turns)
	result.atk = caster.atk * (1.0 + physical_bonus)
	result.matk = caster.matk * (1.0 + magical_bonus)
	result["link_regeneration_turns"] = regeneration
	return result

static func linked_skill_zones(models: Array, caster: Dictionary, skill: SkillDefinition, context: Dictionary) -> Array:
	var owner_id = attacker_id(context,caster.id)
	if owner_id < 0: return []
	var owner: Dictionary = {}
	for model in models:
		if model.id == owner_id and model.hp > 0 and model.enemy == caster.enemy: owner = model
	if owner.is_empty(): return []
	var reach: int = 32 if skill.full_line else skill.area_reach
	var area: Array[Vector2i] = area_cells(owner.p,skill.area_pattern,reach,skill.include_attacker)
	if skill.line_width>1 and skill.area_pattern in [SkillDefinition.AreaPattern.VERTICAL,SkillDefinition.AreaPattern.HORIZONTAL]:
		var perpendicular := Vector2i.RIGHT if skill.area_pattern==SkillDefinition.AreaPattern.VERTICAL else Vector2i.DOWN
		var half_width := floori(float(skill.line_width)/2.0)
		for lane in range(-half_width,half_width+1):
			if lane==0: continue
			area.append_array(area_cells(owner.p+perpendicular*lane,skill.area_pattern,reach,true))
	var zones: Array = [area]
	if skill.add_caster_cross:
		zones.append(area_cells(caster.p,SkillDefinition.AreaPattern.CROSS,skill.caster_cross_reach,false))
	return zones

static func linked_skill_cells(models: Array, caster: Dictionary, skill: SkillDefinition, context: Dictionary, columns: int, rows: int) -> Array:
	var result: Array = []
	for zone in linked_skill_zones(models,caster,skill,context):
		for cell in zone:
			if cell.x >= 0 and cell.y >= 0 and cell.x < columns and cell.y < rows and cell not in result: result.append(cell)
	return result

static func targets(models: Array, caster: Dictionary, skill: SkillDefinition, participants: Array, victims: Array, context: Dictionary = {}) -> Array:
	var result: Array = []
	if skill.effect in [SkillDefinition.Effect.ATTACK_BOOST, SkillDefinition.Effect.REGEN_CONVERSION]:
		if caster.hp > 0 and (not skill.allies_only or not caster.enemy): result.append(caster.id)
		return result
	if skill.target == SkillDefinition.Target.LINKED_ATTACKER:
		if skill.allies_only and caster.enemy: return result
		# Keep zones separate: Holy overlap intentionally produces two healing events.
		for zone in linked_skill_zones(models,caster,skill,context):
			for u in models:
				if u.hp <= 0 or ((u.enemy == caster.enemy) != (skill.effect == SkillDefinition.Effect.HEAL)): continue
				for cell in zone:
					if Rect2i(u.p,Vector2i.ONE*u.size).has_point(cell):
						result.append(u.id)
						break
		return result
	for u in models:
		if u.hp <= 0:
			continue
		var healing_skill = skill.effect == SkillDefinition.Effect.HEAL
		if (u.enemy != caster.enemy) == healing_skill:
			continue
		var included = false
		match skill.target:
			SkillDefinition.Target.PINCER:
				included = u.id in victims
			SkillDefinition.Target.CHAIN:
				included = u.id in participants
			SkillDefinition.Target.ALL:
				included = true
			SkillDefinition.Target.SELF:
				included = u.id == caster.id
			SkillDefinition.Target.PINCER_AREA, SkillDefinition.Target.PINCER_ROW, SkillDefinition.Target.PINCER_COLUMN:
				for v in models:
					if not v.id in victims:
						continue
					var rect = Rect2i(v.p - Vector2i.ONE, Vector2i.ONE * (v.size + 2))
					var unit_rect = Rect2i(u.p, Vector2i.ONE * u.size)
					if skill.target == SkillDefinition.Target.PINCER_AREA:
						included = included or rect.intersects(unit_rect)
					elif skill.target == SkillDefinition.Target.PINCER_ROW:
						included = included or (u.p.y < rect.end.y and u.p.y + u.size > rect.position.y)
					else:
						included = included or (u.p.x < rect.end.x and u.p.x + u.size > rect.position.x)
		if included:
			result.append(u.id)
	return result
