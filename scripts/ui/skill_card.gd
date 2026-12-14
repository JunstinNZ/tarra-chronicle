extends Button
## Mobile skill card for the unit sheet: a 5 x 5 range glyph (or icon), the
## skill name, an optional corner tag and link pips (filled = Linkers needed).

const CELL := 12.0
const GAP := 2.0
const GRID_CELLS := 5
const COLOR_EMPTY := Color(1, 1, 1, 0.10)
const COLOR_CENTER := Color(0.95, 0.85, 0.56)
const COLOR_DAMAGE := Color(1.0, 0.42, 0.30)
const COLOR_HEAL := Color(0.45, 0.88, 0.55)
const COLOR_CHAIN := Color(0.50, 0.88, 0.82)
const COLOR_PIP_ON := Color(0.50, 0.88, 0.82)
const COLOR_PIP_RIM := Color(0.79, 0.64, 0.36)

var cells: Array[Vector2i] = []
var cell_color: Color = COLOR_DAMAGE
var show_center: bool = true
var icon_texture: Texture2D
var icon_tint: Color = Color.WHITE
var big_text: String = ""
var pips: int = 0
var title_label: Label
var tag_label: Label

func _init():
	custom_minimum_size = Vector2(150, 146)
	toggle_mode = true
	text = ""
	clip_contents = true
	focus_mode = Control.FOCUS_NONE
	title_label = Label.new()
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title_label.max_lines_visible = 2
	title_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_label.add_theme_font_size_override("font_size", 18)
	title_label.add_theme_color_override("font_color", Color(0.96, 0.93, 0.83))
	title_label.position = Vector2(6, 88)
	title_label.size = Vector2(138, 54)
	add_child(title_label)
	tag_label = Label.new()
	tag_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tag_label.add_theme_font_size_override("font_size", 14)
	tag_label.add_theme_color_override("font_color", Color(0.79, 0.72, 0.56))
	tag_label.position = Vector2(10, 4)
	add_child(tag_label)
	for state in ["normal", "hover", "focus", "disabled"]:
		add_theme_stylebox_override(state, _style(false))
	add_theme_stylebox_override("pressed", _style(true))
	add_theme_stylebox_override("hover_pressed", _style(true))

static func _style(selected: bool) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = Color(0.11, 0.27, 0.25) if selected else Color(0.045, 0.13, 0.13)
	box.border_color = Color(0.95, 0.85, 0.56) if selected else Color(0.79, 0.64, 0.36, 0.35)
	box.set_border_width_all(3 if selected else 2)
	box.set_corner_radius_all(12)
	if selected:
		box.shadow_color = Color(0.95, 0.85, 0.56, 0.35)
		box.shadow_size = 8
	return box

func set_title(value: String):
	title_label.text = value
	tooltip_text = value

func set_tag(value: String):
	tag_label.text = value

func _draw():
	var top := 26.0
	if icon_texture != null:
		var side := 56.0
		draw_texture_rect(icon_texture, Rect2(Vector2((size.x - side) * 0.5, top + 2), Vector2(side, side)), false, icon_tint)
	elif not big_text.is_empty():
		var font := get_theme_default_font()
		var font_size := 44
		var width := font.get_string_size(big_text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
		draw_string(font, Vector2((size.x - width) * 0.5, top + 48), big_text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, COLOR_CENTER)
	else:
		var span := GRID_CELLS * CELL + (GRID_CELLS - 1) * GAP
		var origin := Vector2((size.x - span) * 0.5, top)
		var half := 2
		for y in range(GRID_CELLS):
			for x in range(GRID_CELLS):
				var offset := Vector2i(x - half, y - half)
				var color := COLOR_EMPTY
				if offset == Vector2i.ZERO and show_center: color = COLOR_CENTER
				elif offset in cells: color = cell_color
				draw_rect(Rect2(origin + Vector2(x, y) * (CELL + GAP), Vector2(CELL, CELL)), color)
	if pips > 0:
		for i in range(3):
			var center := Vector2(size.x - 44 + i * 14, 14)
			draw_circle(center, 5.5, COLOR_PIP_ON if i < pips else Color(1, 1, 1, 0.12))
			draw_arc(center, 5.5, 0, TAU, 16, COLOR_PIP_RIM, 1.0, true)
