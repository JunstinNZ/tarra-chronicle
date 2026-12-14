extends CanvasLayer
const SafeArea = preload("res://scripts/ui/safe_area.gd")
const SkillCard = preload("res://scripts/ui/skill_card.gd")

signal closed

@export var enemy_theme: Theme
var ally_theme: Theme
var ally_scenery: Texture2D
var ally_sheet: StyleBoxFlat
var ally_info: StyleBoxFlat
## Legacy list row scene; the mobile sheet builds SkillCard buttons instead.
@export var skill_row_scene: PackedScene
@export var design_size: Vector2 = Vector2(688, 1048)
@export_range(8, 48) var screen_margin: float = 16.0
var current_model: Dictionary = {}
var selected_skill: SkillDefinition
var selected_action_index: int = -1
var selected_stat: String = ""
var selected_slot: int = -1
var details_expanded: bool = false
@onready var content = $Screen/Sheet/Margin/Content

const STAT_KEYS := ["HP", "ATK", "DEF", "MATK", "MDEF"]
const INFO_COLLAPSED := Rect2(14, 880, 636, 86)
const INFO_EXPANDED := Rect2(14, 530, 636, 436)
const CHIP_DAMAGE := Color(0.96, 0.79, 0.71)
const CHIP_DAMAGE_TEXT := Color(0.54, 0.17, 0.07)
const CHIP_MAGIC := Color(0.8, 0.82, 0.98)
const CHIP_MAGIC_TEXT := Color(0.2, 0.22, 0.55)
const CHIP_HEAL := Color(0.79, 0.91, 0.8)
const CHIP_HEAL_TEXT := Color(0.1, 0.4, 0.2)
const CHIP_LINK := Color(0.79, 0.91, 0.87)
const CHIP_LINK_TEXT := Color(0.07, 0.35, 0.29)
const CHIP_PLAIN := Color(0.88, 0.84, 0.74)
const CHIP_PLAIN_TEXT := Color(0.16, 0.13, 0.09)

func _ready():
	var sheet_node := $Screen/Sheet as Control
	sheet_node.item_rect_changed.connect(_fit_sheet_frame)
	_fit_sheet_frame.call_deferred()
	ally_theme = $Screen.theme
	ally_scenery = content.get_node("Header/Scenery").texture
	ally_sheet = $Screen/Sheet.get_theme_stylebox("panel").duplicate()
	ally_info = content.get_node("SkillInfo").get_theme_stylebox("panel").duplicate()
	content.get_node("Footer/Close").pressed.connect(close)
	content.get_node("Toolbar/Close").pressed.connect(close)
	content.get_node("SkillInfo/More").pressed.connect(toggle_details)
	for key in STAT_KEYS:
		content.get_node("Stats/" + key + "Button").pressed.connect(select_stat.bind(key))
	get_viewport().size_changed.connect(_layout)
	_layout.call_deferred()
	LanguageSettings.language_changed.connect(_refresh_language)
	_set_details_expanded(false)
	hide()

func _layout():
	var extent := get_viewport().get_visible_rect().size
	var inset := SafeArea.insets(get_viewport())
	var usable := Vector2(extent.x - inset.left - inset.right, extent.y - inset.top - inset.bottom)
	var sheet := $Screen/Sheet as Control
	var ratio := minf((usable.x - screen_margin * 2.0) / design_size.x, (usable.y - screen_margin * 2.0) / design_size.y)
	sheet.size = design_size
	sheet.scale = Vector2.ONE * maxf(0.1, ratio)
	sheet.position = Vector2(inset.left, inset.top) + (usable - sheet.size * sheet.scale) * 0.5
	_fit_sheet_frame()

func _refresh_language():
	if not visible or current_model.is_empty(): return
	var previous_skill = selected_skill
	var previous_action = selected_action_index
	var previous_stat = selected_stat
	var previous_slot = selected_slot
	var previous_expanded = details_expanded
	var scroll: int = content.get_node("SkillsScroll").scroll_horizontal
	show_unit(get_parent()._details_model(current_model.id))
	if not previous_stat.is_empty(): select_stat(previous_stat)
	elif previous_skill != null and _skill_visible(previous_skill,previous_slot): select_skill(previous_skill, previous_slot)
	elif previous_action >= 0 and previous_action < current_model.get("special_actions",[]).size():
		select_action(current_model.special_actions[previous_action])
	_set_details_expanded(previous_expanded)
	content.get_node("SkillsScroll").set_deferred("scroll_horizontal",scroll)

