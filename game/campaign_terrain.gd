class_name CampaignTerrain
extends ForestTerrain

var map_id: StringName
var layout: Dictionary
var foreground: TextureRect
var drift: Node2D
var clock := 0.0

func _ready() -> void:
	layout=CampaignMaps.layout(map_id)
	sky=CanvasLayer.new(); sky.layer=-10; add_child(sky)
	view=_panel(AdventureMaps.cover(map_id))
	foreground=_panel(load("res://art/campaign/%s_near.svg" % String(map_id).split("_")[0]))
	for r: Rect2 in layout.stone: _platform(r,false)
	for r: Rect2 in layout.ledges: _platform(r,true)
	for track: Dictionary in layout.lifts:
		var mover:=CampaignLift.new(); mover.track=track; add_child(mover)
		mover.draw.connect(_draw_surface.bind(mover,Vector2(track.width,22),true,true))
	for section: Array in layout.sections:
		var anchor:=Node2D.new(); anchor.position.x=float(section[0]); anchor.z_index=-2; add_child(anchor)
		anchor.draw.connect(_draw_landmark.bind(anchor,section[1]))
	drift=Node2D.new(); drift.z_index=-1; add_child(drift); drift.draw.connect(_draw_drift)

func _panel(tex: Texture2D) -> TextureRect:
	var panel:=TextureRect.new(); panel.texture=tex; panel.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	panel.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED; panel.mouse_filter=Control.MOUSE_FILTER_IGNORE; sky.add_child(panel)
	return panel

func _draw() -> void: pass
func _physics_process(dt: float) -> void: clock+=dt

func _process(_dt: float) -> void:
	var sz:=get_viewport_rect().size
	var cx:=camera.get_screen_center_position().x if is_instance_valid(camera) else 560.0
	var t:=clampf((cx-560.0)/maxf(1.0,float(layout.bounds)-1120.0),0.0,1.0)
	view.size=sz*1.16; view.position=Vector2(-sz.x*(0.025+0.09*t),-sz.y*0.075)
	foreground.size=sz*1.27; foreground.position=Vector2(-sz.x*(0.035+0.20*t),-sz.y*0.13)
	drift.queue_redraw()

func _platform(rect: Rect2, one_way: bool) -> void:
	add_collider(rect,one_way)
	var art:=Node2D.new(); art.position=rect.position; add_child(art)
	art.draw.connect(_draw_surface.bind(art,rect.size,one_way,false))

func _draw_surface(n: Node2D, size: Vector2, thin: bool, moving: bool) -> void:
	match map_id:
		CampaignMaps.CORAL: _coral_surface(n,size,thin,moving)
		CampaignMaps.CANDY: _candy_surface(n,size,thin,moving)
		CampaignMaps.CASTLE: _castle_surface(n,size,thin,moving)

func _coral_surface(n: Node2D, size: Vector2, thin: bool, moving: bool) -> void:
	var body:=Color("226580") if not thin else Color("418ba1")
	if moving: body=Color("287e93")
	n.draw_style_box(surface(body,Color("579cb2"),12),Rect2(Vector2(-size.x/2.0,0) if moving else Vector2.ZERO,size))
	var offset:= -size.x/2.0 if moving else 0.0
	n.draw_style_box(surface(Color("8cd2bd") if not moving else Color("ffe6a9"),Color("dbf0d7"),7),Rect2(offset,0,size.x,12))
	for i in range(1,int(size.x/27)):
		var x:=offset+i*27.0
		if not thin:
			n.draw_arc(Vector2(x,34),6+float(i%4),0.1,3.15,7,Color("70b8b1"),1.4,true)
			if i%5==1: n.draw_circle(Vector2(x,56),3.5,Color("8cd2bd"),true,-1,true)
		elif moving:
			n.draw_colored_polygon(PackedVector2Array([Vector2(x-4,15),Vector2(x,12),Vector2(x+4,15),Vector2(x,18)]),Color("c4eff0"))

func _draw_landmark(n: Node2D, kind: StringName) -> void:
	match map_id:
		CampaignMaps.CORAL: _coral_landmark(n,kind)
		CampaignMaps.CANDY: _candy_landmark(n,kind)
		CampaignMaps.CASTLE: _castle_landmark(n,kind)

func _coral_landmark(n: Node2D, kind: StringName) -> void:
	var teal:=Color(0.31,0.73,0.76,0.50)
	var pink:=Color(0.88,0.55,0.69,0.66)
	match kind:
		&"beach",&"coral",&"reef",&"shell":
			for i in range(7):
				var x: float=(i-3)*20; var h: float=30+float((i*59)%82)
				n.draw_polyline(PackedVector2Array([Vector2(x,456),Vector2(x*1.08,456-h*0.70),Vector2(x*1.46,456-h)]),pink if i%2 else teal,8,true)
				n.draw_circle(Vector2(x*1.46,456-h),5,pink if i%2 else teal,true,-1,true)
		&"pearl",&"ruins",&"arches",&"sanctuary",&"lift":
			n.draw_arc(Vector2(0,403),83,PI,TAU,40,teal,15,true)
			for x in [-83.0,83.0]:
				n.draw_rect(Rect2(x-7,400,14,87),teal)
				n.draw_rect(Rect2(x-12,397,24,8),pink)
			if kind==&"pearl" or kind==&"sanctuary":
				n.draw_circle(Vector2(0,361),21,Color(1.0,0.85,0.66,0.18),true,-1,true)
				n.draw_circle(Vector2(0,361),10,Color("ffe8c2"),true,-1,true)

