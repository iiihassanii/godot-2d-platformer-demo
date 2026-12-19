class_name Mossling
extends Area2D

signal startled
signal defeated
var origin: Vector2
var range_x := 60.0
var t := 0.0
var disabled := false
var burst:=0.0
var variant: StringName = &"moss"

func _ready() -> void:
	origin=position; collision_layer=0; collision_mask=2
	var cs := CollisionShape2D.new(); var shape := RectangleShape2D.new(); shape.size=Vector2(43,24); cs.shape=shape; cs.position.y=-11; add_child(cs)
	body_entered.connect(_touch)

func _physics_process(dt: float) -> void:
	t += dt
	if not disabled: position.x=origin.x+sin(t*1.30+origin.x*0.013)*range_x
	queue_redraw()

func _touch(body: Node2D) -> void:
	if disabled or not body is AdventurePlayer: return
	var p := body as AdventurePlayer
	var top:=global_position.y-23.0
	var crossing_top:=p.previous_foot_y<=top+7.0 and p.global_position.y<=top+17.0
	var over_body:=absf(p.global_position.x-global_position.x)<=25.0
	if p.step_velocity_y>36.0 and crossing_top and over_body:
		disabled=true; set_deferred("monitoring",false); p.bounce_from_monster(); defeated.emit()
		var tw:=create_tween()
		tw.tween_property(self,"burst",1.0,0.29)
		tw.finished.connect(queue_free)
	else: startled.emit()

func _draw() -> void:
	var p:=Vector2(0,-13+sin(t*8)*2)
	var body_color:=Color("8ab781")
	var fringe:=Color("f3b5bb")
	if variant==&"glow": body_color=Color("71d5d3"); fringe=Color("cdd7ff")
	if variant==&"cloud": body_color=Color("f0c8dc"); fringe=Color("fbf7e3")
	if variant==&"starling": body_color=Color("efce80"); fringe=Color("fff2c1")
	if variant==&"gumdrop": body_color=Color("b686df"); fringe=Color("ffe5cc")
	if variant==&"pearl": body_color=Color("e79bc0"); fringe=Color("ffedbc")
	if disabled:
		for i in range(7):
			var spot:=p+Vector2.from_angle(i*TAU/7.0)*(7+burst*27)
			draw_circle(spot,4.4-burst*2.4,Color(fringe,1.0-burst),true,-1,true)
		return
	if variant==&"starling":
		_draw_starling(p,body_color,fringe)
		return
	if variant==&"gumdrop":
		_draw_gumdrop(p,body_color,fringe)
		return
	if variant==&"pearl":
		_draw_pearl(p,body_color,fringe)
		return
	draw_style_box(ForestTerrain.surface(body_color,Color("334b55"),13),Rect2(p-Vector2(20,12),Vector2(40,27)))
	draw_circle(p+Vector2(-8,-3),2.8,Color("29233c"),true,-1,true); draw_circle(p+Vector2(8,-3),2.8,Color("29233c"),true,-1,true)
	draw_arc(p,5,0.20,2.94,9,Color("41526a"),1.4,true)
	draw_circle(p+Vector2(0,-13),5,fringe,true,-1,true)

func _draw_pearl(p: Vector2, ink: Color, glow: Color) -> void:
	for side: float in [-1.0,1.0]:
		var tip:=p+Vector2(side*20,-4)
		draw_circle(tip,8,Color("b771b8"),true,-1,true)
		draw_arc(tip,5,0.1,4.1,12,Color("f3a1ce"),2,true)
	draw_circle(p,15,ink,true,-1,true)
	draw_circle(p+Vector2(0,-13),5.5,glow,true,-1,true)
	for x in [-6.0,6.0]: draw_circle(p+Vector2(x,-1),2.5,Color("44264d"),true,-1,true)
	draw_arc(p+Vector2(0,2),4.5,0.4,2.8,8,Color("653760"),1.4,true)

func _draw_gumdrop(p: Vector2, ink: Color, light: Color) -> void:
	draw_style_box(ForestTerrain.surface(ink,Color("754a99"),12),Rect2(p+Vector2(-17,-15),Vector2(34,29)))
	for x in [-16.0,16.0]: draw_circle(p+Vector2(x,13),4.0,Color("e4a9e5"),true,-1,true)
	for x in [-6.0,6.0]: draw_circle(p+Vector2(x,-1),2.5,Color("402c54"),true,-1,true)
	for i in range(5): draw_line(p+Vector2(i*6-14,-7-(i%2)*4),p+Vector2(i*6-11,-9-(i%2)*4),light,2,true)
	draw_arc(p+Vector2(0,3),4.0,0.5,2.6,8,Color("593867"),1.5,true)

func _draw_starling(p: Vector2, ink: Color, light: Color) -> void:
	var shape:=PackedVector2Array()
	for i in range(10): shape.append(p+Vector2.from_angle(i*TAU/10.0-PI/2.0)*(20.0 if i%2==0 else 14.0))
	draw_colored_polygon(shape,ink)
	shape.append(shape[0]); draw_polyline(shape,Color("9b7c84"),2,true)
	for side: float in [-1.0,1.0]:
		draw_circle(p+Vector2(side*13,-2),5,light,true,-1,true)
		draw_circle(p+Vector2(side*5,-2),2.4,Color("54415e"),true,-1,true)
	draw_arc(p+Vector2(0,2),4,0.4,2.6,9,Color("745973"),1.5,true)
