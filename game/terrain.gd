class_name ForestTerrain
extends Node2D
const BG := preload("res://art/forest_backdrop.webp")
const PLAZA := 5120.0
const LEDGES := [
	Rect2(-180,485,700,280), Rect2(610,485,420,280), Rect2(1142,465,555,288),
	Rect2(1965,482,510,285), Rect2(2589,453,510,280), Rect2(3270,493,515,280),
	Rect2(3955,482,604,280), Rect2(4610,458,750,310),
	Rect2(265,393,155,33), Rect2(790,370,158,32), Rect2(1235,349,156,29),
	Rect2(1446,295,160,31), Rect2(1619,248,120,30), Rect2(1742,336,116,33),
	Rect2(2135,372,175,30), Rect2(2295,296,161,30), Rect2(2700,350,153,30),
	Rect2(2958,300,177,31), Rect2(3124,383,116,31), Rect2(3395,383,140,30),
	Rect2(3606,319,152,31), Rect2(4035,357,174,30), Rect2(4250,281,147,31),
	Rect2(4475,352,125,32), Rect2(4810,342,156,31), Rect2(4558,477,53,26)
]
var camera: Camera2D
var sky: CanvasLayer
var view: TextureRect
var lift: AnimatableBody2D
var lift_clock := 0.0
var far_draw: Node2D

func _ready() -> void:
	sky = CanvasLayer.new(); sky.layer = -10; add_child(sky)
	view = TextureRect.new(); view.texture=BG; view.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	view.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED; sky.add_child(view)
	far_draw = Node2D.new(); far_draw.z_index = -4; add_child(far_draw); far_draw.draw.connect(_draw_details)
	for r: Rect2 in LEDGES: add_collider(r,r.size.y<70)
	lift = AnimatableBody2D.new(); lift.position = Vector2(1821,447); add_child(lift)
	var c := CollisionShape2D.new(); var shape := RectangleShape2D.new(); shape.size = Vector2(127,26)
	c.shape=shape; c.position=Vector2(0,13); lift.add_child(c)
	lift.draw.connect(func():
		lift.draw_style_box(surface(Color("594165"),Color("ac82af"),11),Rect2(-64,0,128,26))
		for x in range(-46,47,23): lift.draw_circle(Vector2(x,10),3,Color("ffd888"),true,-1,true)
	)

func add_collider(r: Rect2, one_way: bool) -> StaticBody2D:
	var b := StaticBody2D.new(); b.position=r.get_center(); add_child(b)
	var c := CollisionShape2D.new(); var s := RectangleShape2D.new(); s.size=r.size; c.shape=s
	c.one_way_collision=one_way; b.add_child(c); return b

func _physics_process(dt: float) -> void:
	lift_clock += dt
	lift.position = Vector2(1821+sin(lift_clock*1.45)*67,435+cos(lift_clock*1.45)*31)

func _process(_dt: float) -> void:
	var viewport_size := get_viewport_rect().size
	var camera_x := camera.get_screen_center_position().x if is_instance_valid(camera) else 560.0
	var p := clampf((camera_x-560)/4500,0,1)
	view.size=viewport_size * 1.19; view.position=Vector2(-viewport_size.x*(0.05+0.12*p),-viewport_size.y*0.10)
	far_draw.position.x = camera_x * 0.12

static func surface(fill: Color, edge: Color, radius: int) -> StyleBoxFlat:
	var s := StyleBoxFlat.new(); s.bg_color=fill; s.border_color=edge; s.set_border_width_all(2); s.set_corner_radius_all(radius); return s

func _draw() -> void:
	var rng := RandomNumberGenerator.new(); rng.seed=910
	for r: Rect2 in LEDGES:
		var high := r.size.y < 70
		var box := surface(Color("234348") if high else Color("21343f"),Color("2c5960"),12)
		draw_style_box(box,r)
		var top := Rect2(r.position,Vector2(r.size.x,15))
		draw_style_box(surface(Color("477d58"),Color("9db970"),8),top)
		for i in range(int(r.size.x / 21)):
			var at := r.position + Vector2(i*21+rng.randf_range(3,19),rng.randf_range(5,18))
			draw_circle(at,rng.randf_range(1.2,4.2),Color("82aa70"),true,-1,true)
			if i%4 == 2:
				draw_line(at+Vector2(-2,0),at+Vector2(-7,-13),Color("87ab73"),2,true)
				draw_line(at,at+Vector2(9,-11),Color("628e68"),2,true)
			if not high:
				var nx := at.x
				draw_arc(Vector2(nx,r.position.y+rng.randf_range(30,120)),rng.randf_range(3,10),3.2,5.8,7,Color("324a51"),1.4,true)
			if i%9==4:
				var stem := at + Vector2(0,-16)
				draw_line(stem, at,Color("cad798"),2,true)
				for j in range(5): draw_circle(stem+Vector2.from_angle(j*TAU/5.0)*3.7,2.3,Color("d9a0b7"),true,-1,true)
				draw_circle(stem,2.3,Color("ffe4a6"),true,-1,true)

	for i in range(5):
		var x:=4560.0+i*10.0
		draw_line(Vector2(x,478),Vector2(x,498),Color("b18269"),7.0,true)
	draw_line(Vector2(4559,472),Vector2(4612,472),Color("c1a178"),3.0,true)
	for x: float in [4559.0,4612.0]: draw_line(Vector2(x,461),Vector2(x,492),Color("796351"),5.0,true)

func _draw_details() -> void:
	var n := far_draw
	for x: float in [438.0,1740.0,2940.0,3860.0]:
		for i in range(9):
			n.draw_line(Vector2(x+i*5,280+i*3),Vector2(x-20+i*10,660),Color(0.57,0.85,0.88,0.04+i*0.015),5,true)
	for x: float in [780.0,1850.0,2900.0,3980.0,4860.0]:
		for i in range(5):
			var base := Vector2(x+i*43,521)
			var h := 110.0 + 43*sin(i*79+x)
			n.draw_rect(Rect2(base-Vector2(0,h),Vector2(30,h)),Color(0.13,0.26,0.36,0.38))
			for j in range(4): n.draw_rect(Rect2(base+Vector2(j*8,-h-7),Vector2(6,9)),Color(0.13,0.26,0.36,0.38))
	for x: float in [560.0,1079.0,2532.0,3872.0]:
		for i in range(10):
			var y := 546.0+sin(i*0.43)*13
			n.draw_circle(Vector2(x-42+i*9,y),9,Color(0.29,0.57,0.65,0.32),true,-1,true)
	var cave:=Vector2(2628,450)
	n.draw_style_box(surface(Color("252642"),Color("786494"),36),Rect2(cave-Vector2(38,86),Vector2(110,88)))
	n.draw_style_box(surface(Color("171f36"),Color("4c526a"),26),Rect2(cave-Vector2(26,70),Vector2(84,71)))
	for i in range(3):
		n.draw_circle(cave+Vector2(-25+i*17,-13+sin(i*2)*6),7,Color("ba87bc"),true,-1,true)
	for i in range(150):
		var p := Vector2(i*34.1,95+fmod(i*67.1,350))
		n.draw_circle(p,4,Color(1,0.87,0.51,0.10),true,-1,true)
		n.draw_circle(p,1.4,Color(1,0.87,0.51,0.55),true,-1,true)
