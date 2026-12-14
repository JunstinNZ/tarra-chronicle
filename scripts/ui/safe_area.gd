extends RefCounted
## Phone notch / home-indicator insets in viewport (logical) pixels.
## Desktop and the editor return zero insets, so layouts there are unchanged.

static func insets(viewport: Viewport) -> Dictionary:
	var result := {"top":0.0,"bottom":0.0,"left":0.0,"right":0.0}
	if viewport == null or Engine.is_editor_hint() or not OS.get_name() in ["Android","iOS"]: return result
	var safe := DisplayServer.get_display_safe_area()
	var screen := DisplayServer.screen_get_size()
	if screen.x <= 0 or screen.y <= 0 or safe.size.x <= 0 or safe.size.y <= 0: return result
	var view := viewport.get_visible_rect().size
	result.top = maxf(0.0,float(safe.position.y)/screen.y*view.y)
	result.bottom = maxf(0.0,float(screen.y-safe.end.y)/screen.y*view.y)
	result.left = maxf(0.0,float(safe.position.x)/screen.x*view.x)
	result.right = maxf(0.0,float(screen.x-safe.end.x)/screen.x*view.x)
	return result

## Keeps the scene's authored margin, but never less than inset + gap.
static func padded(authored: float, inset: float, gap: float = 16.0) -> float:
	return authored if inset <= 0.0 else maxf(authored, inset + gap)

## Applies insets to a MarginContainer while remembering its authored margins.
static func apply_to_margin(container: MarginContainer) -> void:
	if container == null: return
	if not container.has_meta("authored_margins"):
		var authored := {}
		for side in ["top","bottom","left","right"]:
			authored[side] = container.get_theme_constant("margin_"+side)
		container.set_meta("authored_margins", authored)
	var base: Dictionary = container.get_meta("authored_margins")
	var inset := insets(container.get_viewport())
	for side in ["top","bottom","left","right"]:
		container.add_theme_constant_override("margin_"+side, int(padded(float(base[side]), inset[side])))
