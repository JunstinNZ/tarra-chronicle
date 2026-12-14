extends SceneTree

var failures := 0

func check(ok: bool, label: String):
	if not ok:
		failures += 1
		push_error(label)

func _initialize(): call_deferred("run")

func run():
	var catalog: GameContentCatalog = load("res://data/catalogs/game_content.tres")
	check(catalog.units.size() == 58, "Six allies, act-one enemies, retained enemies, bosses and thirteen act 2-4 expansion units have art")
	for definition in catalog.units:
		var body: Texture2D = definition.full_body
		check(body != null, "Full body exists: " + str(definition.unit_key))
		if body == null: continue
		if definition.allegiance == UnitDefinition.Allegiance.ALLY:
			var art_key := "garr" if definition.unit_key == &"guard" else str(definition.unit_key)
			check(body.resource_path == "res://assets/art/party_20261020/%s.png" % art_key, "Approved base illustration: " + art_key)
		check(body.resource_path.begins_with("res://assets/art/party_20261020/") or body.resource_path.begins_with("res://assets/art/campaign_20261019/") or body.resource_path.begins_with("res://assets/art/characters_v2/") or body.resource_path.begins_with("res://assets/art/characters_v3/") or body.resource_path.begins_with("res://assets/art/enemies_20261019/") or body.resource_path.begins_with("res://assets/art/bosses_20261019/") or body.resource_path.begins_with("res://assets/art/expansion_20261210/"), "Definition uses designed asset: " + str(definition.unit_key))
		check(body.get_width() >= 1024 and body.get_height() >= 1024, "Production-resolution full body")
		var portrait := definition.portrait as AtlasTexture
		check(portrait != null, "Portrait remains an editable AtlasTexture")
		if portrait == null: continue
		check(portrait.atlas == body, "Board and cut-in share the same new character")
		check(portrait.region.size.x == portrait.region.size.y and portrait.region.size.x >= 200, "Square portrait crop has useful resolution")
		check(Rect2(Vector2.ZERO, body.get_size()).encloses(portrait.region), "Portrait crop stays inside the illustration")
		var image := body.get_image()
		check(image.has_mipmaps(), "Smooth minification mipmaps are imported")
		if image.is_compressed():
			check(image.decompress() == OK, "Imported GPU texture can be decoded for pixel validation")
		var transparent := 0
		var visible := 0
		for y in range(0, image.get_height(), 32):
			for x in range(0, image.get_width(), 32):
				var alpha := image.get_pixel(x, y).a
				if alpha < 0.05: transparent += 1
				if alpha > 0.9: visible += 1
		check(transparent > 100 and visible > 100, "True alpha silhouette with visible character pixels")
	var game = load("res://scenes/battle/battle.tscn").instantiate()
	game.progression_enabled = false
	root.add_child(game)
	await process_frame
	for setup in game._party_setup:
		check(game._views[setup.id].get_node("Visuals/Portrait").texture == setup.definition.portrait, "Actual board consumes the redesigned portrait")
	for model in game.units:
		if model.enemy: continue
		game._show_unit_details(model.id)
		check(game.unit_details.content.get_node("Header/Portrait").texture == model.definition.full_body, "Inspection consumes approved full body")
		game.unit_details.close()
	var definition: UnitDefinition = catalog.units[0]
	game.cutin.play_unit(definition, 2, "Art Validation")
	check(game.cutin.get_node("Panel/Portrait").texture == definition.full_body, "Actual skill cut-in consumes the redesigned full body")
	game.cutin.clear()
	game.queue_free()
	await process_frame
	await create_timer(0.25).timeout
	print("CHARACTER REDESIGN / ALPHA / CROPS / BOARD / CUTIN: %d failures" % failures)
	quit(1 if failures else 0)
