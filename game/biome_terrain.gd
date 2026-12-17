class_name AdventureBiome
extends ForestTerrain

var map_id: StringName=AdventureMaps.CAVE
var stones: Array
var ledges: Array
var crystal_blue := Color("72e1d6")
var dream_lilac := Color("bb86da")

func _ready() -> void:
	var data: Dictionary=AdventureMaps.GEOMETRY[map_id]
	stones=data.stone; ledges=data.ledges
	sky=CanvasLayer.new(); sky.layer=-10; add_child(sky)
	view=TextureRect.new(); view.texture=AdventureMaps.cover(map_id); view.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	view.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED; sky.add_child(view)
	for r: Rect2 in stones: add_collider(r,false)
	for r: Rect2 in ledges: add_collider(r,true)
	queue_redraw()

func _physics_process(dt: float) -> void:
	lift_clock+=dt
	queue_redraw()

func _process(_dt: float) -> void:
	var sz:=get_viewport_rect().size
	var cx:=camera.get_screen_center_position().x if is_instance_valid(camera) else 560.0
	var p:=clampf((cx-560)/2600,0.0,1.0)
	view.size=sz*1.18; view.position=Vector2(-sz.x*(0.045+0.10*p),-sz.y*0.08)

func _facet(at: Vector2, size: float, glow: Color) -> void:
	var points := PackedVector2Array([at+Vector2(-size*0.45,0),at+Vector2(-size*0.3,-size*0.72),at+Vector2(size*0.11,-size),at+Vector2(size*0.44,-size*0.52),at+Vector2(size*0.42,0)])
	draw_circle(at-Vector2(0,size*0.45),size*0.81,Color(glow,0.09),true,-1,true)
	draw_colored_polygon(points,Color(glow,0.60)); draw_colored_polygon(PackedVector2Array([points[0],points[1],points[2],at]),Color(glow.lightened(0.43),0.80))
	draw_polyline(points,Color(glow.lightened(0.61),0.75),1.8,true)

func _draw() -> void:
	if stones.is_empty(): return
	var cave:=map_id==AdventureMaps.CAVE
	var rnd:=RandomNumberGenerator.new(); rnd.seed=8174
	for r: Rect2 in stones+ledges:
		var small:=r.size.y<40
		var x:=r.position.x; var y:=r.position.y; var w:=r.size.x; var h:=r.size.y
		if cave:
			var base:=Color("282944") if not small else Color("383752")
			draw_style_box(surface(base,Color("675787"),10),r)
			draw_style_box(surface(Color("535078"),Color("9b84be"),7),Rect2(x,y,w,13))
			for i in range(int(w/25)):
				var px:=x+12+i*25
				draw_line(Vector2(px,y+17),Vector2(px+rnd.randf_range(-7,8),y+minf(h-3,rnd.randf_range(25,47))),Color("343958"),2,true)
				if i%7==2: _facet(Vector2(px,y+2),rnd.randf_range(16,29),crystal_blue if i%2==0 else dream_lilac)
				if i%5==3 and not small: _facet(Vector2(px,y+rnd.randf_range(53,83)),rnd.randf_range(8,23),Color("556789"))
		else:
			if not small:
				var shape:=PackedVector2Array([Vector2(x,y+4),Vector2(x+w,y+4),Vector2(x+w*0.84,y+h*0.56),Vector2(x+w*0.57,y+h),Vector2(x+w*0.34,y+h*0.82),Vector2(x+w*0.13,y+h*0.55)])
				draw_colored_polygon(shape,Color("665856")); draw_colored_polygon(PackedVector2Array([shape[0],shape[1],shape[2],Vector2(x+w*0.56,y+h*0.57),shape[5]]),Color("8d7663"))
				for i in range(5):
					var vine_x:=x+w*(0.16+i*0.16); var len:=rnd.randf_range(29,69)
					draw_polyline(PackedVector2Array([Vector2(vine_x,y+11),Vector2(vine_x+9,y+len*0.66),Vector2(vine_x+sin(lift_clock*1.6+i)*4,y+len)]),Color("789e73"),2,true)
			draw_style_box(surface(Color("5c926d"),Color("cee49b"),8),Rect2(x,y,w,15))
			for i in range(int(w/25)):
				var px:=x+12+i*25
				draw_circle(Vector2(px,y+7),rnd.randf_range(1.0,2.4),Color("b9d189"),true,-1,true)
				if i%5==3:
					var root:=Vector2(px,y); var flower:=root+Vector2(sin(lift_clock*1.7+i)*2,-9)
					draw_line(root,flower,Color("628b6e"),2,true)
					for j in range(5): draw_circle(flower+Vector2.from_angle(j*TAU/5)*4,2.8,Color("ffb5b2"),true,-1,true)
					draw_circle(flower,2.7,Color("ffe6a6"),true,-1,true)
	for i in range(55):
		var pt:=Vector2(fmod(i*91.8+lift_clock*(17.0 if not cave else 4.0),3190.0),170+fmod(i*47.4,330)+sin(i+lift_clock)*7)
		if cave: draw_circle(pt,1.25+sin(i+lift_clock*2)*0.5,Color(0.58,0.96,0.91,0.41),true,-1,true)
		else: draw_line(pt,pt+Vector2(12.0+fmod(i,9),-0.8),Color(1,0.96,0.79,0.24),1.4,true)
