class_name AdventureBiome
extends ForestTerrain

var map_id: StringName=AdventureMaps.CAVE
var cave: bool
var motes: Node2D
var sky_plants: Array[Dictionary] = []
const CRYSTAL_BLUE := Color("72e1d6")
const DREAM_LILAC := Color("bb86da")

func _ready() -> void:
	var data: Dictionary=AdventureMaps.GEOMETRY[map_id]
	cave=map_id==AdventureMaps.CAVE
	sky=CanvasLayer.new(); sky.layer=-10; add_child(sky)
	view=TextureRect.new(); view.texture=AdventureMaps.cover(map_id); view.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	view.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED; sky.add_child(view)
	var rng:=RandomNumberGenerator.new(); rng.seed=8174
	for r: Rect2 in data.stone:
		add_collider(r,false)
		_add_platform(r,rng)
	for r: Rect2 in data.ledges:
		add_collider(r,true)
		_add_platform(r,rng)
	motes=_layer(self,_draw_motes)

func _draw() -> void:
	# ForestTerrain supplies shared background/collision fields, not its art.
	pass

func _physics_process(dt: float) -> void:
	lift_clock+=dt

func _process(_dt: float) -> void:
	var sz:=get_viewport_rect().size
	var cx:=camera.get_screen_center_position().x if is_instance_valid(camera) else 560.0
	var p:=clampf((cx-560)/2600,0.0,1.0)
	view.size=sz*1.18; view.position=Vector2(-sz.x*(0.045+0.10*p),-sz.y*0.08)
	var visible_world:=_visible_world()
	for plants in sky_plants:
		# Draw commands stay cached while far off screen. Include room for sway.
		if visible_world.intersects(plants.bounds):
			plants.vines.queue_redraw()
			plants.blossoms.queue_redraw()
	motes.queue_redraw()

func _visible_world() -> Rect2:
	return (get_global_transform_with_canvas().affine_inverse() * get_viewport_rect()).grow(24)

func _layer(parent: Node2D, draw_layer: Callable) -> Node2D:
	var layer:=Node2D.new()
	parent.add_child(layer)
	layer.draw.connect(draw_layer.bind(layer))
	return layer

func _add_platform(r: Rect2, rng: RandomNumberGenerator) -> void:
	# Each platform owns its art, so the renderer can cull it independently.
	var w:=r.size.x; var h:=r.size.y
	var small:=h<40
	var art:=Node2D.new(); art.position=r.position; add_child(art)
	if cave:
		var cracks:=PackedVector2Array()
		var facets: Array[Dictionary] = []
		for i in range(int(w/25)):
			var px:=12+i*25
			cracks.append(Vector2(px+rng.randf_range(-7,8),minf(h-3,rng.randf_range(25,47))))
			if i%7==2: facets.append({"at":Vector2(px,2),"size":rng.randf_range(16,29),"glow":CRYSTAL_BLUE if i%2==0 else DREAM_LILAC})
			if i%5==3 and not small: facets.append({"at":Vector2(px,rng.randf_range(53,83)),"size":rng.randf_range(8,23),"glow":Color("556789")})
		_layer(art,_draw_cave_platform.bind(r.size,cracks,facets))
	else:
		var lengths:=PackedFloat32Array()
		if not small:
			_layer(art,_draw_island_base.bind(r.size))
			for i in range(5): lengths.append(rng.randf_range(29,69))
		var vines:=_layer(art,_draw_vines.bind(w,lengths))
		var specks:=PackedFloat32Array()
		for i in range(int(w/25)): specks.append(rng.randf_range(1.0,2.4))
		_layer(art,_draw_island_top.bind(w,specks))
		var flowers:=_layer(art,_draw_flowers.bind(specks.size()))
		sky_plants.append({"bounds":r,"vines":vines,"blossoms":flowers})

