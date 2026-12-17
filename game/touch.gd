class_name AdventureTouch
extends Control

signal move_axis(value: float)
signal jump
var occupied: Dictionary = {}
var mouse_held := false

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	resized.connect(queue_redraw)

func button_center(id: StringName) -> Vector2:
	match id:
		&"left": return Vector2(87,size.y-77)
		&"right": return Vector2(206,size.y-77)
		_: return Vector2(size.x-94,size.y-82)

func classify(p: Vector2) -> StringName:
	for id: StringName in [&"left",&"right",&"jump"]:
		if p.distance_to(button_center(id)) < (65.0 if id==&"jump" else 54.0): return id
	return &""

func _input(e: InputEvent) -> void:
	if not is_visible_in_tree() or get_tree().paused: return
	if e is InputEventScreenTouch:
		if e.pressed:
			if classify(e.position)==&"": return
			set_finger(e.index,classify(e.position))
		else:
			if not occupied.has(e.index): return
			set_finger(e.index,&"")
		get_viewport().set_input_as_handled()
	elif e is InputEventScreenDrag and occupied.has(e.index):
		if occupied[e.index] != &"jump": set_finger(e.index,classify(e.position),false,true)
		get_viewport().set_input_as_handled()
	elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and not OS.has_feature("mobile"):
		if e.pressed:
			var id := classify(e.position)
			if id==&"": return
			mouse_held=true; set_finger(-1,id)
		elif mouse_held:
			mouse_held=false; set_finger(-1,&"")

func set_finger(i: int,id: StringName,allow_jump := true,keep := false) -> void:
	var prior: StringName=occupied.get(i,&"")
	if id==&"" and not keep: occupied.erase(i)
	else: occupied[i]=id
	if allow_jump and id==&"jump" and prior!=&"jump": jump.emit()
	move_axis.emit(float(int(occupied.values().has(&"right"))-int(occupied.values().has(&"left"))))
	queue_redraw()

func clear() -> void:
	occupied.clear(); mouse_held=false; move_axis.emit(0); queue_redraw()

func _draw() -> void:
	for id: StringName in [&"left",&"right",&"jump"]:
		var p := button_center(id)
		var r := 47.0 if id != &"jump" else 54.0
		var pressed := occupied.values().has(id)
		draw_circle(p+Vector2(0,4),r,Color(0.11,0.07,0.18,0.25),true,-1,true)
		draw_circle(p,r,Color(0.36,0.24,0.49,0.91) if pressed else Color(0.10,0.15,0.22,0.65),true,-1,true)
		draw_arc(p,r-2,0,TAU,64,Color(0.96,0.83,0.74,0.58),2,true)
		var line := Color("ffebcc")
		if id==&"jump":
			draw_polyline(PackedVector2Array([p+Vector2(-14,-2),p+Vector2(0,-18),p+Vector2(14,-2)]),line,5,true)
			draw_line(p+Vector2(0,-16),p+Vector2(0,18),line,5,true)
		else:
			var s := -1.0 if id==&"left" else 1.0
			draw_polyline(PackedVector2Array([p+Vector2(-s*8,-13),p+Vector2(s*9,0),p+Vector2(-s*8,13)]),line,5,true)
