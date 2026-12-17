extends Node

var failed:=0
var app: Node
var level: AdventureForest
var p: AdventurePlayer
var moves: Array[bool]=[]
var finished: Dictionary

func _ready() -> void:
	process_mode=Node.PROCESS_MODE_ALWAYS
	call_deferred("run")

func check(condition: bool,desc: String) -> void:
	print(("PASS  " if condition else "FAIL  ")+desc)
	if not condition: failed+=1

func ticks(n: int) -> void:
	for i in range(n): await get_tree().physics_frame

func finger(index: int,at: Vector2,down: bool) -> void:
	var event := InputEventScreenTouch.new(); event.index=index; event.position=get_viewport().get_final_transform()*at; event.pressed=down
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func run() -> void:
	app=load("res://scenes/main/game.tscn").instantiate(); add_child(app)
	await get_tree().create_timer(0.8).timeout
	check(app.page==&"home","splash advances to home")
	app.show_page(&"character"); check(app.page==&"character","character page")
	app.show_page(&"world"); check(app.page==&"world","world page")
	app.show_page(&"level"); check(app.page==&"level","level page")
	app._start_game(); await ticks(20); level=app.active; p=level.player
	check(p.is_on_floor(),"player settles to start floor")
	p.jumped.connect(func(extra: bool): moves.append(extra))
	var t: AdventureTouch=app.touch
	finger(0,t.button_center(&"right"),true); finger(1,t.button_center(&"jump"),true); await ticks(11)
	check(p.mobile_axis==1 and p.velocity.x>100 and p.position.y<450,"simultaneous touch direction and jump")
	finger(1,t.button_center(&"jump"),false); finger(1,t.button_center(&"jump"),true); await ticks(5)
	check(moves==[false,true],"same jump button performs double jump")
	finger(0,t.button_center(&"right"),false); finger(1,t.button_center(&"jump"),false); await ticks(25)
	check(p.mobile_axis==0 and absf(p.velocity.x)<0.1,"touch release clears movement")
	app.show_page(&"pause"); var paused_p:=p.position; await ticks(7)
	check(get_tree().paused and p.position==paused_p,"pause freezes player")
	app._settings(&"pause"); check(get_tree().paused and app.page==&"settings","pause settings preserve freeze")
	app.show_page(&"game"); await ticks(40)
	p.position=Vector2(470,483); p.velocity=Vector2.ZERO; await ticks(7)
	p.mobile_axis=1; p.push_jump(); await ticks(40); p.mobile_axis=0; await ticks(16)
	check(p.position.x>610 and p.is_on_floor(),"crossed first gap with real physics and landed")
	var moving_before:=level.terrain.lift.position; await ticks(19)
	check(moving_before.distance_to(level.terrain.lift.position)>3,"moving platform changes position")
	p.position=Vector2(1197,463); p.velocity=Vector2.ZERO; await ticks(8)
	check(level.checkpoint.x>1200,"contact lights checkpoint")
	p.position.y=728; await ticks(12)
	check(absf(p.position.x-level.checkpoint.x)<2,"pit returns player to checkpoint")
	p.position=Vector2(5070,450); p.velocity=Vector2.ZERO; await ticks(10)
	check(not level.complete,"exit remains locked without treasures")
	var tokens: Array[ForestToken]=[]
	for n: Node in level.get_children():
		if n is ForestToken: tokens.append(n)
	for token: ForestToken in tokens:
		if not is_instance_valid(token) or token.taken: continue
		var at:=token.position
		p.position=at+Vector2(0,24); p.velocity=Vector2.ZERO
		await ticks(4)
	check(level.coins==30 and level.stars.size()==3 and level.crystals==3 and level.has_key,"all 30 coins, three stars, three crystals and key collected through collision")
	check(not is_instance_valid(level.door),"key removes physical gate")
	level.completed.connect(func(r: Dictionary): finished=r)
	p.position=Vector2(5070,450); p.velocity=Vector2.ZERO; await ticks(15)
	check(level.complete and finished.get("crystals",0)==3,"portal completes and emits results")
	await get_tree().create_timer(0.8,true).timeout
	check(app.page==&"complete","completion screen appears")
	app._toggle_music(); app._toggle_sfx()
	var saved:=Progress.read_save()
	check(saved.completed.has("lantern_trail") and saved.stars.lantern_trail.size()==3 and int(saved.total_coins)>=30 and saved.unlocked_items.has("lantern_charm"),"progress round trips through actual disk save")
	check(saved.music==app.music_on and saved.sfx==app.sfx_on,"audio toggles round trip through disk save")
	app._home(); await ticks(3)
	Soundscape.silence()
	await get_tree().create_timer(0.5,true).timeout
	get_tree().quit(failed)
