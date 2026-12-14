class_name BasicAttackRules
extends RefCounted

static func is_boss(caster: Dictionary) -> bool:
	return caster.definition.is_boss if caster.get("definition") != null else caster.get("size", 1) == 2

static func role(caster: Dictionary) -> int:
	return caster.get("role", caster.definition.role if caster.get("definition") != null else UnitDefinition.Role.SWORD)

static func healing(caster: Dictionary) -> bool:
	if not caster.get("enemy",false): return role(caster)==UnitDefinition.Role.HOLY
	if caster.get("definition")==null: return false
	return caster.definition.basic_action==UnitDefinition.BasicAction.HEAL or (caster.definition.allegiance==UnitDefinition.Allegiance.ALLY and role(caster)==UnitDefinition.Role.HOLY)

static func pincer_targets(models: Array, caster: Dictionary, victims: Array) -> Array:
	# The established pincer is a snapshot: a first strike opening a gap does not
	# prevent the second attacker from hitting surviving enemies in that same group.
	var result: Array = []
	for target_id in victims:
		if target_id in result: continue
		for target in models:
			if target.id==target_id and target.hp>0 and target.enemy!=caster.enemy:
				result.append(target_id)
				break
	return result

static func target_cells(models: Array, ids: Array) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	for unit in models:
		if unit.id not in ids or unit.hp<=0: continue
		for y in range(unit.size):
			for x in range(unit.size):
				var cell: Vector2i = unit.p+Vector2i(x,y)
				if cell not in result: result.append(cell)
	return result

static func magical(caster: Dictionary) -> bool:
	if caster.get("enemy",false) and caster.get("definition") != null:
		if caster.definition.basic_action == UnitDefinition.BasicAction.PHYSICAL: return false
		if caster.definition.basic_action in [UnitDefinition.BasicAction.MAGIC,UnitDefinition.BasicAction.HEAL]: return true
	return role(caster) in [UnitDefinition.Role.MAGE, UnitDefinition.Role.HOLY]

static func profile(caster: Dictionary) -> SkillDefinition:
	# Transient metadata only: never occupies a link skill slot or catalog entry.
	var result := SkillDefinition.new()
	result.weapon = {UnitDefinition.Role.SWORD: SkillDefinition.Weapon.SWORD, UnitDefinition.Role.AXE: SkillDefinition.Weapon.AXE, UnitDefinition.Role.BOW: SkillDefinition.Weapon.BOW}.get(role(caster), SkillDefinition.Weapon.NONE)
	result.element = SkillDefinition.Element.NONE
	if magical(caster): result.element = caster.get("element", SkillDefinition.Element.NONE)
	if role(caster) == UnitDefinition.Role.HOLY: result.element = SkillDefinition.Element.HOLY
	return result

static func offsets(caster: Dictionary) -> Array[Vector2i]:
	var reach: int = caster.definition.basic_reach if caster.get("enemy",false) and caster.get("definition") != null else 1
	var result: Array[Vector2i] = []
	var directions: Array = [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]
	if caster.get("enemy",false) and caster.get("definition") != null:
		if caster.definition.basic_shape==UnitDefinition.BasicShape.VERTICAL: directions = [Vector2i.UP,Vector2i.DOWN]
		elif caster.definition.basic_shape==UnitDefinition.BasicShape.HORIZONTAL: directions = [Vector2i.LEFT,Vector2i.RIGHT]
	for direction in directions:
		for distance in range(1,reach+1): result.append(direction * distance)
	return result

static func targets(models: Array, caster: Dictionary, columns: int, rows: int) -> Array:
	var result: Array = []
	var attack_offsets := offsets(caster)
	var heals := healing(caster)
	for target in models:
		if target.hp <= 0 or target.id == caster.id: continue
		if (target.enemy == caster.enemy) != heals: continue
		for offset in attack_offsets:
			var cell: Vector2i = caster.p + offset
			if cell.x < 0 or cell.y < 0 or cell.x >= columns or cell.y >= rows: continue
			if Rect2i(target.p, Vector2i.ONE * target.size).has_point(cell):
				result.append(target.id)
				break
	return result

static func cells(caster: Dictionary, columns: int, rows: int) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	for offset in offsets(caster):
		var cell: Vector2i = caster.p + offset
		if cell.x >= 0 and cell.y >= 0 and cell.x < columns and cell.y < rows:
			result.append(cell)
	return result

static func description(caster: Dictionary) -> String:
	var scope = GameText.text("up/down/left/right 1 tile each")
	if offsets(caster).size()==8: scope = GameText.text("up/down/left/right 2 tiles each")
	if caster.get("enemy",false) and caster.get("definition") != null:
		if caster.definition.basic_shape==UnitDefinition.BasicShape.VERTICAL: scope = GameText.text("up/down 2 tiles each")
		elif caster.definition.basic_shape==UnitDefinition.BasicShape.HORIZONTAL: scope = GameText.text("left/right 2 tiles each")
	var effect = GameText.text("Physical damage: ATK against DEF.")
	if magical(caster): effect = GameText.text("%s magic damage: MATK against MDEF.") % GameText.text(SkillDefinition.Element.keys()[profile(caster).element].capitalize())
	if healing(caster): effect = GameText.text("Restore nearby allies by MATK x1.0 (no self-heal).")
	if caster.get("enemy",false):
		return GameText.text("Centered on this unit: %s. %s Acts independently when its countdown reaches zero. Units do not block the area.") % [scope,effect]
	if healing(caster): return GameText.text("When this Cleric is an Attacker or Linker in a pincer, restores allies one cell up/down/left/right from the Cleric using MATK x1.0. No self-heal, revival or enemy damage. Uses no skill slot; link healing keeps its separate area.")
	return GameText.text("When two allies enclose a continuous row or column of enemies, each Attacker hits every enemy between them once. Empty cells and obstacles prevent forming that pincer. %s Linkers do not use damaging basics; Clerics instead heal around themselves. Uses no link skill slot.") % effect
