@tool
extends Node2D

@export var unit_id: int = 0
@export var grid_position: Vector2i = Vector2i.ZERO:
	set(value):
		grid_position = value
		if Engine.is_editor_hint():
			position = Vector2(value) * cell_size
@export var definition: UnitDefinition:
	set(value):
		definition = value
		if is_node_ready():
			_apply_definition()
@export var enemy: bool = false
@export_range(32, 160) var cell_size: float = 82.0
@export_range(16, 160) var portrait_width: float = 80.0
@export var ally_border: Color = Color("e7dfc5")
@export var enemy_border: Color = Color("e58d79")
## Decorative 9-slice rim drawn over the portrait bounds (gold for allies, iron for enemies).
@export var ally_frame_texture: Texture2D = preload("res://assets/ui/frames/tile_ally.png")
@export var enemy_frame_texture: Texture2D = preload("res://assets/ui/frames/tile_enemy.png")
@export_group("Card Appearance")
@export var ally_health_color: Color = Color(0.51, 0.79, 0.65, 1)
@export var enemy_health_color: Color = Color("e05252")
@export_range(0.0, 16.0, 0.5) var corner_radius: float = 6.0
@export_range(0.0, 1.0, 0.05) var portrait_softness: float = 0.12
@export_range(0, 4) var border_width: int = 0
@export_range(0.5, 1.0, 0.01) var portrait_opacity: float = 1.0
@export_range(0.75, 1.5, 0.01) var portrait_brightness: float = 1.18
@export_range(0.0, 0.5, 0.01) var edge_light: float = 0.08
@export_range(0.0, 0.6, 0.01) var contact_shadow_opacity: float = 0.48
@export_group("Thin Chip Surface")
@export var chip_tint: Color = Color(0.055, 0.11, 0.14, 0.76)
@export var chip_edge_tint: Color = Color(0.025, 0.04, 0.05, 0.92)
@export var ally_chip_tint: Color = Color(0.95, 0.93, 0.86, 0.88)
@export var ally_chip_edge_tint: Color = Color(0.48, 0.45, 0.36, 0.92)
@export_range(0.0, 4.0, 0.1) var chip_thickness: float = 1.6
@export_range(0.0, 1.0, 0.05) var chip_rim_opacity: float = 0.65
@export_range(0.0, 0.2, 0.005) var chip_sheen_opacity: float = 0.075
@export_range(0.0, 8.0, 0.5) var chip_shadow_size: float = 4.0
@export var chip_shadow_offset: Vector2 = Vector2(1.2, 3.0)
@export_group("Health Gauge")
@export_range(1.0, 4.0, 0.5) var health_groove_padding: float = 2.0
@export var health_groove_well: Color = Color(0.025, 0.035, 0.035, 1.0)
@export var health_groove_lip: Color = Color(0.82, 0.79, 0.68, 0.9)
@export_group("Role Mark")
@export_range(0.0, 1.0, 0.05) var mark_shadow_opacity: float = 0.40
@export_range(0.0, 3.0, 0.25) var mark_lift: float = 0.5
const ROUND_SHADER = preload("res://assets/shaders/rounded_portrait.gdshader")
const CHIP_SHADER = preload("res://assets/shaders/chip_surface.gdshader")
const HEALTH_GROOVE_SHADER = preload("res://assets/shaders/health_groove.gdshader")
const ROLE_ICONS = {0: preload("res://assets/ui/icons/roles/sword.svg"), 7: preload("res://assets/ui/icons/roles/axe.svg"), 1: preload("res://assets/ui/icons/roles/bow.svg"), 8: preload("res://assets/ui/icons/roles/mage.svg"), 11: preload("res://assets/ui/icons/roles/holy.svg")}
@export_group("Enemy Countdown")
@export var countdown_color: Color = Color("f4e8c7")
@export var urgent_countdown_color: Color = Color("ffb08c")
@export_group("Movement Feel")
## Immediate finger tracking by default; disable only for the older eased feel.
@export var direct_drag_tracking: bool = true
@export_range(10, 150) var drag_follow_speed: float = 70.0
@export_range(5, 60) var settle_speed: float = 24.0
var target_position: Vector2
var drag_target_position: Vector2
var is_dragged: bool = false
var combat_speed: float = 1.0
var _rest_z_index: int = 0
var _editor_signature: String = ""
var _runtime_state: Dictionary = {}
@export_group("Hit Feedback")
@export_range(0.08, 0.3, 0.01) var hit_recovery_time: float = 0.16
@export_range(0.0, 8.0, 0.5) var hit_recoil_pixels: float = 6.0
var _hit_remaining: float = 0.0
var _hit_direction := Vector2.RIGHT
var _hit_strength: float = 1.0

