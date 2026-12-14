extends Node2D

@export_range(0.05, 0.5, 0.01) var enter_duration: float = 0.16
@export_range(0.05, 0.6, 0.01) var exit_duration: float = 0.20
@export_range(0.0, 80.0, 2.0) var slide_distance: float = 32.0
@export_range(260.0, 460.0, 4.0) var panel_width: float = 460.0
@export_range(60.0, 120.0, 2.0) var panel_height: float = 100.0
@export var portrait_size: Vector2 = Vector2(220.0,440.0)
@export var portrait_top: float = 12.0
@export var portrait_bottom: float = 12.0
@export_range(140.0, 280.0, 2.0) var text_column_offset: float = 230.0
@export_range(0.02, 0.4, 0.01) var upper_anchor_ratio: float = 0.04
@export_range(0.6, 0.85, 0.01) var lower_anchor_ratio: float = 0.70
@export_range(6.0, 24.0, 1.0) var safe_margin: float = 12.0
@export_range(1, 3, 1) var summary_rows: int = 3
var owners: Array[int] = []
var entries: Array = []
var age: float = 0.0
var exiting: bool = false
var exit_age: float = 0.0
var origins: Array[Vector2] = []
var visual_bounds: Array[Rect2] = []
@onready var battle = get_parent().get_parent()

func _ready():
	clear()
	LanguageSettings.language_changed.connect(_refresh_text)

func present(data: Array) -> bool:
	var incoming: Array[int] = []
	for entry in data:
		if incoming.size()<2: incoming.append(entry.owner.id)
	if incoming==owners: return false
	owners = incoming
	entries = data.slice(0,2)
	age = 0.0
	exiting = false
	exit_age = 0.0
	for i in range(2):
		get_child(i).visible = i<entries.size()
		if i>=entries.size(): continue
		var definition: UnitDefinition = entries[i].owner.definition
		get_child(i).get_node("Portrait").texture = definition.full_body if definition.full_body!=null else definition.portrait
	visible = not entries.is_empty()
	_refresh_text()
	_process(0.0)
	return true

func announce(caster: Dictionary, skill: SkillDefinition, attacker: Dictionary):
	var index: int = owners.find(attacker.id)
	if index<0: return
	entries[index]["active_caster"] = caster.name
	entries[index]["active_skill"] = skill.display_name
	_refresh_text()

func _skill_groups(entry: Dictionary) -> Array:
	var groups: Array = []
	for activation in entry.skills:
		var found := false
		for group in groups:
			if group.skill == activation.skill:
				group.count += 1
				found = true
				break
		if not found: groups.append({"skill":activation.skill,"count":1})
	return groups

func _refresh_text():
	for i in range(entries.size()):
		var panel = get_child(i)
		var groups: Array = _skill_groups(entries[i])
		var pages := maxi(1,ceili(float(groups.size())/summary_rows))
		var page := clampi(int(entries[i].get("page",0)),0,pages-1)
		var active: String = entries[i].get("active_skill","")
		for index in range(groups.size()):
			if groups[index].skill == active: page = floori(float(index)/summary_rows)
		panel.get_node("Owner").text = GameText.text(entries[i].owner.name)+" · LINK"+("  %d/%d" % [page+1,pages] if pages>1 else "")
		var names: PackedStringArray = []
		for index in range(page*summary_rows,mini(groups.size(),(page+1)*summary_rows)):
			var group: Dictionary = groups[index]
			var text := GameText.text(group.skill)
			if group.count>1: text += " ×%d" % group.count
			names.append(("› " if group.skill==active else "")+text)
		panel.get_node("Skill").text = "\n".join(names)
	_layout()

func _fit_list(label: Label, width: float, _available: float) -> float:
	label.size.x = width
	label.add_theme_font_size_override("font_size",18)
	label.size.y = float(label.get_line_count()*label.get_line_height())+14.0
	return label.size.y

