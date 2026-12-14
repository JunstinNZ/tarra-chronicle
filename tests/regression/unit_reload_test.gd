extends SceneTree
class PreviousDefinition:
	extends Resource
	var max_hp: int = 100
	var footprint: int = 1
	var portrait: Texture2D
class PartiallyReloadedDefinition:
	extends PreviousDefinition
	var role = null
	var action_interval = null
var failures := 0
func check(ok: bool,label: String):
	if not ok: failures += 1; push_error(label)
func _initialize(): call_deferred("run")
func run():
	var view = load("res://scenes/units/unit.tscn").instantiate()
	root.add_child(view)
	await process_frame
	var ally_fill = view.get_node("Visuals/HealthBar").get_theme_stylebox("fill")
	for i in range(100):
		view._apply_health_style(true, null, null)
	check(view.get_node("Visuals/HealthBar").get_theme_stylebox("fill").bg_color == Color("e05252"), "Null enemy color during reload uses red safely")
	check(ally_fill.bg_color == Color(0.51,0.79,0.65,1), "Reload fallback does not mutate the shared allied style")
	view._apply_health_style(false, null, null)
	check(view.get_node("Visuals/HealthBar").get_theme_stylebox("fill").bg_color == Color(0.51,0.79,0.65,1), "Null allied color during reload uses green safely")
	view._apply_health_style(true, null, Color("ff3344"))
	check(view.get_node("Visuals/HealthBar").get_theme_stylebox("fill").bg_color == Color("ff3344"), "Restored exported color replaces reload fallback")
	view._apply_definition()
	var legacy := PreviousDefinition.new()
	var incomplete := PartiallyReloadedDefinition.new()
	for i in range(100):
		check(view._definition_state(legacy).is_empty(),"Previous schema waits without accessing missing role")
		check(view._definition_state(incomplete).is_empty(),"Null fields during reload are rejected")
	view.definition = null
	view._apply_definition()
	view.sync({"p":Vector2i.ZERO,"hp":1,"max_hp":1,"enemy":true},false,82.0)
	check(view._definition_state().is_empty(),"Missing definition waits safely")
	var restored: UnitDefinition = load("res://data/units/allies/sera.tres")
	view.definition = restored
	view._apply_definition()
	check(view._definition_state().role == UnitDefinition.Role.HOLY,"Updated schema recovers to the actual configured role")
	check(view.get_node("Visuals/RoleBadge/Icon").texture.resource_path.ends_with("holy.svg"),"Recovery renders healer rather than defaulting to sword")
	var invalid: UnitDefinition = restored.duplicate()
	invalid.role = 99
	check(view._definition_state(invalid).is_empty(),"Invalid role never indexes outside the icon array")
	view.queue_free()
	await process_frame
	print("UNIT DEFINITION RELOAD: %d failures" % failures)
	quit(1 if failures else 0)
