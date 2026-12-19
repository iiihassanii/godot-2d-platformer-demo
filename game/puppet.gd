class_name StoryPuppet
extends Node2D

var pose := &"idle"
var facing := 1.0
var t := 0.0
var base_scale := 1.0
var sprite: Sprite2D
@export var gaits: Texture2D
@export var crawls := false
@export var poses: Dictionary = {}

func _ready() -> void:
	sprite = Sprite2D.new(); sprite.centered = false; sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	add_child(sprite)

func _process(dt: float) -> void:
	t += dt
	var source := pose
	var bob := sin(t*4.1)*1.1
	var tilt := 0.0
	var squash := Vector2.ONE
	match pose:
		&"walk":
			bob = -absf(sin(t*10))*4; tilt = sin(t*10)*0.069
			pass
		&"run":
			bob = -absf(sin(t*17))*5; tilt = sin(t*17)*0.105
			pass
		&"jump": tilt = -0.07; squash = Vector2(0.95,1.05)
		&"double_jump": source = &"jump"; tilt = sin(t*15)*0.23; squash = Vector2(0.90,1.10)
		&"fall": tilt = sin(t*7)*0.06
		&"land": source = &"idle"; squash = Vector2(1.12,0.84); bob = 2
		&"hurt": source = &"fall"; tilt = -0.22
		&"celebrate": tilt = sin(t*7)*0.09; bob = -absf(sin(t*6))*13
	var tex: Texture2D = poses.get(source,poses[&"idle"])
	var using_gait := source==&"walk" or source==&"run"
	var dimensions := tex.get_size()
	if using_gait:
		tex=gaits; dimensions=Vector2(160,210)
		sprite.region_rect=Rect2(float(int(t*(18 if source==&"run" else 12))%8)*160,210 if source==&"run" else 0,160,210)
	sprite.region_enabled=using_gait
	var goal_height := (77.0 if source == &"fall" else 95.0) * base_scale
	if crawls and using_gait:
		# The image occupies the lower 130 pixels of the shared 210 px gait cell.
		# Keep movement physics and foot anchoring identical to the other heroes.
		goal_height=86.0*base_scale; tilt*=0.42; bob*=0.48
	sprite.texture = tex
	sprite.offset = Vector2(-dimensions.x*0.5,-dimensions.y)
	sprite.position.y = bob * base_scale
	sprite.rotation = tilt * facing
	sprite.scale = Vector2(facing,1.0) * squash * goal_height / dimensions.y
	sprite.modulate = Color(1,0.82,0.82,0.45 + (sin(t*48)+1)*0.27) if pose == &"hurt" else Color.WHITE