func is_open() -> bool:
	return visible

func show_unit(model: Dictionary):
	current_model = model.duplicate(true)
	_set_details_expanded(false)
	content.get_node("Footer/Close").text = tr("Return to Camp") if model.get("camp_preview",false) else tr("Back to Battle")
	content.get_node("SkillInfo/More").text = GameText.text("Details")
	_apply_side(model.enemy)
	var definition: UnitDefinition = model.definition
	content.get_node("Header/Portrait").texture = definition.full_body if definition.full_body != null else definition.portrait
	var role_icon: Texture2D = null if definition.role == UnitDefinition.Role.NONE else load("res://assets/ui/icons/roles/%s.svg" % UnitDefinition.role_label(definition.role).to_lower())
	content.get_node("SkillInfo/Icon").texture = role_icon
	var identity: Control = content.get_node("Header/Identity")
	identity.get_node("Name").text = GameText.text(model.name)
	var side = GameText.text("ENEMY") if model.enemy else GameText.text("ALLY")
	var type_label := identity.get_node("Type") as Label
	type_label.text = side if definition.role==UnitDefinition.Role.NONE else "%s · %s" % [side,GameText.text(UnitDefinition.role_display_label(definition.role))]
	identity.get_node("RoleIcon").texture = role_icon
	identity.get_node("RoleIcon").visible = role_icon != null
	identity.get_node("RoleDisc").visible = role_icon != null
	var disc := (identity.get_node("RoleDisc") as Panel).get_theme_stylebox("panel").duplicate() as StyleBoxFlat
	disc.bg_color = _role_color(definition.role)
	identity.get_node("RoleDisc").add_theme_stylebox_override("panel", disc)
	type_label.position.x = 76.0 if role_icon != null else 30.0
	var badge := identity.get_node("Badge") as Control
	badge.size.x = type_label.position.x - badge.position.x + type_label.get_combined_minimum_size().x + 22.0
	var status_parts: PackedStringArray = []
	if model.hp<=0: status_parts.append(GameText.text("Knocked out"))
	if model.get("poison_turns",0)>0: status_parts.append(tr("Poison: %d turns") % model.poison_turns)
	identity.get_node("Status").text = " · ".join(status_parts)
	identity.get_node("Name").add_theme_font_size_override("font_size", 44 if definition.is_boss else 58)
	identity.get_node("Level").text = tr("Lv.%d") % model.get("level",1)
	var experience := identity.get_node("Experience") as Label
	var experience_bar := identity.get_node("ExperienceBar") as ProgressBar
	experience.visible = not model.enemy
	experience_bar.visible = not model.enemy
	if not model.enemy and model.get("level",1)<ProgressionRules.MAX_LEVEL:
		var level: int = model.get("level",1)
		var needed := ProgressionRules.total_for_level(level+1)-ProgressionRules.total_for_level(level)
		var earned := clampi(int(model.get("xp",0))-ProgressionRules.total_for_level(level),0,needed)
		experience.text = "EXP %d / %d" % [earned, needed]
		experience_bar.max_value = needed
		experience_bar.value = earned
	else:
		experience.text = tr("Maximum level")
		experience_bar.max_value = 1
		experience_bar.value = 1
	identity.get_node("Status").visible = not status_parts.is_empty()
	var stats = {"HP": "%d / %d" % [model.hp, model.max_hp], "ATK": str(model.atk), "DEF": str(model.def), "MATK": str(model.matk), "MDEF": str(model.mdef)}
	for key in stats:
		content.get_node("Stats/" + key).text = stats[key]
		content.get_node("Stats/" + key + "Button").text = ""
		if content.has_node("Stats/" + key + "Name"):
			content.get_node("Stats/" + key + "Name").text = GameText.text(key)
	var hp_bar := content.get_node("Stats/HPBar") as ProgressBar
	hp_bar.max_value = maxi(1, model.max_hp)
	hp_bar.value = clampi(model.hp, 0, model.max_hp)
	var hp_fill := hp_bar.get_theme_stylebox("fill").duplicate() as StyleBoxFlat
	var hp_ratio := float(model.hp) / float(maxi(1, model.max_hp))
	hp_fill.bg_color = Color(0.3, 0.78, 0.42) if hp_ratio > 0.5 else (Color(0.93, 0.72, 0.25) if hp_ratio > 0.25 else Color(0.9, 0.32, 0.27))
	hp_bar.add_theme_stylebox_override("fill", hp_fill)
	var skills_list = content.get_node("SkillsScroll/Skills")
	for child in skills_list.get_children():
		skills_list.remove_child(child)
		child.queue_free()
	var actions: Array = model.get("special_actions", [])
	for action_index in range(actions.size()):
		var action: Dictionary = actions[action_index]
		var card := SkillCard.new()
		_configure_action_card(card, action)
		card.set_meta("action", action_index)
		skills_list.add_child(card)
		card.pressed.connect(select_action.bind(action))
	for skill_index in range(model.skills.size()):
		var skill: SkillDefinition = model.skills[skill_index]
		var slot: int = skill_index+1
		if not _skill_visible(skill,slot): continue
		var card := SkillCard.new()
		_configure_skill_card(card, skill, slot, definition.is_boss)
		card.set_meta("slot", slot)
		skills_list.add_child(card)
		card.pressed.connect(select_skill.bind(skill, slot))
	if model.skills.is_empty() and actions.is_empty():
		var empty = Label.new()
		empty.text = GameText.text("No equipped skills.")
		empty.add_theme_color_override("font_color", Color(0.85, 0.8, 0.65))
		skills_list.add_child(empty)
	selected_skill = null
	selected_stat = ""
	selected_slot = -1
	selected_action_index = -1
	_set_info(GameText.text("Skill Details"), GameText.text("Select a skill above to see its effect and activation conditions."), [], GameText.text("Select a skill above to see its effect and activation conditions."))
	content.get_node("SkillsScroll").scroll_horizontal = 0
	show()
	_layout()
	content.get_node("Footer/Close").grab_focus()
	if not actions.is_empty():
		select_action(actions[0])
	elif skills_list.get_child_count()>0 and skills_list.get_child(0).has_meta("slot"):
		var first_slot: int = skills_list.get_child(0).get_meta("slot",1)
		select_skill(model.skills[first_slot-1],first_slot)

