extends Node2D

signal link_announced(caster_id: int, attacker_id: int, skill_name: String)

@export var link_callout_scene: PackedScene = preload("res://scenes/effects/link_callout.tscn")
@export var effect_scene: PackedScene
@export_range(0, 20) var shake_strength: float = 7.0
@export_range(0, 1) var flash_duration: float = 0.1
@export_range(24.0, 72.0, 2.0) var number_stack_gap: float = 48.0

var hit_serial: int = 0
var playback_speed: float = 1.0
@export var link_flames_enabled: bool = true
@export_range(0.2, 1.0, 0.05) var link_flame_duration: float = 0.6
@export var link_magic_enabled: bool = true
@export_range(0.2, 1.0, 0.05) var link_magic_duration: float = 0.6
@export var link_weapons_enabled: bool = true
@export_range(0.2, 1.0, 0.05) var link_weapon_duration: float = 0.55

func show_link_weapon(cells: Array, cell_size: float, weapon: int, origin: Vector2i, excluded: Array = []):
	if not link_weapons_enabled: return
	var effect_kind: String = {SkillDefinition.Weapon.SWORD:"tile_sword",SkillDefinition.Weapon.AXE:"tile_axe",SkillDefinition.Weapon.BOW:"tile_bow"}.get(weapon,"")
	if effect_kind.is_empty(): return
	for cell in cells:
		if cell in excluded: continue
		var direction := Vector2(cell-origin)
		spawn({"kind":effect_kind,"p":(Vector2(cell)+Vector2.ONE*0.5)*cell_size,"color":Color.WHITE,"max":link_weapon_duration,"cell_size":cell_size,"direction":direction,"visual_delay":minf(direction.length()*0.025,0.12)})

func show_link_magic(cells: Array, cell_size: float, element: int, healing: bool, excluded: Array = []):
	var visible_cells := cells.filter(func(cell): return healing or cell not in excluded)
	if not healing and element == SkillDefinition.Element.FIRE:
		show_link_flames(visible_cells,cell_size)
		return
	if not link_magic_enabled: return
	var effect_kind := "tile_holy" if healing else ""
	if not healing and element == SkillDefinition.Element.WATER: effect_kind = "tile_water"
	if not healing and element == SkillDefinition.Element.LIGHTNING: effect_kind = "tile_lightning"
	if effect_kind.is_empty(): return
	for cell in visible_cells:
		spawn({"kind":effect_kind,"p":(Vector2(cell)+Vector2.ONE*0.5)*cell_size,"color":Color.WHITE,"max":link_magic_duration,"cell_size":cell_size})

func show_link_flames(cells: Array, cell_size: float):
	if not link_flames_enabled: return
	for cell in cells:
		spawn({"kind":"tile_fire","p":(Vector2(cell)+Vector2.ONE*0.5)*cell_size,"color":Color("ff7028"),"max":link_flame_duration,"cell_size":cell_size})

func spawn(data: Dictionary):
	if data.get("kind") in ["hit", "heal"]:
		data = data.duplicate()
		# Lift earlier figures for this recipient before placing the next one.
		for previous in get_children():
			if previous.has_meta("link_owner") or previous.is_queued_for_deletion(): continue
			if previous.kind in ["hit","heal"] and previous.position.distance_to(data.p)<1.0:
				previous.number_offset.y -= number_stack_gap
		data["number_offset"] = data.get("number_offset",Vector2((hit_serial % 3 - 1) * 8,0))
		hit_serial += 1
	var effect = effect_scene.instantiate()
	add_child(effect)
	effect.configure(data)
	effect.playback_speed = playback_speed

func clear():
	for child in get_children():
		child.queue_free()

func show_link(caster: Dictionary, skill: SkillDefinition, attacker: Dictionary, field_size: Vector2):
	var active: Array = []
	# Query metadata rather than conflating number effects with attacker-specific text.
	active = get_children().filter(func(child): return child.has_meta("link_owner") and child.get_meta("link_owner")==attacker.id and not child.is_queued_for_deletion())
	for child in active:
		child.stack_slot+=1
		if child.stack_slot>=3: child.queue_free()
	var label = link_callout_scene.instantiate()
	label.set_meta("link_owner",attacker.id)
	add_child(label)
	var cell: float = get_parent().get_parent().board.cell_size
	var center: Vector2 = (Vector2(attacker.p)+Vector2.ONE*float(attacker.size)*0.5)*cell
	var origin := Vector2(clampf(center.x-label.width*0.5,4.0,maxf(4.0,field_size.x-label.width-4.0)),clampf(center.y-cell*0.8,104.0,field_size.y-48.0))
	for other in get_children():
		if other==label or not other.has_meta("link_owner") or other.get_meta("link_owner")==attacker.id or other.is_queued_for_deletion(): continue
		var occupied := Rect2(other.anchor-Vector2(0,other.stack_slot*48.0),Vector2(other.width,44))
		if Rect2(origin,Vector2(label.width,44)).intersects(occupied):
			origin.y = origin.y+50.0 if origin.y+94.0<field_size.y else origin.y-50.0
	label.configure(caster,skill,attacker,origin)
	link_announced.emit(caster.id,attacker.id,skill.display_name)
	label.playback_speed = playback_speed

func pending_number_time() -> float:
	var remaining: float = 0.0
	for effect in get_children():
		if effect.has_meta("link_owner") or effect.is_queued_for_deletion(): continue
		if effect.kind in ["hit","heal"]:
			remaining = maxf(remaining,effect.lifetime-effect.age)
	return maxf(0.0,remaining)
