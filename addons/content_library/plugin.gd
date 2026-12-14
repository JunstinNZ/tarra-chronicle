@tool
extends EditorPlugin

const CATALOG_PATH := "res://data/catalogs/game_content.tres"
const Store = preload("res://addons/content_library/library_store.gd")
var catalog: GameContentCatalog
var dock: ScrollContainer
var panel: VBoxContainer
var search: LineEdit
var tabs: TabContainer
var unit_list: ItemList
var skill_list: ItemList
var slot_controls: Array[OptionButton] = []
var unit_rows: Array[UnitDefinition] = []
var skill_rows: Array[SkillDefinition] = []
var selected_unit: UnitDefinition
var selected_skill: SkillDefinition
var status: Label
var slot_note: Label
var create_dialog: ConfirmationDialog
var key_input: LineEdit
var name_input: LineEdit
var side_input: OptionButton
var creating_unit := true
var duplicating := false
var slot_signature := ""
var refresh_elapsed := 0.0

func _enter_tree() -> void:
	catalog = load(CATALOG_PATH) as GameContentCatalog
	if catalog == null: return
	dock = ScrollContainer.new()
	dock.name = "Units & Skills"
	dock.custom_minimum_size.x = 300
	dock.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	panel = VBoxContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dock.add_child(panel)
	search = LineEdit.new()
	search.placeholder_text = "Search name or permanent key"
	panel.add_child(search)
	search.text_changed.connect(func(_text): _refresh())
	tabs = TabContainer.new()
	tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel.add_child(tabs)
	var units_tab := VBoxContainer.new()
	units_tab.name = "Units"
	tabs.add_child(units_tab)
	unit_list = ItemList.new()
	unit_list.custom_minimum_size.y = 170
	unit_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	units_tab.add_child(unit_list)
	unit_list.item_selected.connect(_select_unit)
	var unit_buttons := HBoxContainer.new()
	units_tab.add_child(unit_buttons)
	_button(unit_buttons, "New", _open_create.bind(true, false))
	_button(unit_buttons, "Duplicate", _open_create.bind(true, true))
	slot_note = Label.new()
	slot_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	units_tab.add_child(slot_note)
	for index in range(3):
		var label := Label.new()
		label.text = "Link Skill %d (%d+ extra links)" % [index + 1, index + 1]
		units_tab.add_child(label)
		var line := HBoxContainer.new()
		units_tab.add_child(line)
		var picker := OptionButton.new()
		picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		picker.clip_text = true
		line.add_child(picker)
		picker.item_selected.connect(_assign_slot.bind(index))
		slot_controls.append(picker)
		_button(line, "Edit", _inspect_slot.bind(index))
	var skills_tab := VBoxContainer.new()
	skills_tab.name = "Skills"
	tabs.add_child(skills_tab)
	skill_list = ItemList.new()
	skill_list.custom_minimum_size.y = 220
	skill_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	skills_tab.add_child(skill_list)
	skill_list.item_selected.connect(_select_skill)
	var skill_buttons := HBoxContainer.new()
	skills_tab.add_child(skill_buttons)
	_button(skill_buttons, "New", _open_create.bind(false, false))
	_button(skill_buttons, "Duplicate", _open_create.bind(false, true))
	_button(skill_buttons, "Unlist", _remove_skill)
	var help := Label.new()
	help.text = "Select a unit or skill to edit its fields in Inspector.\nShared skills affect every assigned unit. Duplicate for a private variant.\nEnemy skills are stored only; enemy activation is disabled."
	help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	panel.add_child(help)
	var footer := HBoxContainer.new()
	panel.add_child(footer)
	_button(footer, "Save All", _save)
	_button(footer, "Refresh", _refresh)
	_button(footer, "Catalog", func(): EditorInterface.edit_resource(catalog))
	status = Label.new()
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	panel.add_child(status)
	_build_create_dialog()
	add_control_to_dock(DOCK_SLOT_LEFT_BL, dock)
	_refresh()
	status.text = "Ready. Edits take effect on the next battle start."
	if "--content-library-preview" in OS.get_cmdline_user_args():
		_preview.call_deferred()