static func _role_color(role: int) -> Color:
	match role:
		UnitDefinition.Role.MAGE: return Color(0.2, 0.26, 0.6)
		UnitDefinition.Role.HOLY: return Color(0.62, 0.48, 0.16)
		UnitDefinition.Role.BOW: return Color(0.2, 0.45, 0.25)
		UnitDefinition.Role.AXE: return Color(0.5, 0.25, 0.1)
	return Color(0.55, 0.18, 0.13)

func _skill_visible(skill: SkillDefinition, slot: int) -> bool:
	if slot<1 or slot>current_model.get("skills",[]).size() or current_model.skills[slot-1]!=skill: return false
	return skill!=null and skill.effect!=SkillDefinition.Effect.NONE and slot-1 not in current_model.get("locked_slots",[]) and current_model.get("level",1)>=skill.minimum_level

# ---- Skill cards -----------------------------------------------------------

func _configure_skill_card(card, skill: SkillDefinition, slot: int, boss: bool):
	card.set_title(GameText.text(skill.display_name))
	card.pips = 0 if boss or current_model.get("enemy", false) else clampi(slot, 1, 3)
	var glyph := skill_glyph(skill)
	card.cells = glyph.cells
	card.cell_color = glyph.color
	card.show_center = glyph.center
	if glyph.has("icon"):
		card.icon_texture = load(glyph.icon)
	if glyph.has("tint"):
		card.icon_tint = glyph.tint

func _configure_action_card(card, action: Dictionary):
	card.set_title(GameText.text(action.name))
	if action.name in ["Basic Action (No Slot)", "Basic Attack"]:
		card.set_title(GameText.text("Basic Attack"))
		if current_model.get("definition") != null:
			card.cells = BasicAttackRules.offsets(current_model)
			card.cell_color = SkillCard.COLOR_HEAL if BasicAttackRules.healing(current_model) else SkillCard.COLOR_DAMAGE
		return
	if action.name == "Action Countdown":
		card.big_text = str(current_model.get("action_in", 1))
		return
	var icon_path := _action_icon(action.name)
	card.icon_texture = load(icon_path)
	if icon_path.ends_with("sigil.svg"): card.icon_tint = Color(0.95, 0.85, 0.56)

static func _action_icon(action_name: String) -> String:
	var lower := action_name.to_lower()
	for pair in [["burn", "burn"], ["fire", "burn"], ["flame", "burn"], ["meteor", "burn"], ["ember", "burn"], ["stun", "stun"], ["poison", "poison"], ["venom", "poison"], ["fear", "fear"], ["domination", "domination"], ["mend", "regeneration"], ["heal", "regeneration"], ["immunity", "immunity"]]:
		if pair[0] in lower: return "res://assets/ui/icons/status/%s.svg" % pair[1]
	return "res://assets/ui/details/sigil.svg"

