extends SceneTree

func _initialize(): run.call_deferred()

func run():
	var viewport := SubViewport.new()
	viewport.size = Vector2i(1536,1800)
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	var background := ColorRect.new()
	background.color = Color("eee9df")
	background.size = Vector2(1536,1800)
	viewport.add_child(background)
	var heading := Label.new()
	heading.text = "TARRA CHRONICLE / SIX PROTAGONISTS"
	heading.position = Vector2(32,16)
	heading.add_theme_font_size_override("font_size",36)
	heading.add_theme_color_override("font_color",Color("263740"))
	viewport.add_child(heading)
	var entries := [
		["kain","KAIN","Human man / Sword"],
		["lena","LENA","Human woman / Axe"],
		["erin","ERIN","Elf woman / Bow"],
		["garr","GARR","Elf man / Water Mage"],
		["sera","ELDER WALTER","Human grandfather / Holy"],
		["lucian","LUCIAN","Silver-wolf beastfolk / Fire Mage"]
	]
	for index in range(entries.size()):
		var origin := Vector2((index%3)*512,72+floori(float(index)/3.0)*850)
		var portrait := Sprite2D.new()
		portrait.texture = load("res://assets/art/party_20261020/"+entries[index][0]+".png")
		portrait.position = origin+Vector2(256,374)
		portrait.scale = Vector2.ONE*minf(472.0/portrait.texture.get_width(),748.0/portrait.texture.get_height())
		viewport.add_child(portrait)
		var name_label := Label.new()
		name_label.text = entries[index][1]+"\n"+entries[index][2]
		name_label.position = origin+Vector2(20,754)
		name_label.size = Vector2(472,72)
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		name_label.add_theme_font_size_override("font_size",24)
		name_label.add_theme_color_override("font_color",Color("263740"))
		viewport.add_child(name_label)
	for frame in range(5): await process_frame
	await RenderingServer.frame_post_draw
	viewport.get_texture().get_image().save_png("res://docs/previews/hero-party-20261020.png")
	viewport.queue_free()
	await process_frame
	quit()
