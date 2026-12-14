extends Node2D

@export var lifetime: float = 0.6
@export var ring_radius: float = 58.0
@export var spark_count: int = 10
@export_group("Damage Typography")
@export var number_lift: float = 64.0
@export var number_pop: float = 1.55
@export_group("Impact")
@export_range(0.1, 0.5, 0.01) var impact_duration: float = 0.24
@export_range(20.0, 80.0, 2.0) var slash_length: float = 54.0
@export_range(0.5, 2.0, 0.05) var contact_scale: float = 1.25
@export_range(0.0, 0.15, 0.01) var contact_flash_time: float = 0.07
@export_group("Local Link Fire")
@export var link_flame_texture: Texture2D = preload("res://assets/art/effects/soluna/Fire01.png")
@export_range(0.2, 1.0, 0.05) var link_flame_opacity: float = 0.72
@export_range(0.5, 1.0, 0.05) var link_flame_size: float = 0.95
@export_range(0.5, 2.0, 0.05) var link_flame_width: float = 1.6
@export_group("Local Link Magic")
@export var water_animation: SpriteFrames = preload("res://data/effects/water_link.tres")
@export var lightning_animation: SpriteFrames = preload("res://data/effects/lightning_link.tres")
@export var holy_animation: SpriteFrames = preload("res://data/effects/holy_link.tres")
@export_range(0.2, 1.0, 0.05) var link_magic_opacity: float = 0.75
@export_range(0.5, 1.0, 0.05) var link_magic_size: float = 0.95
@export_group("Local Link Weapons")
@export var sword_texture: Texture2D = preload("res://assets/art/effects/weapons/sword.svg")
@export var axe_texture: Texture2D = preload("res://assets/art/effects/weapons/axe.svg")
@export var arrow_texture: Texture2D = preload("res://assets/art/effects/weapons/arrow.svg")
@export_range(0.2, 1.0, 0.05) var link_weapon_opacity: float = 0.85
@export_range(0.5, 1.0, 0.05) var link_weapon_size: float = 0.95
var kind: String = "hit"
var tint: Color = Color("ccb789")
var endpoint: Vector2 = Vector2.ZERO
var age: float = 0.0
var playback_speed: float = 1.0
var number_offset := Vector2.ZERO
var impact_style: StringName = &"sword_slash"
var intensity: float = 1.0
var impact_angle: float = -0.65
var numeric: bool = true
var cell_extent: float = 80.0
var visual_delay: float = 0.0
const BODY_FONT = preload("res://assets/ui/themes/body_font.tres")

func configure(data: Dictionary):
	z_index = 50
	number_offset = data.get("number_offset", Vector2.ZERO)
	kind = data.kind
	cell_extent = data.get("cell_size",80.0)
	visual_delay = data.get("visual_delay",0.0)
	if kind == "tile_fire":
		material = preload("res://assets/ui/themes/local_fire.tres")
	elif kind == "tile_lightning":
		material = preload("res://assets/ui/themes/local_lightning.tres")
	tint = data.color
	position = data.p
	lifetime = data.get("max", lifetime)
	impact_style = data.get("impact_style",&"sword_slash")
	intensity = clampf(float(data.get("intensity",1.0)),0.5,1.4)
	var direction: Vector2 = data.get("direction",Vector2(1,-0.75))
	impact_angle = direction.angle()
	if kind == "bolt": endpoint = data.end - position
	$DamageNumber.text = data.get("text", "")
	numeric = $DamageNumber.text.is_valid_int()
	if not numeric: $DamageNumber.add_theme_font_override("font",BODY_FONT)
	if data.has("font_size"): $DamageNumber.add_theme_font_size_override("font_size",int(data.font_size))
	$DamageNumber.add_theme_color_override("font_color",tint.lightened(0.18) if numeric else tint)
	$DamageNumber.visible = kind in ["hit","heal","gold"]
	if kind == "fire":
		$Fire.emitting = true
		$Fire.color = tint

