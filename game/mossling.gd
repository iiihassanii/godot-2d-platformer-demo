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
	if disabled:
		for i in range(7):
			var spot:=p+Vector2.from_angle(i*TAU/7.0)*(7+burst*27)
			draw_circle(spot,4.4-burst*2.4,Color(fringe,1.0-burst),true,-1,true)
		return
	draw_style_box(ForestTerrain.surface(body_color,Color("334b55"),13),Rect2(p-Vector2(20,12),Vector2(40,27)))
	draw_circle(p+Vector2(-8,-3),2.8,Color("29233c"),true,-1,true); draw_circle(p+Vector2(8,-3),2.8,Color("29233c"),true,-1,true)
	draw_arc(p,5,0.20,2.94,9,Color("41526a"),1.4,true)
	draw_circle(p+Vector2(0,-13),5,fringe,true,-1,true)