func _draw_drift() -> void:
	var visible: Rect2=(get_global_transform_with_canvas().affine_inverse()*get_viewport_rect()).grow(20)
	for i in range(52):
		var p:=Vector2(fposmod(i*169.7+clock*7.0,float(layout.bounds)),85.0+fposmod(i*49.1-clock*9.0,462.0))
		if not visible.has_point(p): continue
		match map_id:
			CampaignMaps.CORAL:
				drift.draw_circle(p,2.0+i%4,Color(0.60,0.94,0.98,0.35),false,1.0,true)
			CampaignMaps.CANDY:
				if i%2==0: drift.draw_line(p-Vector2(3,2),p+Vector2(3,2),Color(1,0.92,0.83,0.48),2.0,true)
			CampaignMaps.CASTLE:
				var ink:=Color(1,0.84,0.48,0.21+0.14*sin(clock*1.6+i))
				drift.draw_line(p-Vector2(4,0),p+Vector2(4,0),ink,1.3,true)
				drift.draw_line(p-Vector2(0,5),p+Vector2(0,5),ink,1.3,true)

func _candy_surface(n: Node2D, size: Vector2, thin: bool, moving: bool) -> void:
	var x0: float=-size.x*0.5 if moving else 0.0
	var fill:=Color("814967") if not thin else Color("cb78b9")
	if moving: fill=Color("975ea8")
	n.draw_style_box(surface(fill,Color("bd7f9a"),12),Rect2(x0,0,size.x,size.y))
	if not thin:
		n.draw_rect(Rect2(x0+5,34,size.x-10,9),Color("9e607e"))
		n.draw_rect(Rect2(x0+5,62,size.x-10,5),Color("744055"))
	n.draw_style_box(surface(Color("ffcfdb") if not moving else Color("fbe99e"),Color("fff3e4"),8),Rect2(x0,0,size.x,13))
	for i in range(1,int(size.x/25)):
		var x:=x0+i*25.0
		if not thin: n.draw_circle(Vector2(x,13),3.5+float(i%5),Color("ffbbce"),true,-1,true)
		else: n.draw_line(Vector2(x-3,8),Vector2(x+3,14),Color("de85aa"),2,true)

func _candy_landmark(n: Node2D, kind: StringName) -> void:
	var rose:=Color(0.96,0.56,0.68,0.64)
	var sweets:=Color(0.98,0.79,0.67,0.57)
	match kind:
		&"tunnel",&"gingerbread",&"candy_gate":
			n.draw_colored_polygon(PackedVector2Array([Vector2(-92,390),Vector2(0,294),Vector2(92,390)]),rose)
			n.draw_style_box(surface(Color(0.52,0.27,0.40,0.67),sweets,7),Rect2(-72,384,144,103))
			n.draw_style_box(surface(Color("9e6687"),sweets,18),Rect2(-26,398,52,80))
			for x in [-49,49]: n.draw_circle(Vector2(x,407),9.0,sweets,true,-1,true)
		_:
			for i in range(3):
				var p:=Vector2(i*74-74,356+float((i*71)%53))
				n.draw_line(p,Vector2(p.x+9,486),sweets,7,true)
				n.draw_circle(p,21.0+i*3,rose,true,-1,true)
				n.draw_arc(p,11.0+i*2,0.0,5.8,19,sweets,4,true)

func _castle_surface(n: Node2D, size: Vector2, thin: bool, moving: bool) -> void:
	var x0: float=-size.x*0.5 if moving else 0.0
	var fill:=Color("363a69") if not thin else Color("6667a0")
	if moving: fill=Color("7560a1")
	n.draw_style_box(surface(fill,Color("7776a5"),5),Rect2(x0,0,size.x,size.y))
	n.draw_style_box(surface(Color("a5a4cf") if not moving else Color("f9d586"),Color("ead8ee"),5),Rect2(x0,0,size.x,12))
	for i in range(1,int(size.x/34)):
		var x:=x0+i*34.0
		if not thin:
			n.draw_line(Vector2(x,19),Vector2(x,39),Color("565982"),2,true)
			if i%3==1: n.draw_style_box(surface(Color("4d4b7e"),Color("8174a2"),7),Rect2(x-9,50,18,31))
		else: n.draw_circle(Vector2(x,15),2.8,Color("f6d592"),true,-1,true)

func _castle_landmark(n: Node2D, kind: StringName) -> void:
	var gold:=Color(1.0,0.81,0.49,0.61)
	var shadow:=Color(0.35,0.31,0.61,0.58)
	if kind==&"bridge" or kind==&"lift":
		n.draw_polyline(PackedVector2Array([Vector2(-109,383),Vector2(-62,417),Vector2(62,417),Vector2(109,383)]),gold,3,true)
		for x in [-108,-70,70,108]:
			n.draw_line(Vector2(x,386),Vector2(x,473),shadow,9,true)
			n.draw_circle(Vector2(x,382),6,gold,true,-1,true)
	else:
		n.draw_style_box(surface(shadow,gold if kind==&"crown" else Color("6c6397"),7),Rect2(-52,295,104,208))
		n.draw_colored_polygon(PackedVector2Array([Vector2(-60,296),Vector2(0,218),Vector2(60,296)]),shadow)
		for y in [326,388]:
			n.draw_style_box(surface(gold,Color("e2a974"),7),Rect2(-9,y,18,34))
			n.draw_line(Vector2(0,y+3),Vector2(0,y+31),shadow,2,true)
		if kind==&"crown":
			for i in range(4): n.draw_circle(Vector2(-45+i*30,271-float(i%2)*12),4,gold,true,-1,true)