func _facet(n: Node2D, at: Vector2, size: float, glow: Color) -> void:
	var points := PackedVector2Array([at+Vector2(-size*0.45,0),at+Vector2(-size*0.3,-size*0.72),at+Vector2(size*0.11,-size),at+Vector2(size*0.44,-size*0.52),at+Vector2(size*0.42,0)])
	n.draw_circle(at-Vector2(0,size*0.45),size*0.81,Color(glow,0.09),true,-1,true)
	n.draw_colored_polygon(points,Color(glow,0.60)); n.draw_colored_polygon(PackedVector2Array([points[0],points[1],points[2],at]),Color(glow.lightened(0.43),0.80))
	n.draw_polyline(points,Color(glow.lightened(0.61),0.75),1.8,true)

func _draw_cave_platform(n: Node2D, size: Vector2, cracks: PackedVector2Array, facets: Array[Dictionary]) -> void:
	var base:=Color("282944") if size.y>=40 else Color("383752")
	n.draw_style_box(surface(base,Color("675787"),10),Rect2(Vector2.ZERO,size))
	n.draw_style_box(surface(Color("535078"),Color("9b84be"),7),Rect2(0,0,size.x,13))
	var facet_index:=0
	for i in range(cracks.size()):
		var px:=12+i*25
		n.draw_line(Vector2(px,17),cracks[i],Color("343958"),2,true)
		while facet_index<facets.size() and facets[facet_index].at.x==px:
			var f:=facets[facet_index]
			_facet(n,f.at,f.size,f.glow)
			facet_index+=1

func _draw_island_base(n: Node2D, size: Vector2) -> void:
	var w:=size.x; var h:=size.y
	var shape:=PackedVector2Array([Vector2(0,4),Vector2(w,4),Vector2(w*0.84,h*0.56),Vector2(w*0.57,h),Vector2(w*0.34,h*0.82),Vector2(w*0.13,h*0.55)])
	n.draw_colored_polygon(shape,Color("665856")); n.draw_colored_polygon(PackedVector2Array([shape[0],shape[1],shape[2],Vector2(w*0.56,h*0.57),shape[5]]),Color("8d7663"))

func _draw_vines(n: Node2D, w: float, lengths: PackedFloat32Array) -> void:
	for i in range(lengths.size()):
		var x:=w*(0.16+i*0.16); var len:=lengths[i]
		n.draw_polyline(PackedVector2Array([Vector2(x,11),Vector2(x+9,len*0.66),Vector2(x+sin(lift_clock*1.6+i)*4,len)]),Color("789e73"),2,true)

func _draw_island_top(n: Node2D, w: float, specks: PackedFloat32Array) -> void:
	n.draw_style_box(surface(Color("5c926d"),Color("cee49b"),8),Rect2(0,0,w,15))
	for i in range(specks.size()): n.draw_circle(Vector2(12+i*25,7),specks[i],Color("b9d189"),true,-1,true)

func _draw_flowers(n: Node2D, specks: int) -> void:
	for i in range(3,specks,5):
		var root:=Vector2(12+i*25,0); var flower:=root+Vector2(sin(lift_clock*1.7+i)*2,-9)
		n.draw_line(root,flower,Color("628b6e"),2,true)
		for j in range(5): n.draw_circle(flower+Vector2.from_angle(j*TAU/5)*4,2.8,Color("ffb5b2"),true,-1,true)
		n.draw_circle(flower,2.7,Color("ffe6a6"),true,-1,true)

func _draw_motes(n: Node2D) -> void:
	var visible_world:=_visible_world()
	for i in range(55):
		var pt:=Vector2(fmod(i*91.8+lift_clock*(4.0 if cave else 17.0),3190.0),170+fmod(i*47.4,330)+sin(i+lift_clock)*7)
		if not visible_world.has_point(pt): continue
		if cave: n.draw_circle(pt,1.25+sin(i+lift_clock*2)*0.5,Color(0.58,0.96,0.91,0.41),true,-1,true)
		else: n.draw_line(pt,pt+Vector2(12.0+fmod(i,9),-0.8),Color(1,0.96,0.79,0.24),1.4,true)
