extends Node

var app: Node
var level: AdventureForest
var player: AdventurePlayer
var failures:=0
var world: StringName
var layout: Dictionary

func check(ok: bool, label: String) -> bool:
	print("PASS  " if ok else "FAIL  ",label)
	if not ok: failures+=1
	return ok

func ticks(n: int) -> void:
	for i in range(n): await get_tree().physics_frame

func steer(at: float) -> void:
	var dx:=at-player.position.x
	player.mobile_axis=0.0 if absf(dx)<10.0 else signf(dx)

func ground(at: float, top: float, double:=false, initial:=false) -> bool:
	for i in range(164):
		steer(at)
		if initial and i==0: player.push_jump()
		if double and i==21: player.push_jump()
		await get_tree().physics_frame
		if level.complete or (i>5 and absf(at-player.position.x)<18 and absf(top-player.position.y)<18 and player.is_on_floor()):
			player.mobile_axis=0.0
			await ticks(7)
			return true
	player.mobile_axis=0.0
	return false

func arrive(at: Vector2, double:=false) -> bool:
	return await ground(at.x,at.y,double,true)

func cross(from: Rect2, dest: Rect2, forward: bool) -> bool:
	var launch:=from.end.x-24 if forward else from.position.x+24
	if not await ground(launch,from.position.y):
		return check(false,"launch at %s from %s"%[launch,player.position])
	var land:=landing_x(dest,forward)
	return check(await arrive(Vector2(land,dest.position.y),true),"cross to %s via real jump; actual %s"%[land,player.position])

func landing_x(rect: Rect2, forward: bool) -> float:
	for d in [43.0,69.0,99.0,129.0,159.0,189.0,29.0,25.0]:
		var x: float=rect.position.x+d if forward else rect.end.x-d
		var blocked:=false
		for ledge: Rect2 in layout.ledges:
			blocked=blocked or (ledge.position.y<rect.position.y and x>ledge.position.x-19 and x<ledge.end.x+19)
		for track: Dictionary in layout.lifts:
			blocked=blocked or absf(x-track.at.x)<track.width*0.5+absf(track.swing.x)+16
		if not blocked: return x
	return rect.get_center().x

func stop_test() -> void:
	app._home(); Soundscape.silence(); await ticks(3); get_tree().quit(failures)

func click(name_value: String) -> bool:
	await get_tree().process_frame
	await get_tree().process_frame
	var b:=app.ui.find_child(name_value,true,false) as Button
	if not check(is_instance_valid(b) and not b.disabled,"menu " + name_value): return false
	check(get_viewport().get_visible_rect().encloses(b.get_global_rect()),"menu button fits " + name_value)
	for state: bool in [true,false]:
		var event:=InputEventMouseButton.new(); event.button_index=MOUSE_BUTTON_LEFT; event.position=b.get_global_rect().get_center(); event.pressed=state
		get_viewport().push_input(event,true)
	await get_tree().process_frame
	return true

func collect_shelf(at: Vector2, previous_top: float) -> bool:
	if not await ground(at.x,previous_top): return check(false,"approach shelf %s on foot, actual %s"%[at,player.position])
	return check(await arrive(Vector2(at.x,at.y+40),true),"shelf reached at %s with double jump, actual %s"%[at,player.position])

func leave_shelf(at: float, top: float) -> bool:
	return check(await ground(at,top),"walk off shelf and land on main route at %s, actual %s"%[at,player.position])

func respawn_probe(pit: float) -> void:
	var before:=Vector3(level.coins,level.crystals,level.stars.size())
	var cp:=level.checkpoint
	for i in range(150):
		steer(pit)
		await get_tree().physics_frame
		if player.position.y>level.fall_y-5: break
	player.mobile_axis=0.0
	await ticks(15)
	check(player.position.distance_to(cp)<45,"pit respawns at latest lantern")
	check(level.coins>=before.x and level.crystals>=before.y and level.stars.size()>=before.z,"respawn retains collectibles")

func gate_probe() -> void:
	# Use the actual portal Area2D in isolated fixtures before running the real route.
	player.position=level.portal.position-Vector2(0,18)
	await ticks(8)
	check(not level.complete and is_instance_valid(level.door) and not level.portal.lit,"exit remains locked without objectives")
	player.position=layout.spawn; await ticks(11)
	level._on_token(&"key",&"probe",player.position)
	await ticks(3)
	check(not is_instance_valid(level.door),"key removes physical gate")
	player.position=level.portal.position-Vector2(0,18); await ticks(8)
	check(not level.complete and not level.portal.lit,"key alone cannot complete exit")
	app._start_game(); level=app.active; player=level.player; await ticks(17)