func _layout():
	origins.clear()
	visual_bounds.clear()
	var extent: Vector2 = Vector2(battle.board.columns,battle.board.rows)*battle.board.cell_size
	var width: float = minf(panel_width,extent.x-safe_margin*2.0)
	var max_height: float = (extent.y-safe_margin*3.0)*0.5 if entries.size()==2 else extent.y-safe_margin*2.0
	var art_scale: float = minf(1.0,minf((extent.x-safe_margin*2.0)/portrait_size.x,(extent.y-safe_margin*2.0)/portrait_size.y))
	var art_size: Vector2 = portrait_size*art_scale
	for i in range(entries.size()):
		var panel = get_child(i)
		var lower: bool = int(entries[i].get("slot",i))==1
		var heading: Label = panel.get_node("Owner")
		var label: Label = panel.get_node("Skill")
		var text_width: float = minf(width-28.0,maxf(180.0,width-text_column_offset-22.0))
		var available: float = max_height-62.0
		var list_height: float = _fit_list(label,text_width,available)
		if list_height>available:
			text_width = width-28.0
			list_height = _fit_list(label,text_width,available)
		var text_left: float = 14.0 if lower else width-text_width-14.0
		heading.position = Vector2(text_left,9.0)
		heading.size = Vector2(text_width,32.0)
		var face: Font = heading.get_theme_font("font")
		var heading_size: int = 22
		while heading_size>10 and face.get_string_size(heading.text,HORIZONTAL_ALIGNMENT_LEFT,-1,heading_size).x>text_width: heading_size-=1
		heading.add_theme_font_size_override("font_size",heading_size)
		label.position = Vector2(text_left,43.0)
		var height: float = maxf(panel_height,43.0+list_height+8.0)
		panel.get_node("Backdrop").size = Vector2(width,height)
		panel.get_node("Accent").size = Vector2(width,2.0)
		panel.get_node("TextPlate").position = Vector2(text_left-8.0,4.0)
		panel.get_node("TextPlate").size = Vector2(text_width+16.0,height-8.0)
		var desired_y: float = extent.y*(lower_anchor_ratio if lower else upper_anchor_ratio)
		var min_y: float = safe_margin
		var max_y: float = extent.y-safe_margin-height
		if entries.size()==2:
			if lower: min_y = extent.y*0.5+safe_margin*0.5
			else: max_y = extent.y*0.5-safe_margin*0.5-height
		var origin := Vector2(extent.x-width-safe_margin if lower else safe_margin,clampf(desired_y,min_y,max_y))
		origins.append(origin)
		var portrait = panel.get_node("Portrait")
		var art_origin := Vector2(extent.x-art_size.x-safe_margin if lower else safe_margin,extent.y-art_size.y-maxf(safe_margin,portrait_bottom) if lower else maxf(safe_margin,portrait_top))
		portrait.position = art_origin-origin
		portrait.size = art_size
		var bounds := Rect2(Vector2.ZERO,Vector2(width,height)).merge(Rect2(portrait.position,portrait.size))
		visual_bounds.append(bounds)

func _apply_frame(alpha: float, travel: float):
	var extent: Vector2 = Vector2(battle.board.columns,battle.board.rows)*battle.board.cell_size
	for i in range(origins.size()):
		var requested: float = travel*slide_distance*(-1.0 if int(entries[i].get("slot",i))==0 else 1.0)
		var bounds: Rect2 = visual_bounds[i]
		var low: float = safe_margin-origins[i].x-bounds.position.x
		var high: float = extent.x-safe_margin-origins[i].x-bounds.end.x
		# Never slide any part of the artwork or text past the visible field.
		var shift: float = clampf(requested,low,high)
		get_child(i).position = origins[i]+Vector2(shift,0)
		get_child(i).modulate.a = alpha

func _process(delta: float):
	if not visible: return
	if exiting:
		exit_age += delta*battle.battle_speed
		var fade: float = clampf(exit_age/exit_duration,0.0,1.0)
		_apply_frame(1.0-fade,fade)
		if fade>=1.0: clear()
		return
	age += delta*battle.battle_speed
	var progress: float = minf(1.0,age/enter_duration)
	_apply_frame(progress,1.0-progress)

func clear():
	exiting = false
	exit_age = 0.0
	owners.clear()
	entries.clear()
	origins.clear()
	visual_bounds.clear()
	for panel in get_children(): panel.hide()
	hide()

func show_skill_page(page: int):
	for entry in entries:
		entry["page"] = maxi(0,page)
		entry.erase("active_skill")
	_refresh_text()

func dismiss():
	if visible:
		exiting = true
		exit_age = 0.0
