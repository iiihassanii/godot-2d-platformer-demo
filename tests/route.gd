extends Node

var level: AdventureForest
var p: AdventurePlayer
var failures:=0

func _ready() -> void:
	call_deferred("run")

func tick() -> void:
	await get_tree().physics_frame

func move_toward_x(x: float, duration: int, jump := false, air_at := 0) -> void:
	for i in range(duration):
		var dist:=x-p.position.x
		p.mobile_axis=signf(dist) if absf(dist)>16 else 0.0
		if (jump and i==0) or (air_at>0 and i==air_at): p.push_jump()
		await tick()
	p.mobile_axis=0

func step(x: float, move_frames: int, jump := false, air_at := 0) -> void:
	await move_toward_x(x,move_frames,jump,air_at)
	var ok := absf(x-p.position.x)<34 and p.is_on_floor()
	print(("PASS " if ok else "FAIL "),"target ",x," position ",p.position," floor ",p.is_on_floor())
	if not ok: failures+=1

func run() -> void:
	if "preview" in OS.get_cmdline_user_args():
		var app:=load("res://scenes/main/game.tscn").instantiate() as Node
		add_child(app); app._start_game(); level=app.active; p=level.player
		await get_tree().create_timer(0.80).timeout
	else:
		level=load("res://scenes/levels/forest.tscn").instantiate() as AdventureForest
		var chosen:=OS.get_cmdline_user_args()
		if not chosen.is_empty(): (level.get_node("Player") as AdventurePlayer).profile=HeroRoster.find_profile(StringName(chosen[0]))
		add_child(level); p=level.player
	for i in range(20): await tick()
	await step(468,68)
	await step(689,60,true)
	await step(849,40)
	await step(1168,86,true,22)
	await step(1307,35)
	await step(1307,90,true,21)
	await step(1648,76)
	await step(2001,97,true,22)
	await step(2179,68,true,22)
	await step(2354,65,true)
	await step(2425,32)
	await step(2670,87,true,21)
	await step(2855,50)
	await step(3068,50)
	await step(3338,85,true,21)
	await step(3471,88,true,21)
	await step(3670,68,true)
	await step(3739,36)
	await step(4020,90,true,22)
	await step(4068,80,true,22)
	await step(4265,64,true)
	await step(4500,80,true,20)
	await step(4687,76,true)
	await step(5070,96)
	if level.complete: print("PASS  Completed continuously from initial spawn, no teleport: ",level.coins," coins and ",level.crystals," crystals")
	else: print("FAIL  Did not finish continuous route: ",level.coins," coins and ",level.crystals," crystals; key=",level.has_key)
	if "preview" in OS.get_cmdline_user_args(): await get_tree().create_timer(1.25,true).timeout; Soundscape.silence(); await get_tree().create_timer(0.5,true).timeout
	get_tree().quit(failures if level.complete else maxi(1,failures))
