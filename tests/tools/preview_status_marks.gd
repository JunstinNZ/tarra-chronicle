extends SceneTree

const DESIGNS = [
	["physical_up","Physical ATK Up","BUFF", "Sword + upward arrow", '<path d="M19 3 26 11 23 34H15L12 11Z"/><path d="M9 32h20v6H9zm7 5h6v16h-6zM39 23V12h-7L44 0l12 12h-7v11Z"/>'],
	["magical_up","Magic ATK Up","BUFF", "Staff + upward arrow", '<path d="m17 3 9 8-3 11-10 3-8-8 3-11Zm-1 23h7L15 55H8Z"/><path d="M39 23V12h-7L44 0l12 12h-7v11Z"/>'],
	["regeneration","Regeneration","BUFF", "Cross + recovery cycle", '<path d="M22 15h10v10h10v10H32v10H22V35H12V25h10Z"/><path fill="none" stroke="white" stroke-width="4" stroke-linecap="round" d="M8 15a24 24 0 0 1 42 0M49 45a24 24 0 0 1-41-1"/><path d="m44 8 10 9-13 1ZM13 50 3 41l13-1Z"/>'],
	["immunity","Control Immunity","BUFF", "Shield + protective star", '<path fill="none" stroke="white" stroke-width="5" stroke-linejoin="round" d="M28 3 49 11v17c0 13-10 22-21 27C17 50 7 41 7 28V11Z"/><path d="m28 14 4 9 10 1-7 7 2 10-9-5-9 5 2-10-7-7 10-1Z"/>'],
	["burn","Burn","DEBUFF", "One clear flame", '<path d="M30 1c7 16-1 19 8 25 3-6 4-9 4-12 18 19 10 42-14 42C3 56 0 34 17 20c-1 10 1 12 5 14C30 25 18 16 30 1Zm-1 33c-11 10-11 16 0 18 10-1 11-7 0-18Z" fill-rule="evenodd"/>'],
	["stun","Stun","DEBUFF", "Three orbiting stars", '<path d="m15 1 4 8 9 1-7 6 2 9-8-4-8 4 1-9-6-6 9-1Zm29 15 3 7 8 1-6 5 2 8-7-4-7 4 1-8-5-5 8-1ZM20 33l3 7 8 1-6 5 2 8-7-4-7 4 1-8-5-5 8-1Z"/><path fill="none" stroke="white" stroke-width="3" stroke-linecap="round" d="M32 9c19 0 27 36-1 40M7 33C0 22 3 16 6 13"/>'],
	["fear","Fear","DEBUFF", "Frightened face", '<path fill="none" stroke="white" stroke-width="4" d="M49 29c0 14-9 24-21 24S7 43 7 29 16 5 28 5s21 10 21 24Z"/><path d="M15 19h8v11h-8zm18 0h8v11h-8ZM28 34c7 0 10 7 10 12H18c0-5 3-12 10-12Z"/>'],
	["domination","Domination","DEBUFF", "Eye + spiral pupil", '<path fill="none" stroke="white" stroke-width="4" stroke-linejoin="round" d="M2 28C14 9 42 9 54 28 42 47 14 47 2 28Z"/><path fill="none" stroke="white" stroke-width="3.5" stroke-linecap="round" d="M34 36c-13 7-23-8-13-16 10-8 22 5 13 12-7 5-13-4-7-7 4-2 6 3 3 4"/>'],
	["poison","Poison (reserve)","INACTIVE", "Not used by current enemies", '<path d="M28 1C23 13 8 26 8 37c0 25 40 25 40 0C48 26 33 13 28 1Zm-8 30a4 4 0 1 1 0 8 4 4 0 0 1 0-8Zm16 0a4 4 0 1 1 0 8 4 4 0 0 1 0-8ZM23 43h10v5H23Z" fill-rule="evenodd"/>']
]
const MARK_COLORS = ["#ffd16f","#75baff","#64e58b","#76e4dc","#ff6152","#ffe57d","#ffad6b","#e58cdb","#c18cff"]

func _initialize(): run.call_deferred()
func text_at(parent: Node, value: String, point: Vector2, size: int, color: Color):
	var label := Label.new()
	label.text=value
	label.position=point
	label.add_theme_font_override("font",load("res://assets/ui/themes/body_font.tres"))
	label.add_theme_font_size_override("font_size",size)
	label.add_theme_color_override("font_color",color)
	parent.add_child(label)