## Range picture for a 5 x 5 card grid. Offsets are relative to the centre cell.
static func skill_glyph(skill: SkillDefinition) -> Dictionary:
	var result := {"cells": [] as Array[Vector2i], "color": SkillCard.COLOR_DAMAGE, "center": true}
	if skill.effect == SkillDefinition.Effect.HEAL or skill.effect == SkillDefinition.Effect.REGEN_CONVERSION:
		result.color = SkillCard.COLOR_HEAL
	if skill.effect == SkillDefinition.Effect.ATTACK_BOOST:
		result.icon = "res://assets/ui/icons/status/magical_up.svg" if skill.attack_stat == SkillDefinition.AttackStat.MAGICAL else "res://assets/ui/icons/status/physical_up.svg"
		return result
	if skill.effect == SkillDefinition.Effect.REGEN_CONVERSION:
		result.icon = "res://assets/ui/icons/status/regeneration.svg"
		return result
	var cells: Array[Vector2i] = []
	if skill.effect == SkillDefinition.Effect.EXTEND_CHAIN:
		result.color = SkillCard.COLOR_CHAIN
		for x in range(-2, 3): if x != 0: cells.append(Vector2i(x, 0))
		result.cells = cells
		return result
	match skill.target:
		SkillDefinition.Target.LINKED_ATTACKER:
			var reach: int = 2 if skill.full_line else clampi(skill.area_reach, 1, 2)
			var half_width: int = clampi(floori((skill.line_width - 1) * 0.5), 0, 2)
			for y in range(-2, 3):
				for x in range(-2, 3):
					var cell := Vector2i(x, y)
					if cell == Vector2i.ZERO: continue
					var hit := false
					match skill.area_pattern:
						SkillDefinition.AreaPattern.VERTICAL: hit = absi(x) <= half_width and absi(y) <= reach
						SkillDefinition.AreaPattern.HORIZONTAL: hit = absi(y) <= half_width and absi(x) <= reach
						SkillDefinition.AreaPattern.CROSS: hit = (absi(x) <= half_width and absi(y) <= reach) or (absi(y) <= half_width and absi(x) <= reach)
						SkillDefinition.AreaPattern.SQUARE: hit = absi(x) <= reach and absi(y) <= reach
					if hit: cells.append(cell)
		SkillDefinition.Target.PINCER:
			result.center = false
			cells.append(Vector2i.ZERO)
		SkillDefinition.Target.PINCER_AREA:
			result.center = false
			for y in range(-1, 2): for x in range(-1, 2): cells.append(Vector2i(x, y))
		SkillDefinition.Target.PINCER_ROW:
			result.center = false
			for y in range(-1, 2): for x in range(-2, 3): cells.append(Vector2i(x, y))
		SkillDefinition.Target.PINCER_COLUMN:
			result.center = false
			for y in range(-2, 3): for x in range(-1, 2): cells.append(Vector2i(x, y))
		SkillDefinition.Target.ALL:
			result.center = false
			for y in range(-2, 3): for x in range(-2, 3): cells.append(Vector2i(x, y))
		SkillDefinition.Target.CHAIN:
			result.color = SkillCard.COLOR_HEAL if skill.effect == SkillDefinition.Effect.HEAL else SkillCard.COLOR_CHAIN
			for x in range(-2, 3): if x != 0: cells.append(Vector2i(x, 0))
		SkillDefinition.Target.SELF:
			pass
	result.cells = cells
	return result

# ---- Summary chips -----------------------------------------------------------

static func _direction_label(pattern: int) -> String:
	return [GameText.text("up/down"), GameText.text("left/right"), GameText.text("up/down/left/right"), GameText.text("square")][clampi(pattern, 0, 3)]