func play_hit(direction: Vector2, strength: float = 1.0):
	_hit_remaining = hit_recovery_time
	_hit_direction = direction.normalized() if direction.length_squared()>0.001 else Vector2.RIGHT
	_hit_strength = clampf(strength,0.5,1.4)


func _ready():
	_rest_z_index = z_index
	target_position = Vector2(grid_position) * cell_size
	position = target_position
	_apply_definition()

# Tool-script reloads can temporarily leave the previous Resource schema attached.
# Check the exported schema before reading it, then retry on the next editor frame.
func _definition_state(source: Resource = null) -> Dictionary:
	var resource: Resource = source if source != null else definition
	if not is_instance_valid(resource): return {}
	var properties := {}
	for property in resource.get_property_list(): properties[property.name] = true
	var state := {}
	for field in ["max_hp","footprint","portrait","role","action_interval"]:
		if not properties.has(field): return {}
		state[field] = resource.get(field)
	for field in ["max_hp","footprint","role","action_interval"]:
		if typeof(state[field]) != TYPE_INT: return {}
	if state.max_hp < 1 or state.footprint < 1 or state.action_interval < 1: return {}
	if not ROLE_ICONS.has(state.role) and state.role != UnitDefinition.Role.NONE: return {}
	if state.portrait != null and not state.portrait is Texture2D: return {}
	return state

func _visual_nodes_ready() -> bool:
	for path in ["Visuals/Portrait","Visuals/Frame","Visuals/HealthBar","Visuals/HealthValue","Visuals/Selection","Visuals/RoleBadge/Icon","Visuals/TurnBadge"]:
		if not has_node(path): return false
	return true

