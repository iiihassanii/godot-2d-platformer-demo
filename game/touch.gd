class_name AdventureTouch
extends Control

signal move_axis(value: float)
signal jump

const LEFT := &"left"
const RIGHT := &"right"
const JUMP := &"jump"
const SWITCH_MARGIN := 10.0
const MOUSE_ID := -1

# Contacts can leave and re-enter the pad without reopening as a jump contact.
var occupied: Dictionary = {}
var direction_order: Array[int] = []
var active_direction: StringName = &""

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	resized.connect(queue_redraw)

func button_center(id: StringName) -> Vector2:
	match id:
		LEFT: return Vector2(87,size.y-77)
		RIGHT: return Vector2(206,size.y-77)
		_: return Vector2(size.x-94,size.y-82)

func _direction_at(p: Vector2, prior: StringName, held: bool) -> StringName:
	var left_center:=button_center(LEFT)
	var right_center:=button_center(RIGHT)
	var pad:=Rect2(left_center.x-69.0,left_center.y-62.0,right_center.x-left_center.x+138.0,124.0)
	if held: pad=pad.grow(24.0)
	if not pad.has_point(p): return &""
	var seam:=(left_center.x+right_center.x)*0.5
	if prior==LEFT and p.x<seam+SWITCH_MARGIN: return LEFT
	if prior==RIGHT and p.x>seam-SWITCH_MARGIN: return RIGHT
	return LEFT if p.x<seam else RIGHT

func _press(index: int, p: Vector2) -> bool:
	if occupied.has(index): _release(index)
	if p.distance_squared_to(button_center(JUMP))<65.0*65.0:
		occupied[index]=JUMP
		jump.emit()
		queue_redraw()
		return true
	var id:=_direction_at(p,&"",false)
	if id==&"": return false
	_set_direction(index,id)
	return true

func _drag(index: int, p: Vector2) -> bool:
	if not occupied.has(index): return false
	var prior: StringName=occupied[index]
	if prior!=JUMP:
		var id:=_direction_at(p,prior,true)
		if id!=prior: _set_direction(index,id)
	return true

func _set_direction(index: int, id: StringName) -> void:
	occupied[index]=id
	direction_order.erase(index)
	if id!=&"": direction_order.append(index)
	_update_axis()

func _release(index: int) -> bool:
	if not occupied.has(index): return false
	var prior: StringName=occupied[index]
	occupied.erase(index)
	direction_order.erase(index)
	_update_axis()
	if prior==JUMP: queue_redraw()
	return true

func _update_axis() -> void:
	# The most recent directional intent wins when both arrows are held.
	var next: StringName=&"" if direction_order.is_empty() else occupied[direction_order.back()]
	if next==active_direction: return
	active_direction=next
	move_axis.emit(-1.0 if next==LEFT else 1.0 if next==RIGHT else 0.0)
	queue_redraw()

func _input(e: InputEvent) -> void:
	if not is_visible_in_tree() or get_tree().paused: return
	var handled:=false
	if e is InputEventScreenTouch:
		handled=_press(e.index,e.position) if e.pressed and not e.canceled else _release(e.index)
	elif e is InputEventScreenDrag:
		handled=_drag(e.index,e.position)
	elif not OS.has_feature("mobile"):
		if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
			handled=_press(MOUSE_ID,e.position) if e.pressed else _release(MOUSE_ID)
		elif e is InputEventMouseMotion:
			handled=_drag(MOUSE_ID,e.position)
	if handled: get_viewport().set_input_as_handled()

func clear() -> void:
	occupied.clear(); direction_order.clear(); active_direction=&""; move_axis.emit(0.0); queue_redraw()

func _draw() -> void:
	for id: StringName in [&"left",&"right",&"jump"]:
		var p := button_center(id)
		var r := 47.0 if id != &"jump" else 54.0
		var pressed := occupied.values().has(id) if id==&"jump" else id==active_direction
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