static func skill_chips(skill: SkillDefinition, slot: int, show_links: bool) -> Array:
	var chips: Array = []
	match skill.effect:
		SkillDefinition.Effect.PHYSICAL_DAMAGE:
			chips.append([GameText.text("Physical ×%.1f") % skill.power, "damage"])
		SkillDefinition.Effect.MAGIC_DAMAGE:
			chips.append([GameText.text("Magic ×%.1f") % skill.power, "magic"])
		SkillDefinition.Effect.HEAL:
			chips.append([GameText.text("Heal ×%.1f") % skill.heal_multiplier, "heal"])
		SkillDefinition.Effect.ATTACK_BOOST:
			var stat_key := "MATK" if skill.attack_stat == SkillDefinition.AttackStat.MAGICAL else "ATK"
			chips.append([GameText.text(stat_key) + " +%d%%" % roundi(skill.attack_bonus * 100.0), "damage"])
		SkillDefinition.Effect.REGEN_CONVERSION:
			chips.append([GameText.text("Regen %d turns") % skill.regeneration_turns, "heal"])
		SkillDefinition.Effect.EXTEND_CHAIN:
			chips.append([GameText.text("Extend Chain"), "link"])
	if skill.effect not in [SkillDefinition.Effect.ATTACK_BOOST, SkillDefinition.Effect.REGEN_CONVERSION, SkillDefinition.Effect.EXTEND_CHAIN]:
		var area := ""
		match skill.target:
			SkillDefinition.Target.LINKED_ATTACKER:
				if skill.area_pattern == SkillDefinition.AreaPattern.SQUARE:
					area = GameText.text("%d × %d tiles") % [skill.area_reach * 2 + 1, skill.area_reach * 2 + 1]
				elif skill.full_line:
					area = GameText.text("%s full line") % _direction_label(skill.area_pattern)
				else:
					area = GameText.text("%s %d tiles") % [_direction_label(skill.area_pattern), skill.area_reach]
			SkillDefinition.Target.PINCER: area = GameText.text("Pincered")
			SkillDefinition.Target.CHAIN: area = GameText.text("Chain members")
			SkillDefinition.Target.ALL: area = GameText.text("All allies") if skill.effect == SkillDefinition.Effect.HEAL else GameText.text("All enemies")
			SkillDefinition.Target.SELF: area = GameText.text("Self")
			SkillDefinition.Target.PINCER_AREA: area = GameText.text("Nearby")
			SkillDefinition.Target.PINCER_ROW: area = GameText.text("Rows")
			SkillDefinition.Target.PINCER_COLUMN: area = GameText.text("Columns")
		if not area.is_empty(): chips.append([area, "plain"])
		if skill.line_width > 1: chips.append([GameText.text("Width %d") % skill.line_width, "plain"])
	if show_links:
		chips.append([GameText.text("%d+ Linkers") % slot, "link"])
	if skill.trigger == SkillDefinition.Trigger.EQUIP:
		chips.append([GameText.text("Passive"), "plain"])
	elif skill.activation_chance < 100.0 or show_links:
		chips.append(["%d%%" % roundi(skill.activation_chance), "plain"])
	return chips

func _basic_chips() -> Array:
	var chips: Array = []
	if current_model.get("definition") == null: return chips
	if BasicAttackRules.healing(current_model): chips.append([GameText.text("Heal ×%.1f") % 1.0, "heal"])
	elif BasicAttackRules.magical(current_model): chips.append([GameText.text("Magic ×%.1f") % 1.0, "magic"])
	else: chips.append([GameText.text("Physical ×%.1f") % 1.0, "damage"])
	var offsets: Array[Vector2i] = BasicAttackRules.offsets(current_model)
	var reach := 0
	var vertical := false
	var horizontal := false
	for offset in offsets:
		reach = maxi(reach, absi(offset.x) + absi(offset.y))
		if offset.x != 0: horizontal = true
		if offset.y != 0: vertical = true
	var pattern := 2 if vertical and horizontal else (0 if vertical else 1)
	if reach > 0: chips.append([GameText.text("%s %d tiles") % [_direction_label(pattern), reach], "plain"])
	return chips

func _make_chip(label_text: String, kind: String) -> Control:
	var colors: Array = {"damage": [CHIP_DAMAGE, CHIP_DAMAGE_TEXT], "magic": [CHIP_MAGIC, CHIP_MAGIC_TEXT], "heal": [CHIP_HEAL, CHIP_HEAL_TEXT], "link": [CHIP_LINK, CHIP_LINK_TEXT]}.get(kind, [CHIP_PLAIN, CHIP_PLAIN_TEXT])
	var chip := PanelContainer.new()
	chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var box := StyleBoxFlat.new()
	box.bg_color = colors[0]
	box.set_corner_radius_all(16)
	box.content_margin_left = 11
	box.content_margin_right = 11
	box.content_margin_top = 1
	box.content_margin_bottom = 2
	chip.add_theme_stylebox_override("panel", box)
	var label := Label.new()
	label.text = label_text
	label.add_theme_font_size_override("font_size", 17)
	label.add_theme_color_override("font_color", colors[1])
	chip.add_child(label)
	return chip