func _ready() -> void:
	process_mode=Node.PROCESS_MODE_ALWAYS
	var args:=OS.get_cmdline_user_args()
	if "reopen" in args:
		for id: StringName in AdventureMaps.IDS: check(Progress.data.completed.get(String(id),false),"separate process loaded completion for "+String(id))
		check(Progress.data.stars.lantern_trail==["fern"] and Progress.data.stars.moonstone_caverns==["star_1"],"legacy stars retained")
		check(Progress.selected_hero()==HeroRoster.MAJOUDI and not Progress.data.music and not Progress.data.sfx,"hero and preferences survive reopening")
		check(int(Progress.data.total_coins)>79 and Progress.data.unlocked_items.has("lantern_charm") and Progress.can_play(CampaignMaps.CASTLE),"coins, unlocks and world access survive reopening")
		get_tree().quit(failures)
		return
	var full:=not args.is_empty() and args[0]=="campaign"
	var first:=CampaignMaps.CORAL if full or args.is_empty() else StringName(args[0])
	var fixture:=Progress.defaults(); fixture.music=false; fixture.sfx=false; fixture.total_coins=79
	fixture.unlocked_items.append("lantern_charm"); fixture.stars={"lantern_trail":["fern"],"moonstone_caverns":["star_1"]}
	var position_in_order:=AdventureMaps.IDS.find(first)
	fixture.unlocked_world=position_in_order
	for i in range(position_in_order): fixture.completed[String(AdventureMaps.IDS[i])]=true
	Progress.data=fixture; Progress.persist(); Progress.data=Progress.read_save()
	check(Progress.can_play(first),"earlier v1 completion unlocks requested campaign world")
	check(Progress.select_hero(HeroRoster.MAJOUDI),"crawl hero selectable in existing v1 save")
	app=preload("res://scenes/main/game.tscn").instantiate(); add_child(app)
	await get_tree().create_timer(1.15,true).timeout
	if not await click("Play") or not await click("NextWorlds") or not await click(AdventureMaps.BUTTONS[first]):
		await stop_test(); return
	var run_order: Array=[CampaignMaps.CORAL,CampaignMaps.CANDY,CampaignMaps.CASTLE] if full else [first]
	for id: StringName in run_order:
		if not await play_world(id): await stop_test(); return
		if full and id!=CampaignMaps.CASTLE:
			await ticks(54)
			if not await click("NextWorld"): await stop_test(); return
	if full:
		await ticks(54)
		check(app.page==&"complete" and not is_instance_valid(app.ui.find_child("NextWorld",true,false)),"final celebration has no nonexistent seventh world")
		var headline:=app.ui.find_child("CompletionHeading",true,false) as Label
		check(is_instance_valid(headline) and headline.text=="Adventure complete!","Castle shows the campaign completion panel")
	await stop_test()

func play_world(id: StringName) -> bool:
	world=id; layout=CampaignMaps.layout(id)
	var next:=AdventureMaps.next(id)
	check(next==&"" or not Progress.can_play(next),"following world remains locked before "+String(id))
	if not await click("StartLevel"): return false
	level=app.active; player=level.player; await ticks(17)
	check(level.map_id==world and level.cam.limit_right==int(layout.bounds),"real stage launches with correct camera bounds")
	check(player.profile==HeroRoster.MAJOUDI and player.puppet.crawls,"level uses the new hero's crawling puppet")
	var movers:=level.terrain.find_children("*","AnimatableBody2D",false,false)
	check(movers.size()==layout.lifts.size(),"authored lifts are present")
	if not movers.is_empty():
		var lift:=movers[0] as CampaignLift
		var before:=lift.position
		await ticks(25)
		check(before.distance_to(lift.position)>4,"lift has predictable real movement")
		player.position=lift.position-Vector2(0,5); player.velocity=Vector2.ZERO
		await ticks(15)
		var x:=player.position.x
		await ticks(18)
		check(player.is_on_floor() and absf(x-player.position.x)>4,"one-way lift supports and carries the player")
		player.position=layout.spawn; player.velocity=Vector2.ZERO; await ticks(10)
	await gate_probe()
	if not await play_route(): return false
	check(level.complete and level.crystals==3 and level.has_key,"real-input route collected all required objectives and exited")
	check(level.stars.size()==3 and level.coins>=5,"route collected every optional star and sampled coins")
	check(level.cam.get_screen_center_position().x>float(layout.bounds)-1300.0,"camera followed to the final section")
	var saved:=Progress.read_save()
	check(saved.completed.get(String(world),false),"completion persisted to v1 save")
	check(next==&"" or Progress.can_play(next),"completion unlocks following world")
	return true

func play_route() -> bool:
	var path: Array=layout.stone
	var items: Array=layout.crystals+layout.stars+[layout.key]
	for i in range(path.size()):
		var platform: Rect2=path[i]
		if i>0 and not await cross(path[i-1],platform,true): return false
		if i==2:
			if not await cross(platform,path[i-1],false): return false
			if not await cross(path[i-1],platform,true): return false
		var targets: Array=[]
		for item: Vector2 in items:
			if item.x>platform.position.x+12 and item.x<platform.end.x-12: targets.append(item)
		targets.sort_custom(func(a: Vector2,b: Vector2) -> bool: return a.y>b.y)
		for item: Vector2 in targets:
			if absf(item.y+40-platform.position.y)<11:
				if not check(await ground(item.x,platform.position.y),"ground pickup at %s, actual %s"%[item,player.position]): return false
			else:
				if not await collect_shelf(item,platform.position.y): return false
				if not await leave_shelf(landing_x(platform,false),platform.position.y): return false
		if i==5:
			await ground(layout.checks[1].x,platform.position.y)
			var after: Rect2=path[i+1]
			await respawn_probe((platform.end.x+after.position.x)*0.5)
	if not await ground(layout.exit.x,layout.exit.y): return check(false,"reach exit, actual %s"%player.position)
	return true
