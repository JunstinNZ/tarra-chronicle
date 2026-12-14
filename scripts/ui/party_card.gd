@tool
extends VBoxContainer

signal inspect_requested(unit_id: int)

@export var unit_id: int = 0
@export var definition: UnitDefinition:
	set(value):
		definition = value
		if is_node_ready():
			_apply_definition()

func _ready():
	_apply_definition()
	if not Engine.is_editor_hint() and has_node("Portrait/Inspect"):
		$Portrait/Inspect.pressed.connect(func(): inspect_requested.emit(unit_id))

func _apply_definition():
	if definition != null:
		$Portrait.texture = definition.portrait
		$Health.text = "%d/%d" % [definition.max_hp, definition.max_hp]

func update_health(model: Dictionary):
	if not model.is_empty() and model.definition != null:
		$Portrait.texture = model.definition.portrait
	$Portrait.modulate = Color.WHITE if not model.is_empty() else Color(0.2, 0.2, 0.2)
	$Health.text = "%d/%d" % [model.hp, model.max_hp] if not model.is_empty() else "KO"

func set_inspection_enabled(value: bool):
	var button = get_node_or_null("Portrait/Inspect")
	if button != null:
		button.disabled = not value