## Fills the info panel: a title, a one-line summary (chips, or plain text when
## there are none) and the full description shown with "Details".
func _set_info(title: String, description: String, chips: Array, plain_summary: String = ""):
	content.get_node("SkillInfo/Margin/Text/Name").text = title
	var description_label := content.get_node("SkillInfo/Margin/Text/Description") as RichTextLabel
	description_label.text = description
	description_label.scroll_to_line(0)
	var summary := content.get_node("SkillInfo/Margin/Text/Summary") as HBoxContainer
	for child in summary.get_children():
		summary.remove_child(child)
		child.queue_free()
	if chips.is_empty():
		var line := Label.new()
		line.text = (plain_summary if not plain_summary.is_empty() else description).replace("\n", " ")
		line.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		line.clip_text = true
		line.add_theme_font_size_override("font_size", 17)
		summary.add_child(line)
	else:
		# Keep the row on one line: drop trailing (least important) chips that do not fit.
		var available: float = INFO_COLLAPSED.size.x - 136.0
		for chip in chips:
			var node := _make_chip(chip[0], chip[1])
			summary.add_child(node)
			if summary.get_child_count() > 1 and summary.get_combined_minimum_size().x > available:
				summary.remove_child(node)
				node.queue_free()

func toggle_details():
	_set_details_expanded(not details_expanded)

func _set_details_expanded(expanded: bool):
	details_expanded = expanded
	var info := content.get_node("SkillInfo") as Control
	var rect := INFO_EXPANDED if expanded else INFO_COLLAPSED
	info.position = rect.position
	info.size = rect.size
	var margin := info.get_node("Margin") as Control
	margin.position = Vector2(16, 8)
	margin.size = Vector2(rect.size.x - (32 if expanded else 136), rect.size.y - (76 if expanded else 14))
	var more := info.get_node("More") as Button
	more.position = Vector2(rect.size.x - 120, rect.size.y - 62 if expanded else 18)
	more.text = GameText.text("Hide") if expanded else GameText.text("Details")
	info.get_node("Margin/Text/Description").visible = expanded
	content.get_node("SkillsScroll").visible = not expanded
	content.get_node("Stats").visible = not expanded

# ---- Selection -----------------------------------------------------------

func _highlight_selection():
	for key in STAT_KEYS:
		content.get_node("Stats/" + key + "Button").set_pressed_no_signal(selected_stat == key)
	for row in content.get_node("SkillsScroll/Skills").get_children():
		if row is Button:
			var selected: bool = row.get_meta("slot", -2) == selected_slot if selected_skill != null else row.get_meta("action", -2) == selected_action_index and selected_action_index >= 0
			row.set_pressed_no_signal(selected and selected_stat.is_empty())

func select_stat(key: String):
	if key not in STAT_KEYS: return
	selected_stat = key
	selected_skill = null
	selected_action_index = -1
	selected_slot = -1
	var explanations := {
		"HP": "Remaining health. At zero HP this unit is knocked out and cannot act.",
		"ATK": "Physical attack. Increases sword, axe and bow damage against the target's physical defense.",
		"DEF": "Physical defense. Reduces damage received from physical attacks.",
		"MATK": "Magic attack. Increases elemental spell damage and the power of healing skills.",
		"MDEF": "Magic defense. Reduces damage received from magical attacks."
	}
	_set_info(GameText.text(key), GameText.text(explanations[key]), [])
	_highlight_selection()

func select_skill(skill: SkillDefinition, slot: int = -1):
	var authored_slot: int = slot if slot>=0 else current_model.get("skills",[]).find(skill)+1
	if not _skill_visible(skill,authored_slot): return
	selected_skill = skill
	selected_stat = ""
	selected_slot = slot if slot >= 0 else current_model.get("skills", []).find(skill) + 1
	selected_action_index = -1
	var description := describe_skill(skill)
	if current_model.get("enemy", false):
		description = GameText.text("Stored skill: enemy activation is not enabled.\n\n") + description
	var show_links: bool = not current_model.get("enemy", false) and not current_model.definition.is_boss
	_set_info(GameText.text(skill.display_name), description, skill_chips(skill, selected_slot, show_links))
	_highlight_selection()

