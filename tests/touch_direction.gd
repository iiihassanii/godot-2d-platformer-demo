extends Node

var failed:=0
var app: Node
var pad: AdventureTouch
var player: AdventurePlayer

func check(ok: bool, detail: String) -> void:
	print("PASS  " if ok else "FAIL  ", detail)
	if not ok: failed+=1

func finger(i: int, point: Vector2, down: bool, cancel:=false) -> void:
	var e:=InputEventScreenTouch.new(); e.index=i; e.position=point; e.pressed=down; e.canceled=cancel
	get_viewport().push_input(e,true)

func drag(i: int, point: Vector2) -> void:
	var e:=InputEventScreenDrag.new(); e.index=i; e.position=point
	get_viewport().push_input(e,true)

func wait(n: int) -> void:
	for i in range(n): await get_tree().physics_frame

func _ready() -> void:
	process_mode=Node.PROCESS_MODE_ALWAYS
	Progress.data.music=false; Progress.data.sfx=false
	app=preload("res://scenes/main/game.tscn").instantiate(); add_child(app)
	app._start_game(); pad=app.touch; player=app.active.player
	await wait(18)
	var l:=pad.button_center(&"left"); var r:=pad.button_center(&"right"); var j:=pad.button_center(&"jump")
	if "capture" in OS.get_cmdline_user_args():
		finger(0,l,true); await wait(6); await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("/downloads/campaign-touch-left-pressed.png")
		finger(0,l,false)
		app._home(); Soundscape.silence(); await wait(3); get_tree().quit(); return
	finger(0,l,true); await wait(5)
	var left_speed:=player.velocity.x
	check(player.mobile_axis==-1 and left_speed<-100,"left press moves immediately through the real player input path")
	finger(0,l,false); await wait(9)
	finger(0,r,true); await wait(5)
	check(player.mobile_axis==1 and is_equal_approx(absf(left_speed),player.velocity.x),"left and right use equal acceleration")
	finger(1,l,true)
	check(player.mobile_axis==-1,"new left press takes effect even before lifting a held right finger")
	finger(1,l,false)
	check(player.mobile_axis==1,"releasing the newest finger restores the still-held direction")
	var center:=l.lerp(r,0.5)
	drag(0,center)
	check(player.mobile_axis==1,"sliding over the center keeps the previous direction without a dead zone")
	drag(0,center-Vector2(22,0))
	check(player.mobile_axis==-1,"slide far enough to the left switches direction without release")
	drag(0,Vector2(l.x-67,l.y-35))
	check(player.mobile_axis==-1,"left thumb drift beyond the drawn arrow does not stop movement")
	drag(0,Vector2(l.x,l.y-150))
	check(player.mobile_axis==0,"dragging far outside the pad stops movement")
	drag(0,l)
	check(player.mobile_axis==-1,"an owned finger can return to the pad")
	finger(0,l,false,true)
	check(player.mobile_axis==0,"a canceled Android-style touch clears direction")
	finger(2,Vector2(l.x-58,l.y-20),true)
	check(player.mobile_axis==-1,"larger left hit area starts moving without touching artwork")
	var jump_count:=[0]
	player.jumped.connect(func(_air: bool): jump_count[0]+=1)
	finger(3,j,true); await wait(5)
	check(player.mobile_axis==-1 and jump_count[0]==1,"separate jump finger works with left held")
	finger(3,j,false); finger(3,j,true); await wait(3)
	check(player.mobile_axis==-1 and jump_count[0]==2,"double jump still works with left held")
	app.show_page(&"pause")
	check(player.mobile_axis==0,"pausing clears held input")
	app.show_page(&"game"); pad=app.touch
	finger(2,l,false); finger(3,j,false)
	check(player.mobile_axis==0,"resuming ignores old held fingers")
	app._home(); Soundscape.silence(); await wait(3); get_tree().quit(failed)