func _process(delta):
	age += delta * playback_speed
	$Fire.speed_scale = playback_speed
	var progress = clampf(age / lifetime, 0, 1)
	var rise := 1.0-pow(1.0-progress,2.0)
	$DamageNumber.position = Vector2(-50, -45 - rise * number_lift) + number_offset
	$DamageNumber.pivot_offset = Vector2(50, 24)
	# Snap in, compress briefly, then settle before the slower upward drift.
	var pop := lerpf(number_pop,0.94,clampf(age/0.085,0,1)) if age<0.085 else lerpf(0.94,1.0,clampf((age-0.085)/0.08,0,1))
	$DamageNumber.scale = Vector2(pop,pop) if numeric else Vector2.ONE
	$DamageNumber.modulate.a = 1.0 - clampf((progress - 0.65) / 0.35, 0, 1)
	queue_redraw()
	if age >= lifetime: queue_free()

func _draw():
	var progress = clampf(age / lifetime, 0, 1)
	var c = Color(tint, 1-progress)
	if kind == "tile_fire":
		_draw_tile_fire(progress)
	elif kind in ["tile_water","tile_lightning","tile_holy"]:
		_draw_tile_magic()
	elif kind in ["tile_sword","tile_axe","tile_bow"]:
		_draw_tile_weapon()
	elif kind == "bolt":
		var points = PackedVector2Array()
		for j in range(9): points.append(endpoint*float(j)/8+Vector2(0,sin(j*19+age*50)*8))
		draw_polyline(points,Color(c,c.a*0.2),13,true)
		draw_polyline(points,c,3,true)
	elif kind == "hit" and age<impact_duration:
		_draw_impact(clampf(age/impact_duration,0,1))
	elif kind == "heal" and numeric and age<0.42:
		var recovery := clampf(age/0.42,0,1)
		for j in range(5):
			var center := Vector2.from_angle(float(j)*TAU/5.0)*lerpf(10,34,recovery)+Vector2(0,-recovery*18)
			var color := Color(tint,(1-recovery)*0.8)
			draw_line(center-Vector2(4,0),center+Vector2(4,0),color,2,true)
			draw_line(center-Vector2(0,6),center+Vector2(0,6),color,2,true)

func _draw_tile_fire(_t: float):
	# Original CC0 sheet: eight columns, four rows, 128x256 per frame.
	# Cell-derived phase and onset never consume the combat random stream.
	if link_flame_texture == null: return
	var cell := Vector2i((position-Vector2.ONE*cell_extent*0.5)/cell_extent)
	var phase := posmod(cell.x*3+cell.y*7,5)
	var delay := float(phase)*0.012
	var progress := clampf((age-delay)/maxf(lifetime-delay,0.01),0,1)
	if age <= delay or progress >= 1.0: return
	var frame := mini(31,int(progress*32.0))
	var source := Rect2(Vector2(frame%8,floori(float(frame)/8.0))*Vector2(128,256),Vector2(128,256))
	var fade := smoothstep(0.0,0.12,progress)*(1.0-smoothstep(0.65,1.0,progress))
	var height := cell_extent*link_flame_size
	var extent := Vector2(height*0.5*link_flame_width,height)
	var destination := Rect2(Vector2(-extent.x*0.5,cell_extent*0.46-height),extent)
	draw_texture_rect_region(link_flame_texture,destination,source,Color(1,1,1,fade*link_flame_opacity))

