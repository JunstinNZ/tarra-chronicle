extends SceneTree
var failures := 0
func check(ok: bool,label: String):
	if not ok:
		failures+=1
		push_error(label)
func _initialize(): call_deferred("run")
func run():
	var scene=load("res://scenes/battle/battle.tscn")
	var previous_material: ShaderMaterial
	for extent in [Vector2i(720,1280),Vector2i(720,1560),Vector2i(900,1280)]:
		var viewport:=SubViewport.new()
		viewport.size=extent
		root.add_child(viewport)
		var game=scene.instantiate()

		game.progression_enabled = false

		game.advanced_ai_enabled = false
		viewport.add_child(game)
		await process_frame
		game.get_node("BattleLayout").apply_layout()
		var background=game.get_node("Background")
		check(background is TextureRect and background.texture!=null,"Landscape covers the entire screen")
		check(background.size==Vector2(extent),"Background follows portrait viewport")
		check(background.material!=previous_material,"Background material is local to the battle instance")
		previous_material=background.material
		var mask: Vector4=background.material.get_shader_parameter("board_rect")
		check(is_equal_approx(mask.x,game.battlefield.position.x/extent.x) and is_equal_approx(mask.y,game.battlefield.position.y/extent.y),"Bright region aligns with the scaled board")
		check(game.board.landscape_mode,"Board uses the continuous landscape")
		check(game.board.get_node("Tiles/Tile_0_0").modulate.a==0,"Stone tiles do not cover the painting")
		game.board.landscape_mode=false
		game.board._refresh_tiles()
		check(game.board.get_node("Tiles/Tile_0_0").modulate.a==1,"Legacy tile mode remains editable")
		for view in game._views.values():
			check(view.get_node("Visuals/Portrait").texture_filter==CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS,"Portraits use smooth minification")
			check(view.get_node("Visuals/Frame").get_theme_stylebox("panel").shadow_size==0,"Frame shadow does not darken the face")
			check(view.get_node("Visuals").get_child(0).name=="Shadow","Soft shadow is below the portrait")
			var base: Panel = view.get_node("Visuals/ChipBase")
			var edge: Panel = view.get_node("Visuals/ChipEdge")
			var surface: ColorRect = view.get_node("Visuals/ChipSurface")
			check(base.get_theme_stylebox("panel").bg_color.a > 0.5,"Chip face separates transparent art from the landscape")
			var tint: Color = base.get_theme_stylebox("panel").bg_color
			check(tint == (view.chip_tint if view.enemy else view.ally_chip_tint),"Enemy keeps dark chip while allies use ivory")
			var health: ProgressBar = view.get_node("Visuals/HealthBar")
			var groove: ColorRect = view.get_node("Visuals/HealthGroove")
			check(Rect2(groove.position,groove.size).encloses(Rect2(health.position,health.size)),"HP fill sits inside its recessed track")
			check(groove.get_index() < health.get_index() and groove.material is ShaderMaterial,"Recessed lip stays behind the live HP gauge")
			check(edge.position.y > base.position.y and edge.size == base.size,"Thin lower edge follows the chip footprint")
			check(surface.material is ShaderMaterial and surface.mouse_filter == Control.MOUSE_FILTER_IGNORE,"Independent glazed rim does not intercept dragging")
			check(base.get_index() < view.get_node("Visuals/Portrait").get_index() and surface.get_index() > view.get_node("Visuals/Portrait").get_index(),"Chip face and glaze surround the artwork in draw order")
			check(view.get_node("Visuals/Frame").get_theme_stylebox("panel").border_width_left==0,"Resting unit icons have no outline")
			check(view.get_node("Visuals/RoleBadge").get_theme_stylebox("panel") is StyleBoxEmpty,"White role mark has no enclosing badge")
			var icon: TextureRect=view.get_node("Visuals/RoleBadge/Icon")
			var mark_shadow: TextureRect=view.get_node("Visuals/RoleBadge/MarkShadow")
			check(mark_shadow.texture==icon.texture and mark_shadow.position.y>icon.position.y,"Raised mark shadow follows its actual silhouette")
			var portrait = view.get_node("Visuals/Portrait")
			var coverage = portrait.texture.get_width() * portrait.scale.x / 82.0
			check(coverage > 0.97 and coverage < 1.0,"Portrait nearly fills its cell without covering the grid")
			check(view.get_node("Visuals/Frame").size == Vector2(80,80),"Portrait and rim share matching bounds")
			var counter = view.get_node("Visuals/TurnBadge")
			check(counter.get_theme_stylebox("normal") is StyleBoxEmpty,"Countdown is a number without a black badge")
			if view.enemy:
				view._update_countdown(10)
				check(counter.text == "10" and counter.get_minimum_size().x <= counter.size.x,"Two-digit countdown fits its corner")
				view._update_countdown(1)
				check(counter.get_theme_color("font_color") == view.urgent_countdown_color,"Imminent enemy action receives a warm warning tint")
			var opacity: float=view.get_node("Visuals/Portrait").material.get_shader_parameter("opacity")
			check(is_equal_approx(opacity,1.0),"Opaque portrait prevents background darkening")
		game.queue_free()
		await process_frame
		viewport.queue_free()
		await process_frame
	print("LANDSCAPE / SOFT CARDS: %d failures"%failures)
	quit(1 if failures else 0)
