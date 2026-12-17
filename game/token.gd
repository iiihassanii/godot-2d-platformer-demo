class_name ForestToken
extends Area2D

signal picked(kind: StringName, id: StringName, at: Vector2)
var kind: StringName = &"coin"
var token_id: StringName
var taken := false
var t := 0.0
const COLORS := {&"coin":Color("ffe08d"),&"star":Color("f9bea9"),&"crystal":Color("facaff"),&"key":Color("b9f2cf")}

func _ready() -> void:
	collision_layer = 0; collision_mask = 2; z_index=2
	var c := CollisionShape2D.new(); var shape := CircleShape2D.new(); shape.radius = 23
	c.shape=shape; c.position.y = -3; add_child(c)
	body_entered.connect(_on_body)

func _on_body(body: Node2D) -> void:
	if taken or not body is AdventurePlayer: return
	taken=true; picked.emit(kind,token_id,global_position)
	var tw := create_tween().set_parallel(true)
	tw.tween_property(self,"position:y",position.y-38,0.25).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(self,"modulate:a",0.0,0.25)
	tw.finished.connect(queue_free)

func _process(dt: float) -> void:
	t += dt; queue_redraw()

func _draw() -> void:
	var ink: Color = COLORS[kind]
	var p := Vector2(0,sin(t*4+position.x*0.012)*3)
	var radius := 11.0 if kind==&"coin" else 15.0
	for i in range(4): draw_circle(p,radius+3.0+i*3,Color(ink,0.06),true,-1,true)
	match kind:
		&"coin":
			draw_circle(p,11,Color("bd774c"),true,-1,true); draw_circle(p,8.5,ink,true,-1,true)
			draw_arc(p,6.0,0,TAU,16,Color("edae62"),1.4,true); draw_line(p-Vector2(0,3),p+Vector2(0,3),Color("b77750"),2,true)
		&"star":
			var points := PackedVector2Array()
			for i in range(10): points.append(p+Vector2.from_angle(i*TAU/10.0-PI/2)*(16 if i%2==0 else 8))
			draw_colored_polygon(points,ink); points.append(points[0]); draw_polyline(points,Color("d68484"),2,true)
		&"crystal":
			var q := PackedVector2Array([p+Vector2(0,-17),p+Vector2(12,-4),p+Vector2(7,10),p+Vector2(0,15),p+Vector2(-8,10),p+Vector2(-12,-4)])
			draw_colored_polygon(q,ink); draw_colored_polygon(PackedVector2Array([q[0],q[2],q[3],p]),Color("c58af4")); q.append(q[0]); draw_polyline(q,Color("fff0ff"),1.6,true)
		&"key":
			draw_circle(p+Vector2(-6,-5),6,ink,false,3,true); draw_line(p+Vector2(-2,-1),p+Vector2(10,10),ink,4,true); draw_line(p+Vector2(6,6),p+Vector2(10,2),ink,3,true)