func _draw_tile_magic():
	var animation: SpriteFrames = water_animation
	if kind == "tile_lightning": animation = lightning_animation
	elif kind == "tile_holy": animation = holy_animation
	if animation == null or animation.get_frame_count(&"default") == 0: return
	var cell := Vector2i((position-Vector2.ONE*cell_extent*0.5)/cell_extent)
	var delay := float(posmod(cell.x*3+cell.y*7,5))*0.012
	var progress := clampf((age-delay)/maxf(lifetime-delay,0.01),0,1)
	if age <= delay or progress >= 1.0: return
	var frame := mini(animation.get_frame_count(&"default")-1,int(progress*animation.get_frame_count(&"default")))
	var texture := animation.get_frame_texture(&"default",frame)
	var fade := smoothstep(0.0,0.08,progress)*(1.0-smoothstep(0.7,1.0,progress))
	var extent := Vector2.ONE*cell_extent*link_magic_size
	if kind == "tile_lightning":
		# Original horizontal arcs are rotated vertically inside their own cell.
		draw_set_transform(Vector2.ZERO,-PI*0.5)
		extent.y *= 0.6
	var color := Color(1,1,1,fade*link_magic_opacity)
	if kind == "tile_water": color = Color(0.68,0.9,1,color.a)
	elif kind == "tile_holy": color = Color(0.85,1,0.78,color.a)
	draw_texture_rect(texture,Rect2(-extent*0.5,extent),false,color)
	draw_set_transform(Vector2.ZERO)

func _draw_tile_weapon():
	var texture: Texture2D = sword_texture
	if kind == "tile_axe": texture = axe_texture
	elif kind == "tile_bow": texture = arrow_texture
	if texture == null: return
	var progress := clampf((age-visual_delay)/maxf(lifetime-visual_delay,0.01),0,1)
	if age <= visual_delay or progress >= 1.0: return
	var fade := smoothstep(0.0,0.08,progress)*(1.0-smoothstep(0.65,1.0,progress))
	var extent := Vector2(0.55,0.8)*cell_extent*link_weapon_size
	var swing := smoothstep(0.08,0.6,progress)
	var angle := impact_angle+PI*0.5+lerpf(-0.65,0.55,swing)
	var offset := Vector2.ZERO
	if kind == "tile_axe":
		angle = impact_angle+PI*0.5+lerpf(-0.95,0.2,swing)
		offset = Vector2.from_angle(impact_angle)*cell_extent*lerpf(-0.08,0.08,swing)
	elif kind == "tile_bow":
		angle = impact_angle
		offset = Vector2.from_angle(impact_angle)*cell_extent*lerpf(-0.13,0.13,progress)
		extent = Vector2(0.72,0.24)*cell_extent*link_weapon_size
	var rect := Rect2(-extent*0.5,extent)
	# Dark separation keeps the actual weapon readable over bright terrain.
	draw_set_transform(offset+Vector2(1.5,2.0),angle)
	draw_texture_rect(texture,rect,false,Color(0.05,0.08,0.09,fade*0.4))
	draw_set_transform(offset,angle)
	draw_texture_rect(texture,rect,false,Color(1,1,1,fade*link_weapon_opacity))
	draw_set_transform(Vector2.ZERO)