func _apply_definition():
	_runtime_state.clear()
	var state := _definition_state()
	if state.is_empty() or not _visual_nodes_ready(): return
	_runtime_state = state
	$Visuals.scale = Vector2.ONE * state.footprint * cell_size / 82.0
	$Visuals/Portrait.texture = state.portrait
	$Visuals/Portrait.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	if state.portrait != null:
		$Visuals/Portrait.scale = Vector2.ONE * portrait_width / state.portrait.get_width()
	# All geometry uses the same centered portrait bounds within the 82px template.
	var inset = (82.0 - portrait_width) * 0.5
	var bounds = Rect2(Vector2.ONE * inset, Vector2.ONE * portrait_width)
	for path in ["Visuals/Frame", "Visuals/Shadow"]:
		var panel = get_node_or_null(path) as Control
		if panel != null:
			panel.position = bounds.position
			panel.size = bounds.size
	$Visuals/HealthBar.position = Vector2(inset + 6, inset + portrait_width - 8)
	$Visuals/HealthBar.size = Vector2(portrait_width - 12, 4)
	var status_marks := get_node_or_null("Visuals/StatusMarks")
	if status_marks != null:
		status_marks.scale = Vector2.ONE/state.footprint
		status_marks.position = $Visuals/HealthBar.position+Vector2($Visuals/HealthBar.size.x,-3.0/state.footprint)-Vector2.ONE*float(status_marks.mark_size)/state.footprint
	_apply_health_groove()
	$Visuals/RoleBadge.position = bounds.position + Vector2.ONE
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0, 0, 0, 0)
	style.border_color = enemy_border if enemy else ally_border
	style.set_border_width_all(border_width if typeof(border_width) == TYPE_INT else 0)
	style.set_corner_radius_all(int(corner_radius))
	style.anti_aliasing = true
	var shadow = style.duplicate() as StyleBoxFlat
	shadow.border_color = Color.TRANSPARENT
	shadow.set_border_width_all(0)
	shadow.shadow_color = Color(0.01,0.025,0.03,contact_shadow_opacity if typeof(contact_shadow_opacity) in [TYPE_INT,TYPE_FLOAT] else 0.48)
	shadow.shadow_size = int(chip_shadow_size) if typeof(chip_shadow_size) in [TYPE_INT,TYPE_FLOAT] else 4
	shadow.shadow_offset = chip_shadow_offset if chip_shadow_offset is Vector2 else Vector2(1.2,3.0)
	var shadow_panel = get_node_or_null("Visuals/Shadow")
	if shadow_panel != null: shadow_panel.add_theme_stylebox_override("panel",shadow)
	_apply_chip_surface(bounds, state.footprint)
	var shader_material := ShaderMaterial.new()
	shader_material.shader = ROUND_SHADER
	shader_material.set_shader_parameter("corner_ratio",corner_radius/maxf(1,portrait_width))
	shader_material.set_shader_parameter("softness",portrait_softness if typeof(portrait_softness) in [TYPE_INT,TYPE_FLOAT] else 0.12)
	shader_material.set_shader_parameter("opacity",portrait_opacity if typeof(portrait_opacity) in [TYPE_INT,TYPE_FLOAT] else 1.0)
	shader_material.set_shader_parameter("brightness",portrait_brightness if typeof(portrait_brightness) in [TYPE_INT,TYPE_FLOAT] else 1.18)
	shader_material.set_shader_parameter("edge_light",edge_light if typeof(edge_light) in [TYPE_INT,TYPE_FLOAT] else 0.08)
	if state.portrait is AtlasTexture and state.portrait.atlas != null:
		var atlas_extent := Vector2(state.portrait.atlas.get_width(),state.portrait.atlas.get_height())
		shader_material.set_shader_parameter("atlas_offset",state.portrait.region.position/atlas_extent)
		shader_material.set_shader_parameter("atlas_size",state.portrait.region.size/atlas_extent)
	$Visuals/Portrait.material = shader_material
	$Visuals/RoleBadge.visible = state.role != UnitDefinition.Role.NONE
	$Visuals/RoleBadge/Icon.texture = ROLE_ICONS.get(state.role)
	var mark_shadow := get_node_or_null("Visuals/RoleBadge/MarkShadow") as TextureRect
	if mark_shadow != null:
		mark_shadow.texture = ROLE_ICONS.get(state.role)
		mark_shadow.modulate = Color(0.015,0.035,0.045,mark_shadow_opacity if typeof(mark_shadow_opacity) in [TYPE_INT,TYPE_FLOAT] else 0.40)
		var lift: float = mark_lift if typeof(mark_lift) in [TYPE_INT,TYPE_FLOAT] else 0.5
		mark_shadow.position = $Visuals/RoleBadge/Icon.position + Vector2(0.5,lift)
	$Visuals/RoleBadge.tooltip_text = tr(UnitDefinition.role_display_label(state.role))
	$Visuals/TurnBadge.visible = enemy
	_update_countdown(state.action_interval)
	$Visuals/RoleBadge.scale = Vector2.ONE/state.footprint
	$Visuals/TurnBadge.scale = Vector2.ONE/state.footprint
	$Visuals/TurnBadge.position.x = bounds.end.x - 34.0/state.footprint - 2.0/state.footprint
	$Visuals/TurnBadge.position.y = bounds.position.y - 2.0
	$Visuals/TurnBadge.size = Vector2(34,29)
	$Visuals/Frame.add_theme_stylebox_override("panel", style)
	var ornament := get_node_or_null("Visuals/Ornament") as NinePatchRect
	if ornament != null:
		ornament.texture = enemy_frame_texture if enemy else ally_frame_texture
		ornament.position = bounds.position
		ornament.size = bounds.size
		ornament.visible = ornament.texture != null
	_apply_health_style(enemy, ally_health_color, enemy_health_color)
	$Visuals/HealthBar.max_value = state.max_hp
	$Visuals/HealthBar.value = state.max_hp
	$Visuals/HealthValue.text = str(state.max_hp)