func _exit_tree() -> void:
	if is_instance_valid(dock):
		remove_control_from_docks(dock)
		dock.queue_free()
	if is_instance_valid(create_dialog): create_dialog.queue_free()

func _process(delta: float) -> void:
	refresh_elapsed += delta
	if refresh_elapsed < 0.25 or selected_unit == null: return
	refresh_elapsed = 0.0
	var signature := str([selected_unit, selected_unit.is_boss, selected_unit.link_skill_1, selected_unit.link_skill_2, selected_unit.link_skill_3])
	if signature != slot_signature:
		slot_signature = signature
		_refresh_slots()

func _button(parent: Control, text: String, callback: Callable) -> void:
	var button := Button.new()
	button.text = text
	parent.add_child(button)
	button.pressed.connect(callback)

func _refresh() -> void:
	if catalog == null or not is_instance_valid(unit_list): return
	unit_list.clear()
	skill_list.clear()
	unit_rows.clear()
	skill_rows.clear()
	var query := search.text.to_lower()
	for unit in catalog.units:
		if unit == null: continue
		if not query.is_empty() and not (unit.display_name + " " + str(unit.unit_key)).to_lower().contains(query): continue
		unit_rows.append(unit)
		var side := "Boss" if unit.is_boss else ("Enemy" if unit.allegiance == UnitDefinition.Allegiance.ENEMY else "Ally")
		unit_list.add_item("[%s] %s · %s" % [side, unit.display_name, UnitDefinition.role_label(unit.role)])
		unit_list.set_item_tooltip(unit_rows.size() - 1, str(unit.unit_key) + "\n" + unit.resource_path)
		if unit == selected_unit: unit_list.select(unit_rows.size() - 1)
	for skill in catalog.link_skills:
		if skill == null: continue
		if not query.is_empty() and not (skill.display_name + " " + str(skill.skill_key)).to_lower().contains(query): continue
		skill_rows.append(skill)
		if skill.effect == SkillDefinition.Effect.NONE:
			skill_list.add_item("%s · Empty slot" % skill.display_name)
		else:
			skill_list.add_item("%s · %s · %.0f%%" % [skill.display_name, SkillDefinition.Trigger.keys()[skill.trigger].capitalize(), skill.activation_chance])
		skill_list.set_item_tooltip(skill_rows.size() - 1, str(skill.skill_key) + "\n" + skill.resource_path)
		if skill == selected_skill: skill_list.select(skill_rows.size() - 1)
	_refresh_slots()

func _select_unit(index: int) -> void:
	selected_unit = unit_rows[index]
	EditorInterface.edit_resource(selected_unit)
	_refresh_slots()

func _select_skill(index: int) -> void:
	selected_skill = skill_rows[index]
	EditorInterface.edit_resource(selected_skill)

func _refresh_slots() -> void:
	for index in range(slot_controls.size()):
		var picker := slot_controls[index]
		picker.clear()
		picker.add_item("Choose a library skill...")
		for skill in catalog.link_skills: picker.add_item(skill.display_name)
		picker.disabled = selected_unit == null or selected_unit.is_boss
		if selected_unit != null and not selected_unit.is_boss:
			var skill = selected_unit.get("link_skill_%d" % (index + 1))
			picker.select(catalog.link_skills.find(skill) + 1)
	slot_note.text = "Select a unit to assign its three skills."
	if selected_unit != null:
		slot_note.text = "Boss: edit Boss Skills and stats in Inspector. Existing patterns remain separate." if selected_unit.is_boss else "Cumulative: 1 / 2 / 3+ extra links unlock slots 1 / 1-2 / 1-3. Count only Linkers owned by the same Attacker; exclude Attackers and the opposite side. Basics use no slot. · %s" % selected_unit.display_name

func _assign_slot(option: int, slot: int) -> void:
	if selected_unit == null or selected_unit.is_boss: return
	var field := "link_skill_%d" % (slot + 1)
	var value: SkillDefinition = catalog.link_skills[option - 1] if option > 0 else null
	var history := get_undo_redo()
	history.create_action("Assign Link Skill", UndoRedo.MERGE_DISABLE, selected_unit)
	history.add_do_property(selected_unit, field, value)
	history.add_undo_property(selected_unit, field, selected_unit.get(field))
	history.commit_action()
	selected_unit.emit_changed()
	EditorInterface.edit_resource(selected_unit)
	status.text = "Slot updated. Save All validates and writes the library."