func _draw_impact(t: float):
	var fade := pow(1.0-t,1.5)
	var white := Color(1.0,0.98,0.88,fade)
	var color := Color(tint,fade)
	var radius := lerpf(6,ring_radius,t)*intensity
	# A local contact flash replaces a long, uniform ring around every attack.
	if age < contact_flash_time:
		var contact := 1.0-age/maxf(contact_flash_time,0.001)
		draw_circle(Vector2.ZERO,lerpf(8,23,contact)*intensity,Color(white,contact*0.85))
	match impact_style:
		&"sword_slash":
			# Swept curved blade with a bright cutting edge, rather than a static line.
			var sweep := ease(t,0.5)
			_crescent(impact_angle,slash_length*intensity*contact_scale,sweep,Color(color,fade*0.35),15)
			_crescent(impact_angle,slash_length*intensity*contact_scale,sweep,color,7)
			_crescent(impact_angle,slash_length*intensity*contact_scale,sweep,white,2.5)
			_slash(impact_angle+0.2,slash_length*intensity*0.7,3*(1-t),white)
		&"axe_impact":
			_slash(impact_angle,slash_length*contact_scale,15*(1-t),color)
			_slash(impact_angle+PI*0.5,slash_length*0.65,8*(1-t),white)
			_burst(radius*contact_scale,8,color,0.45)
			draw_arc(Vector2.ZERO,radius*contact_scale,0,TAU,32,Color(color,fade*0.7),4*(1-t)+1,true)
			for j in range(6):
				var shard := Vector2.from_angle(float(j)*TAU/6.0+0.2)
				var center := shard*radius*0.95
				draw_colored_polygon(PackedVector2Array([center+shard*8,center+shard.orthogonal()*4,center-shard*4,center-shard.orthogonal()*3]),color)
		&"arrow_release":
			_slash(impact_angle,slash_length*1.1,3.5*(1-t),white)
			_slash(impact_angle+PI*0.5,16,2*(1-t),color)
		&"fire_burst":
			draw_circle(Vector2.ZERO,radius*0.68,Color(1,0.24,0.03,fade*0.28))
			_burst(radius*1.12,9,Color(1,0.49,0.06,fade),0.4)
			_burst(radius*0.65,7,white,0.55)
			for j in range(7):
				var d:=Vector2.from_angle(float(j)*TAU/7.0-0.4)
				draw_colored_polygon(PackedVector2Array([d*radius,d.rotated(0.2)*radius*0.35,d*(radius+18*(1-t)),d.rotated(-0.2)*radius*0.35]),Color(1,0.45+float(j%2)*0.3,0.12,fade))
		&"holy_heal":
			_slash(0,32*intensity,4*(1-t),white)
			_slash(PI*0.5,32*intensity,4*(1-t),color)
		&"water_pulse":
			draw_arc(Vector2.ZERO,radius,-0.5,PI*1.2,28,color,5*(1-t)+1,true)
			draw_arc(Vector2(4,0),radius*0.7,1,TAU-0.4,24,white,2,true)
			for j in range(6):
				var splash := Vector2.from_angle(float(j)*TAU/6.0+impact_angle)
				_slash(splash.angle(),radius*0.85,4*(1-t),Color(color,fade*0.55))
		&"lightning_crack":
			for j in range(3):
				var d:=Vector2.from_angle(float(j)*TAU/3.0+impact_angle)
				var points:=PackedVector2Array([Vector2.ZERO,d*14+d.orthogonal()*7,d*26-d.orthogonal()*5,d*(radius+12)])
				draw_polyline(points,Color(color,fade*0.25),9,true)
				draw_polyline(points,white,2.5,true)
		_:
			draw_arc(Vector2.ZERO,radius,0,TAU,24,color,2,true)
	for j in range(spark_count):
		var d:=Vector2.from_angle(float(j)*TAU/spark_count+impact_angle)
		var start:=d*radius
		var tip:=d*(radius+lerpf(15,3,t))
		draw_line(start,tip,white if j%3==0 else color,2.5*(1-t)+0.5,true)

func _slash(angle: float, extent: float, width: float, color: Color):
	var d := Vector2.from_angle(angle)
	var n := d.orthogonal()*maxf(0.2,width)
	draw_colored_polygon(PackedVector2Array([-d*extent,d*extent*0.1+n,d*extent,d*extent*0.1-n]),color)

func _crescent(angle: float, extent: float, sweep: float, color: Color, width: float):
	var points := PackedVector2Array()
	var direction := Vector2.from_angle(angle)
	var normal := direction.orthogonal()
	for index in range(19):
		var step := float(index)/18.0
		var along := lerpf(-1.0,1.0,step)
		points.append(direction*along*extent + normal*((along*along-0.5)*extent*0.42+(sweep-0.5)*18))
	draw_polyline(points,color,maxf(0.2,width*(1.0-sweep*0.7)),true)

func _burst(radius: float, tips: int, color: Color, inner: float):
	var points := PackedVector2Array()
	for index in range(tips*2):
		var angle := float(index)*PI/float(tips)+impact_angle
		points.append(Vector2.from_angle(angle)*radius*(1.0 if index%2==0 else inner))
	draw_colored_polygon(points,color)
