@tool
extends Node2D

@export_range(0.0, 8.0, 0.2) var thickness: float = 3.0
@export_range(0.0, 12.0, 0.5) var shadow_size: float = 4.0
@export_range(0.0, 0.8, 0.05) var shadow_opacity: float = 0.5
@export_range(0.0, 12.0, 0.5) var corner_radius: float = 6.0

func configure(texture: Texture2D, cell: float):
	var inset: float = 2.0
	var extent := Vector2.ONE*(cell-4.0)
	for path in ["Shadow","Side","Face","Surface"]:
		get_node(path).position = Vector2.ONE*inset
		get_node(path).size = extent
	$Side.position.y += thickness
	var base := StyleBoxFlat.new()
	base.bg_color = Color("3b403a")
	base.set_corner_radius_all(roundi(corner_radius))
	$Side.add_theme_stylebox_override("panel",base)
	var shadow := base.duplicate() as StyleBoxFlat
	shadow.bg_color = Color.TRANSPARENT
	shadow.shadow_color = Color(0.005,0.015,0.02,shadow_opacity)
	shadow.shadow_size = roundi(shadow_size)
	shadow.shadow_offset = Vector2(1.0,3.5)
	$Shadow.add_theme_stylebox_override("panel",shadow)
	$Face.texture = texture
	var shader_material := $Face.material.duplicate() as ShaderMaterial
	shader_material.set_shader_parameter("corner_ratio",corner_radius/extent.x)
	if texture is AtlasTexture and texture.atlas!=null:
		var atlas_extent := Vector2(texture.atlas.get_width(),texture.atlas.get_height())
		shader_material.set_shader_parameter("atlas_offset",texture.region.position/atlas_extent)
		shader_material.set_shader_parameter("atlas_size",texture.region.size/atlas_extent)
	$Face.material = shader_material
	var surface := $Surface.material.duplicate() as ShaderMaterial
	surface.set_shader_parameter("surface_size",extent)
	surface.set_shader_parameter("radius",corner_radius)
	$Surface.material = surface