func _inspect_slot(index: int) -> void:
	if selected_unit == null or selected_unit.is_boss: return
	var skill = selected_unit.get("link_skill_%d" % (index + 1))
	if skill != null: EditorInterface.edit_resource(skill)

func _build_create_dialog() -> void:
	create_dialog = ConfirmationDialog.new()
	create_dialog.title = "Create Content"
	var form := VBoxContainer.new()
	create_dialog.add_child(form)
	key_input = LineEdit.new()
	key_input.placeholder_text = "Permanent key, e.g. flame_burst_02"
	form.add_child(key_input)
	name_input = LineEdit.new()
	name_input.placeholder_text = "English display name"
	form.add_child(name_input)
	side_input = OptionButton.new()
	side_input.add_item("Ally")
	side_input.add_item("Enemy")
	form.add_child(side_input)
	EditorInterface.get_base_control().add_child(create_dialog)
	create_dialog.confirmed.connect(_create)

func _open_create(unit_mode: bool, copy: bool) -> void:
	if copy and ((unit_mode and selected_unit == null) or (not unit_mode and selected_skill == null)):
		status.text = "Select a source first."
		return
	creating_unit = unit_mode
	duplicating = copy
	key_input.clear()
	name_input.clear()
	side_input.visible = unit_mode
	if unit_mode and selected_unit != null: side_input.select(selected_unit.allegiance)
	create_dialog.title = ("Duplicate" if copy else "New") + (" Unit" if unit_mode else " Skill")
	create_dialog.popup_centered(Vector2i(440, 180))

func _create() -> void:
	var result: Dictionary
	if creating_unit:
		result = Store.create_unit(catalog, key_input.text, name_input.text, side_input.selected == 1, selected_unit if duplicating else null)
	else:
		result = Store.create_skill(catalog, key_input.text, name_input.text, selected_skill if duplicating else null)
	if result.has("error"):
		status.text = result.error
		return
	if creating_unit: selected_unit = result.resource
	else: selected_skill = result.resource
	_refresh()
	EditorInterface.edit_resource(result.resource)
	EditorInterface.get_resource_filesystem().scan()
	status.text = "Created .tres. Save All to persist catalog registration. New units are not automatically deployed."

func _remove_skill() -> void:
	if selected_skill == null: return
	var error := Store.remove_skill(catalog, selected_skill)
	status.text = "Removed from the list; the source file is preserved. Save All to confirm the list." if error.is_empty() else error
	if error.is_empty(): selected_skill = null
	_refresh()

func _save() -> void:
	var errors: PackedStringArray = Store.save_all(catalog)
	status.text = "Saved all unit, skill and catalog resources." if errors.is_empty() else "\n".join(errors)
	_refresh()

func _preview() -> void:
	# Explicit editor QA mode; does not modify or save content.
	await get_tree().create_timer(5.0).timeout
	if not unit_rows.is_empty(): _select_unit(0)
	assert(slot_controls[0].item_count == catalog.link_skills.size() + 1)
	var original := selected_unit
	selected_unit = original.duplicate(false) as UnitDefinition
	var previous := selected_unit.link_skill_1
	_assign_slot(2, 0)
	assert(selected_unit.link_skill_1 == catalog.link_skills[1])
	var history := get_undo_redo()
	history.get_history_undo_redo(history.get_object_history_id(selected_unit)).undo()
	assert(selected_unit.link_skill_1 == previous)
	selected_unit = original
	_select_unit(0)
	status.text = "Editor QA passed: slot assignment and Undo. No files changed."
	var container := dock.get_parent() as TabContainer
	if container != null: container.current_tab = container.get_tab_idx_from_control(dock)
	EditorInterface.get_base_control().get_viewport().size = Vector2i(1600, 1000)
	for frame in range(8): await get_tree().process_frame
	await RenderingServer.frame_post_draw
	EditorInterface.get_base_control().get_viewport().get_texture().get_image().save_png("res://.godot/validation/content-library.png")
	get_tree().quit()
