extends Node

var app: Node
var failures := 0
var level: AdventureForest
var p: AdventurePlayer
const TARGETS := {
	AdventureMaps.CAVE:[[511,85,0,0],[682,67,1,22],[1001,75,0,0],[1151,72,1,22],[1338,74,1,22],[1629,62,0,0],[1837,71,1,22],[1994,64,0,0],[2220,78,1,21],[2519,89,0,0],[2726,74,1,22],[3000,87,0,0]],
	AdventureMaps.SKY:[[457,75,0,0],[677,79,1,24],[750,37,0,0],[944,70,1,22],[1033,38,0,0],[1240,82,1,24],[1460,58,0,0],[1680,78,1,22],[1739,28,0,0],[1944,76,1,22],[2001,34,0,0],[2212,87,1,22],[2346,58,0,0],[2574,77,1,22],[2618,34,0,0],[2820,78,1,23],[3020,70,0,0]]
}

func check(ok: bool, desc: String) -> void:
	print("PASS  " if ok else "FAIL  ",desc)
	if not ok: failures+=1

func frames(n: int) -> void:
	for i in range(n): await get_tree().physics_frame

func click(name_value: String) -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	var b:=app.ui.find_child(name_value,true,false) as Button
	check(is_instance_valid(b) and not b.disabled,"navigation: "+name_value)
	if not is_instance_valid(b) or b.disabled: return
	var pos:=b.get_global_rect().get_center()
	for state: bool in [true,false]:
		var event:=InputEventMouseButton.new(); event.button_index=MOUSE_BUTTON_LEFT; event.position=pos; event.pressed=state
		get_viewport().push_input(event,true)
	await get_tree().process_frame

func step(target: Array) -> bool:
	var x: float=target[0]
	for i in range(target[1]):
		var dx:=x-p.position.x
		p.mobile_axis=signf(dx) if absf(dx)>16 else 0.0
		if (target[2]==1 and i==0) or (target[3]>0 and i==target[3]): p.push_jump()
		await get_tree().physics_frame
	p.mobile_axis=0
	await frames(23)
	var ok:=level.complete or (absf(x-p.position.x)<34 and p.is_on_floor())
	check(ok,"%s → %.0f, actual %s, floor %s, crystals %d, key %s"%[level.map_id,x,p.position,p.is_on_floor(),level.crystals,level.has_key])
	return ok

func play_level(id: StringName) -> bool:
	await click("StartLevel")
	level=app.active; p=level.player
	check(level.map_id==id and p.profile==HeroRoster.JOURI,"%s launches from menu with the chosen hero"%id)
	await frames(23)
	for target: Array in TARGETS[id]:
		if not await step(target): return false
	check(level.complete and level.crystals==3 and level.has_key,"%s completed from spawn with all objectives and without teleporting"%id)
	await get_tree().create_timer(1.0,true).timeout
	return level.complete

func _ready() -> void:
	process_mode=Node.PROCESS_MODE_ALWAYS
	var reopen: bool="reopen" in OS.get_cmdline_user_args()
	if reopen:
		check(Progress.data.completed.get(String(AdventureMaps.FOREST),false) and Progress.data.completed.get(String(AdventureMaps.CAVE),false) and Progress.data.completed.get(String(AdventureMaps.SKY),false),"all three map completions loaded in a new process")
		check(Progress.can_play(AdventureMaps.SKY) and Progress.selected_hero()==HeroRoster.JOURI,"world unlock and Jouri restored in a new process")
		check(Progress.data.stars.lantern_trail==["fern"] and Progress.data.stars.has(String(AdventureMaps.CAVE)) and Progress.data.stars.has(String(AdventureMaps.SKY)),"legacy forest star and independent new map records preserved")
		get_tree().quit(failures)
		return
	Progress.data=Progress.defaults(); Progress.data.music=false; Progress.data.sfx=false
	check(not Progress.can_play(AdventureMaps.CAVE) and not Progress.can_play(AdventureMaps.SKY),"new worlds locked on a fresh save")
	Progress.data.completed={String(AdventureMaps.FOREST):true}; Progress.data.stars={"lantern_trail":["fern"]}; Progress.data.total_coins=11
	Progress.persist(); Progress.data=Progress.read_save()
	check(Progress.can_play(AdventureMaps.CAVE) and not Progress.can_play(AdventureMaps.SKY),"legacy forest completion unlocks Moonstone but not Cloudtop")
	check(Progress.select_hero(HeroRoster.JOURI),"selected Jouri saves")
	app=load("res://scenes/main/game.tscn").instantiate(); add_child(app)
	await get_tree().create_timer(1.08,true).timeout
	await click("Play"); await get_tree().process_frame
	var sky_button:=app.ui.find_child("SkyWorld",true,false) as Button
	check(is_instance_valid(sky_button) and sky_button.disabled,"Cloudtop button is disabled before Moonstone completion")
	await click("CaveWorld")
	if not await play_level(AdventureMaps.CAVE): get_tree().quit(maxi(1,failures)); return
	var saved:=Progress.read_save()
	check(saved.completed.get(String(AdventureMaps.CAVE),false) and saved.unlocked_world==3,"Moonstone finish persists and opens Cloudtop")
	await click("NextWorld")
	if not await play_level(AdventureMaps.SKY): get_tree().quit(maxi(1,failures)); return
	await click("WorldMap")
	check(app.page==&"world" and Progress.can_play(AdventureMaps.FOREST),"finished Cloudtop returns to map and original forest is replayable")
	await click("ForestWorld"); await click("StartLevel")
	check(app.active.map_id==AdventureMaps.FOREST and app.active.player.profile==HeroRoster.JOURI,"original forest still opens from world map with chosen hero")
	app._home(); await get_tree().create_timer(0.35,true).timeout; get_tree().quit(failures)
