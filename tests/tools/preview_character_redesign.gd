extends SceneTree

func _initialize(): call_deferred("run")

func label_at(parent: Node, text: String, point: Vector2, extent: Vector2, font_size: int):
	var label := Label.new()
	label.text = text
	label.position = point
	label.size = extent
	label.add_theme_font_size_override("font_size", font_size)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	parent.add_child(label)

func run():
	var all_units := "--all" in OS.get_cmdline_user_args()
	var viewport := SubViewport.new()
	viewport.size = Vector2i(1800, 1500) if all_units else Vector2i(1500, 1320)
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	var backdrop := ColorRect.new()
	backdrop.size = Vector2(viewport.size)
	backdrop.color = Color("18252e")
	viewport.add_child(backdrop)
	var catalog: GameContentCatalog = load("res://data/catalogs/game_content.tres")
	var columns := 6 if all_units else 3
	var cell := Vector2(300, 500) if all_units else Vector2(500, 660)
	var index := 0
	for definition in catalog.units:
		if not all_units and definition.allegiance != UnitDefinition.Allegiance.ALLY: continue
		var point := Vector2(index % columns, floori(float(index) / columns)) * cell
		var body := TextureRect.new()
		body.position = point + Vector2(12, 8)
		body.size = cell - Vector2(24, 90)
		body.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		body.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		body.texture = definition.full_body
		viewport.add_child(body)
		label_at(viewport, definition.display_name.get_slice(",", 0), point + Vector2(0, cell.y - 78), Vector2(cell.x - 90, 32), 17 if all_units else 24)
		var portrait := TextureRect.new()
		portrait.position = point + Vector2(cell.x - 82, cell.y - 100)
		portrait.size = Vector2(72, 72)
		portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		portrait.texture = definition.portrait
		viewport.add_child(portrait)
		label_at(viewport, UnitDefinition.role_label(definition.role), point + Vector2(0, cell.y - 42), Vector2(cell.x - 90, 28), 16)
		index += 1
	for frame in range(8): await process_frame
	await RenderingServer.frame_post_draw
	var destination := "res://docs/previews/character-redesign-all.png" if all_units else "res://docs/previews/character-redesign-allies.png"
	viewport.get_texture().get_image().save_png(destination)
	viewport.queue_free()
	await process_frame
	quit()
