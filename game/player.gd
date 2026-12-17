class_name AdventurePlayer
extends CharacterBody2D

signal jumped(in_air: bool)
signal landed
@export var profile: HeroProfile = preload("res://resources/characters/toota.tres")
var puppet: StoryPuppet
var coyote := 0.0
var buffer := 0.0
var remaining := 0
var air_started := false
var land_time := 0.0
var hurt_time := 0.0
var celebrating := false
var mobile_axis := 0.0
var previous_foot_y := 0.0
var step_velocity_y := 0.0

func _ready() -> void:
	previous_foot_y=global_position.y
	puppet = profile.puppet_scene.instantiate() as StoryPuppet
	add_child(puppet)

func push_jump() -> void:
	buffer = 0.13

func return_to(at: Vector2) -> void:
	global_position = at
	previous_foot_y=at.y; step_velocity_y=0
	velocity = Vector2.ZERO
	coyote = 0; buffer = 0; hurt_time = 0.38
	air_started = false; remaining = 0

func bounce_from_monster() -> void:
	velocity.y=-392.0
	coyote=0; buffer=0; remaining=profile.air_jumps; land_time=0

func clear_touch() -> void:
	mobile_axis = 0
	buffer = 0

func _physics_process(dt: float) -> void:
	if celebrating:
		puppet.pose = &"celebrate"
		return
	if Input.is_physical_key_pressed(KEY_SPACE) or Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP):
		if not was_jump_held: push_jump()
		was_jump_held = true
	else: was_jump_held = false
	var left := Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT)
	var right := Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT)
	var axis := clampf(float(int(right) - int(left)) + mobile_axis,-1,1)
	if axis != 0: puppet.facing = axis
	velocity.x = move_toward(velocity.x, axis * profile.move_speed, (2050.0 if axis else 2800.0) * dt)
	var grounded := is_on_floor()
	if grounded:
		remaining = profile.air_jumps; coyote = 0.105; air_started = false
	else:
		velocity.y = minf(875,velocity.y+1380*dt); coyote = maxf(0,coyote-dt)
	if buffer > 0 and (coyote > 0 or remaining > 0):
		var extra := coyote <= 0
		if extra: remaining -= 1
		velocity.y = -profile.jump_speed*(0.88 if extra else 1.0)
		coyote = 0; buffer = 0; air_started = extra
		jumped.emit(extra)
	else: buffer = maxf(0,buffer-dt)
	previous_foot_y=global_position.y; step_velocity_y=velocity.y
	move_and_slide()
	if not grounded and is_on_floor():
		land_time = 0.11; landed.emit()
	land_time = maxf(0,land_time-dt); hurt_time = maxf(0,hurt_time-dt)
	if hurt_time > 0: puppet.pose = &"hurt"
	elif land_time > 0: puppet.pose = &"land"
	elif not is_on_floor(): puppet.pose = (&"double_jump" if air_started else &"jump") if velocity.y < 0 else &"fall"
	elif absf(velocity.x) > 220: puppet.pose = &"run"
	elif absf(velocity.x) > 5: puppet.pose = &"walk"
	else: puppet.pose = &"idle"

var was_jump_held := false