func _apply_chip_surface(bounds: Rect2, footprint: int):
	# Separate editable nodes keep the transparent character artwork intact.
	var base := get_node_or_null("Visuals/ChipBase") as Panel
	var edge := get_node_or_null("Visuals/ChipEdge") as Panel
	var surface := get_node_or_null("Visuals/ChipSurface") as ColorRect
	if base == null or edge == null or surface == null: return
	var thickness: float = chip_thickness if typeof(chip_thickness) in [TYPE_INT,TYPE_FLOAT] else 1.6
	var face_tint: Color = chip_tint if chip_tint is Color else Color(0.055,0.11,0.14,0.76)
	var edge_tint: Color = chip_edge_tint if chip_edge_tint is Color else Color(0.025,0.04,0.05,0.92)
	if not enemy:
		face_tint = ally_chip_tint if ally_chip_tint is Color else Color(0.95,0.93,0.86,0.88)
		edge_tint = ally_chip_edge_tint if ally_chip_edge_tint is Color else Color(0.48,0.45,0.36,0.92)
	for panel in [base, edge]:
		panel.position = bounds.position
		panel.size = bounds.size
		var plate := StyleBoxFlat.new()
		plate.bg_color = face_tint
		if panel == edge:
			plate.draw_center = false
			plate.border_color = edge_tint
			plate.set_border_width_all(1)
			plate.border_width_bottom = 2
		plate.set_corner_radius_all(int(corner_radius))
		plate.anti_aliasing = true
		panel.add_theme_stylebox_override("panel", plate)
	edge.position.y += thickness / maxf(1, footprint)
	surface.position = bounds.position
	surface.size = bounds.size
	var glaze := ShaderMaterial.new()
	glaze.shader = CHIP_SHADER
	glaze.set_shader_parameter("surface_size", bounds.size)
	glaze.set_shader_parameter("radius", corner_radius)
	glaze.set_shader_parameter("rim_opacity", chip_rim_opacity if typeof(chip_rim_opacity) in [TYPE_INT,TYPE_FLOAT] else 0.65)
	glaze.set_shader_parameter("sheen_opacity", chip_sheen_opacity if typeof(chip_sheen_opacity) in [TYPE_INT,TYPE_FLOAT] else 0.075)
	surface.material = glaze

func _apply_health_groove():
	var groove := get_node_or_null("Visuals/HealthGroove") as ColorRect
	if groove == null: return
	var bar := $Visuals/HealthBar as ProgressBar
	var padding: float = health_groove_padding if typeof(health_groove_padding) in [TYPE_INT,TYPE_FLOAT] else 2.0
	groove.position = bar.position - Vector2.ONE * padding
	groove.size = bar.size + Vector2.ONE * padding * 2.0
	var shader_material := ShaderMaterial.new()
	shader_material.shader = HEALTH_GROOVE_SHADER
	shader_material.set_shader_parameter("groove_size", groove.size)
	shader_material.set_shader_parameter("well_tint", health_groove_well if health_groove_well is Color else Color(0.025,0.035,0.035,1.0))
	shader_material.set_shader_parameter("lip_tint", health_groove_lip if health_groove_lip is Color else Color(0.82,0.79,0.68,0.9))
	groove.material = shader_material

func _apply_health_style(enemy_side: bool, ally_color: Variant, enemy_color: Variant):
	var bar := get_node_or_null("Visuals/HealthBar") as ProgressBar
	if bar == null: return
	var source = bar.get_theme_stylebox("fill")
	if not source is StyleBoxFlat: return
	# New exported fields can be null on existing tool instances during reload.
	var tint: Variant = enemy_color if enemy_side else ally_color
	if not tint is Color:
		tint = Color("e05252") if enemy_side else Color(0.51, 0.79, 0.65, 1)
	# Keep the copied style local to this instance.
	var health_fill := source.duplicate() as StyleBoxFlat
	health_fill.bg_color = tint
	bar.add_theme_stylebox_override("fill", health_fill)