func select_action(action: Dictionary):
	selected_skill = null
	selected_stat = ""
	selected_slot = -1
	selected_action_index = current_model.get("special_actions",[]).find(action)
	var chips: Array = _basic_chips() if action.name in ["Basic Action (No Slot)", "Basic Attack"] else []
	_set_info(GameText.text(action.name), GameText.text(action.description), chips)
	_highlight_selection()

static func describe_skill(skill: SkillDefinition) -> String:
	if skill.effect == SkillDefinition.Effect.NONE:
		return GameText.text("No skill assigned to this slot. Never activates and has no effect.")
	var scope = ""
	if skill.target == SkillDefinition.Target.LINKED_ATTACKER:
		var direction = [GameText.text("up/down"), GameText.text("left/right"), GameText.text("up/down/left/right"), GameText.text("square")][skill.area_pattern]
		scope = GameText.text("targets %s %d tile(s) each from the linked Attacker") % [direction,skill.area_reach]
		if skill.area_pattern == SkillDefinition.AreaPattern.SQUARE:
			scope = GameText.text("a %d x %d square centered on the linked Attacker") % [skill.area_reach * 2 + 1,skill.area_reach * 2 + 1]
		if skill.include_attacker: scope += GameText.text(", including that Attacker")
		if skill.add_caster_cross: scope += GameText.text("; also allies up/down/left/right %d tile(s) each from the caster. Each zone applies separately, including overlap") % skill.caster_cross_reach
		scope += GameText.text(". Range is centered on the assigned Attacker; power uses the caster's stats")
	else:
		scope = [GameText.text("pincered enemies"), GameText.text("members of this chain"), GameText.text("all living allies") if skill.effect == SkillDefinition.Effect.HEAL else GameText.text("all enemies"), GameText.text("the caster"), GameText.text("pincered enemies and nearby enemies"), GameText.text("pincered rows and the rows beside them"), GameText.text("pincered columns and the columns beside them")][skill.target]
	var activation = GameText.text("Pincer only: activates when this unit directly pincers an enemy.")
	if skill.trigger == SkillDefinition.Trigger.CHAIN:
		activation = GameText.text("Chain: can activate while pincering or joining a chain.")
	elif skill.trigger == SkillDefinition.Trigger.EQUIP:
		activation = GameText.text("Equip: always active while this unit is alive.")
	if skill.trigger != SkillDefinition.Trigger.EQUIP:
		activation += GameText.text(" Activation chance: %d%%.") % roundi(skill.activation_chance)
		if typeof(skill.minimum_participants) == TYPE_INT and skill.minimum_participants > 1:
			activation += GameText.text(" Requires at least %d participants (including pincer leaders).") % skill.minimum_participants
		if typeof(skill.minimum_caster_hp_percent) in [TYPE_INT, TYPE_FLOAT] and typeof(skill.maximum_caster_hp_percent) in [TYPE_INT, TYPE_FLOAT] and (skill.minimum_caster_hp_percent > 0 or skill.maximum_caster_hp_percent < 100):
			activation += GameText.text(" Caster HP: %.0f%% to %.0f%%.") % [skill.minimum_caster_hp_percent, skill.maximum_caster_hp_percent]
	var effect = ""
	if skill.allies_only: activation += GameText.text(" Allies only.")
	if skill.minimum_level > 1: activation += " " + GameText.text("Requires level %d.") % skill.minimum_level
	if skill.full_line: scope += GameText.text(" (entire line to both board edges)")
	if skill.line_width>1: scope += GameText.text(" (width: %d tiles)") % skill.line_width
	match skill.effect:
		SkillDefinition.Effect.PHYSICAL_DAMAGE:
			effect = GameText.text("Deal ×%.1f physical damage to %s. Uses ATK against DEF.") % [skill.power, scope]
		SkillDefinition.Effect.MAGIC_DAMAGE:
			effect = GameText.text("Deal ×%.1f magic damage to %s. Uses MATK against MDEF.") % [skill.power, scope]
		SkillDefinition.Effect.HEAL:
			effect = GameText.text("Restore HP to %s. Healing scales with MATK (×%.1f), up to %d HP per target.") % [scope, skill.heal_multiplier, skill.heal_cap]
		SkillDefinition.Effect.EXTEND_CHAIN:
			effect = GameText.text("Extend this side of the chain through the holder and later participants. Enemies and obstacles still block links.")
		SkillDefinition.Effect.ATTACK_BOOST:
			if skill.attack_stat == SkillDefinition.AttackStat.MAGICAL:
				effect = GameText.text("Increase only the caster's MATK by %d%% for this pincer, including magic basic attacks and magic link damage. ATK is unchanged. Does not boost the owning Attacker or other Linkers.") % roundi(skill.attack_bonus * 100.0)
			else:
				effect = GameText.text("Increase only the caster's ATK by %d%% for this pincer, including physical basic attacks and physical link damage. MATK is unchanged. Does not boost the owning Attacker or other Linkers.") % roundi(skill.attack_bonus * 100.0)
		SkillDefinition.Effect.REGEN_CONVERSION:
			effect = GameText.text("Convert this caster's link healing into %d recovery ticks with the same total healing. First tick is at the end of this player resolution; later ticks occur after later player resolutions. Independent applications stack. Basic attacks remain magic damage.") % skill.regeneration_turns
	if skill.inherit_caster_element:
		effect += GameText.text(" Uses the caster's elemental affinity.")
	elif skill.element != SkillDefinition.Element.NONE:
		effect += GameText.text(" Element: %s.") % GameText.text(SkillDefinition.Element.keys()[skill.element].capitalize())
	if skill.effect == SkillDefinition.Effect.PHYSICAL_DAMAGE:
		var weapon_name = GameText.text("caster's weapon")
		if typeof(skill.weapon) == TYPE_INT and skill.weapon > 0 and skill.weapon < SkillDefinition.Weapon.size():
			weapon_name = GameText.text(SkillDefinition.Weapon.keys()[skill.weapon].capitalize())
		effect += GameText.text(" Weapon: %s. Advantage ×1.5; disadvantage ×0.5.") % weapon_name
	elif skill.effect == SkillDefinition.Effect.MAGIC_DAMAGE:
		effect += GameText.text(" Elemental advantage ×1.5; disadvantage ×0.5. Holy is neutral.")
	if skill.trigger == SkillDefinition.Trigger.EQUIP:
		return effect + "\n\n" + activation + GameText.text(" Passive chain extension is evaluated while building links, before active slot gates.")
	return effect + "\n\n" + activation + GameText.text("\n\nSlot gates count only Linkers assigned to this Attacker: 1 unlocks slot 1; 2 unlock slots 1-2; 3+ unlock all three. Attackers and the opposite side are excluded. A Linker uses its owning Attacker's count. Existing conditions still apply.")

