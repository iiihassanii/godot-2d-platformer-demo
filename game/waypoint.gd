class_name ForestWaypoint
extends Area2D

signal visited(marker: ForestWaypoint)
var kind := &"checkpoint"
var lit := false
var t := 0.0

func _ready() -> void:
	collision_layer=0; collision_mask=2
	var c := CollisionShape2D.new(); var shape := RectangleShape2D.new(); shape.size=Vector2(55,95); c.shape=shape; c.position.y=-42; add_child(c)
	body_entered.connect(func(body: Node2D):
		if body is AdventurePlayer: visited.emit(self)
	)

func _process(dt: float) -> void:
	t += dt
	queue_redraw()

func _draw() -> void:
	var a := Color("c99dee") if kind==&"exit" else Color("8fe0c2")
	if lit or kind==&"exit":
		for i in range(5): draw_circle(Vector2(0,-44),31+i*6,Color(a,0.064),true,-1,true)
	if kind==&"checkpoint":
		draw_style_box(ForestTerrain.surface(Color("314955"),Color("7c9d98"),5),Rect2(-12,-45,24,47))
		draw_circle(Vector2(0,-54),14,Color("213848"),true,-1,true)
		draw_circle(Vector2(0,-55),9,a if lit else Color("87a09b"),true,-1,true)
	else:
		draw_style_box(ForestTerrain.surface(Color("463354"),Color("c397c9"),26),Rect2(-47,-119,94,121))
		draw_style_box(ForestTerrain.surface(Color("8763a9") if lit else Color("282139"),Color("9770b5"),23),Rect2(-35,-105,70,105))
		for i in range(8):
			var x := sin(i*23+t*0.8)*23
			var y := -10-fmod(i*16+t*18,91)
			draw_circle(Vector2(x,y),1.5,Color(a,0.88 if lit else 0.28),true,-1,true)