func sync(model: Dictionary, selected: bool, board_cell_size: float, temporary_statuses: Array = []):
	# Runtime definitions are reapplied on assignment; editor reloads still validate live.
	var state: Dictionary = _definition_state() if Engine.is_editor_hint() else _runtime_state
	if state.is_empty() or not _visual_nodes_ready(): return
	is_dragged = selected
	z_index = 20 if selected else _rest_z_index
	if cell_size != board_cell_size:
		cell_size = board_cell_size
		_apply_definition()
		# Reapplication replaces the cache; the previous dictionary was cleared.
		state = _runtime_state
		if state.is_empty(): return
	target_position = Vector2(model.p) * cell_size
	$Visuals/HealthBar.max_value = model.max_hp
	$Visuals/HealthBar.value = model.hp
	$Visuals/HealthValue.text = str(model.hp)
	var level_label = get_node_or_null("Visuals/LevelLabel")
	if level_label != null:
		level_label.visible = not model.enemy
		level_label.text = "Lv.%d" % model.get("level",1)
	var status = get_node_or_null("Visuals/Status")
	if status != null:
		# Keep incoming control warnings; active conditions use the compact mark.
		status.visible = model.get("incoming_control","")!=""
		status.text = tr(model.get("incoming_control",""))
	var status_marks := get_node_or_null("Visuals/StatusMarks")
	if status_marks != null: status_marks.sync(model,temporary_statuses)
	$Visuals/Selection.visible = selected
	$Visuals/TurnBadge.visible = model.enemy
	_update_countdown(int(model.get("action_in",state.action_interval)))
	$Visuals/TurnBadge.tooltip_text = tr("Enemy phases until this unit acts")
	visible = model.hp > 0

func follow_pointer(top_left: Vector2):
	drag_target_position = top_left
	if is_dragged and direct_drag_tracking: position = top_left

func _process(delta):
	if Engine.is_editor_hint():
		var state := _definition_state()
		if state.is_empty() or not _visual_nodes_ready():
			_editor_signature = ""
			return
		var signature = str([definition,state.max_hp,state.footprint,state.portrait,portrait_width,cell_size,enemy,ally_border,enemy_border,corner_radius,portrait_softness,border_width,portrait_opacity,portrait_brightness,edge_light,contact_shadow_opacity,chip_tint,chip_edge_tint,ally_chip_tint,ally_chip_edge_tint,chip_thickness,chip_rim_opacity,chip_sheen_opacity,chip_shadow_size,chip_shadow_offset,health_groove_padding,health_groove_well,health_groove_lip,mark_shadow_opacity,mark_lift,countdown_color,urgent_countdown_color,ally_health_color,enemy_health_color,state.role,state.action_interval,ally_frame_texture,enemy_frame_texture])
		if signature != _editor_signature:
			_editor_signature = signature
			_apply_definition()
	else:
		var was_hit := _hit_remaining>0.0
		_hit_remaining = maxf(0.0,_hit_remaining-delta*combat_speed)
		if was_hit:
			var recovery := _hit_remaining/hit_recovery_time
			$Visuals.position = _hit_direction*hit_recoil_pixels*_hit_strength*recovery*recovery
			var portrait_material = $Visuals/Portrait.material as ShaderMaterial
			if portrait_material!=null: portrait_material.set_shader_parameter("hit_flash",minf(0.85,recovery*recovery*_hit_strength))
		var destination = drag_target_position if is_dragged else target_position
		var speed = drag_follow_speed if is_dragged else settle_speed * combat_speed
		# Exponential smoothing has the same response at different frame rates.
		position = destination if is_dragged and direct_drag_tracking else position.lerp(destination, 1.0 - exp(-speed * delta))
		if position.distance_squared_to(destination) < 0.04:
			position = destination

func _update_countdown(value: int):
	$Visuals/TurnBadge.text = str(value)
	var tint: Variant = urgent_countdown_color if value <= 1 else countdown_color
	if not tint is Color: tint = Color("ffb08c") if value <= 1 else Color("f4e8c7")
	if $Visuals/TurnBadge.get_theme_color("font_color") != tint:
		$Visuals/TurnBadge.add_theme_color_override("font_color",tint)