func image_at(parent: Node, texture: Texture2D, point: Vector2, extent: Vector2, color: Color = Color.WHITE):
	var rect := TextureRect.new()
	rect.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	rect.texture=texture
	rect.position=point
	rect.size=extent
	rect.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rect.modulate=color
	parent.add_child(rect)

func box(parent: Node, point: Vector2, extent: Vector2, color: Color):
	var rect := ColorRect.new()
	rect.position=point
	rect.size=extent
	rect.color=color
	parent.add_child(rect)

func run():
	root.size=Vector2i(1080,1080)
	root.content_scale_size=Vector2i(1080,1080)
	var canvas := Control.new()
	root.add_child(canvas)
	box(canvas,Vector2.ZERO,Vector2(1080,1080),Color("101b21"))
	text_at(canvas,"STATUS MARKS / COLOR CONCEPT 02",Vector2(40,26),30,Color("f3ebd8"))
	text_at(canvas,"Distinct status colors. No square backing. Enlarged mark + 24 px unit preview.",Vector2(40,70),18,Color("a7b7bd"))
	var directory="res://docs/design/status_marks_v2"
	DirAccess.make_dir_recursive_absolute(directory)
	var portrait: Texture2D=load("res://data/units/allies/kain.tres").portrait
	var icons: Array=[]
	for index in range(DESIGNS.size()):
		var entry: Array=DESIGNS[index]
		var svg: String='<svg xmlns="http://www.w3.org/2000/svg" width="56" height="56" viewBox="0 0 56 56"><g fill="white">'+entry[4]+'</g></svg>'
		svg = svg.replace("white",MARK_COLORS[index])
		var file=FileAccess.open(directory+"/"+entry[0]+".svg",FileAccess.WRITE)
		file.store_string(svg)
		file.close()
		var image:=Image.new()
		if image.load_svg_from_string(svg,3.0)!=OK:
			push_error("Status SVG failed: "+entry[0])
			quit(1)
			return
		var texture:=ImageTexture.create_from_image(image)
		icons.append(texture)
		var origin:=Vector2(40+index%3*340,120+floori(float(index)/3.0)*254)
		var accent:=Color("7ce5ca") if entry[2]=="BUFF" else Color("ffbd83")
		if entry[0]=="domination": accent=Color("d7a4ed")
		if entry[2]=="INACTIVE": accent=Color("8c91a6")
		box(canvas,origin,Vector2(320,234),Color("1b2a31"))
		text_at(canvas,"%02d  %s" % [index+1,entry[1]],origin+Vector2(16,13),21,Color("f3ebd8"))
		text_at(canvas,entry[2],origin+Vector2(16,43),12,accent)
		image_at(canvas,texture,origin+Vector2(24,82),Vector2(76,76))
		text_at(canvas,"MARK",origin+Vector2(38,170),12,Color("91a5ad"))
		box(canvas,origin+Vector2(178,72),Vector2(92,98),Color("e6dfca"))
		image_at(canvas,portrait,origin+Vector2(180,73),Vector2(88,88))
		box(canvas,origin+Vector2(182,158),Vector2(84,9),Color("222b2b"))
		box(canvas,origin+Vector2(184,160),Vector2(68,4),Color("8ee1bb"))
		# A small dark shadow keeps the colored glyph readable over pale portraits.
		image_at(canvas,texture,origin+Vector2(249,133),Vector2(24,24),Color(0.02,0.04,0.05,0.9))
		image_at(canvas,texture,origin+Vector2(248,132),Vector2(24,24))
		text_at(canvas,"24 px ON UNIT",origin+Vector2(171,177),12,Color("91a5ad"))
		text_at(canvas,entry[3],origin+Vector2(16,207),14,Color("b2c0c5"))
	text_at(canvas,"PULSE STUDY",Vector2(40,907),17,Color("f3ebd8"))
	text_at(canvas,"Gentle opacity pulse: 100% > 55% > 100%. Shape stays visible.",Vector2(40,936),18,Color("a7b7bd"))
	for index in range(5):
		image_at(canvas,icons[0],Vector2(52+index*70,978),Vector2(32,32),Color(1,1,1,[1.0,0.75,0.55,0.75,1.0][index]))
	text_at(canvas,"PREVIEW ONLY / No gameplay UI changes",Vector2(548,995),18,Color("7ce5ca"))
	for frame in range(3): await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://docs/previews/status-marks-v2.png")
	quit()