func close():
	if not visible:
		return
	_set_details_expanded(false)
	hide()
	closed.emit()

func _input(event):
	if visible and event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		if details_expanded: _set_details_expanded(false)
		else: close()
		get_viewport().set_input_as_handled()

# Ornate gold rim drawn over the sheet edge; the rim sits 20px inside the texture.
func _fit_sheet_frame():
	var frame := get_node_or_null("Screen/SheetFrame") as Control
	var sheet := get_node_or_null("Screen/Sheet") as Control
	if frame == null or sheet == null: return
	frame.scale = sheet.scale
	frame.position = sheet.position-Vector2.ONE*20.0*sheet.scale.x
	frame.size = sheet.size+Vector2.ONE*40.0

func _apply_side(enemy: bool):
	$Screen.theme = enemy_theme if enemy else ally_theme
	var sheet := ally_sheet.duplicate() as StyleBoxFlat
	var info := ally_info.duplicate() as StyleBoxFlat
	if enemy:
		sheet.bg_color = Color("171d25")
		sheet.border_color = Color("9c7961")
		info.bg_color = Color("242a32")
		info.border_color = Color("9c7961")
	$Screen/Sheet.add_theme_stylebox_override("panel",sheet)
	content.get_node("SkillInfo").add_theme_stylebox_override("panel",info)
	var fade := content.get_node("Header/Fade") as TextureRect
	var gradient := ((fade.texture as GradientTexture2D).gradient as Gradient).duplicate() as Gradient
	for i in range(gradient.get_point_count()):
		var alpha := gradient.get_color(i).a
		var base := sheet.bg_color
		gradient.set_color(i, Color(base.r, base.g, base.b, alpha))
	var fade_texture := (fade.texture as GradientTexture2D).duplicate() as GradientTexture2D
	fade_texture.gradient = gradient
	fade.texture = fade_texture
	var scenery := content.get_node("Header/Scenery") as TextureRect
	scenery.texture = get_parent().active_stage.background if enemy else ally_scenery
	scenery.modulate = Color(0.40,0.38,0.44,1) if enemy else Color.WHITE
