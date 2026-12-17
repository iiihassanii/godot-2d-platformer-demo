extends Node

var app: Node
var fails := 0

func check(ok: bool, subject: String) -> void:
	print("PASS  " if ok else "FAIL  ", subject)
	if not ok: fails += 1

func click(button_name: String) -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	var b := app.ui.find_child(button_name,true,false) as Button
	check(is_instance_valid(b),"visible button exists: " + button_name)
	if not is_instance_valid(b): return
	check(get_viewport().get_visible_rect().encloses(b.get_global_rect()),"button rect is completely inside the landscape viewport: " + button_name)
	var at := b.get_global_rect().get_center()
	var pointer := InputEventMouseMotion.new(); pointer.position = at
	get_viewport().push_input(pointer,true)
	for state: bool in [true,false]:
		var m := InputEventMouseButton.new(); m.button_index = MOUSE_BUTTON_LEFT; m.position = at; m.pressed = state
		get_viewport().push_input(m,true)
	await get_tree().process_frame

func check_legacy_progress() -> void:
	check(Progress.data.total_coins==42 and Progress.data.unlocked_world==2 and Progress.data.completed.get("lantern_trail",false),"v1 coins and completion preserved, next world unlocked")
	check(Progress.data.stars.get("lantern_trail",[])==["fern","hollow"] and Progress.data.unlocked_items.has("lantern_charm"),"existing stars and unlock IDs preserved")
	for hero: HeroProfile in HeroRoster.PROFILES:
		check(Progress.data.unlocked_items.has(String(hero.character_id)),"%s available"%hero.display_name)
	check(not Progress.data.music and Progress.data.sfx,"existing audio settings preserved")

func verify_spawn(hero: HeroProfile) -> void:
	check(app.page==&"game" and is_instance_valid(app.active),"start button enters gameplay")
	if not is_instance_valid(app.active): return
	var player: AdventurePlayer=app.active.player
	check(player.profile==hero and player.puppet.scene_file_path==hero.puppet_scene.resource_path,"actual player uses %s's profile and puppet"%hero.display_name)
	check(player.puppet.poses[&"idle"]==hero.portrait,"actual player uses %s's art"%hero.display_name)
	player.mobile_axis=1
	for frame in range(22): await get_tree().physics_frame
	check(player.position.x>200 and player.puppet.pose==&"run" and player.puppet.sprite.texture==player.puppet.gaits,"%s moves with the matching run sheet"%hero.display_name)

func _ready() -> void:
	process_mode=Node.PROCESS_MODE_ALWAYS
	var args:=OS.get_cmdline_user_args()
	var mode: String=args[0] if args.size()>0 else "all"
	var expected:=HeroRoster.find_profile(StringName(args[1])) if args.size()>1 else HeroRoster.TALEEN
	var reopen:=mode=="reopen"
	if not reopen:
		var f:=FileAccess.open(Progress.SAVE,FileAccess.WRITE)
		f.store_string(JSON.stringify({"version":1,"unlocked_world":1,"completed":{"lantern_trail":true},"stars":{"lantern_trail":["fern","hollow"]},"total_coins":42,"unlocked_items":["toota","heart_sweater","lantern_charm"],"music":false,"sfx":true}))
		f.close(); Progress.data=Progress.read_save()
	check_legacy_progress()
	check(Progress.selected_hero()==(expected if reopen else HeroRoster.TALEEN),"%s restored at real process launch"%expected.display_name if reopen else "legacy save defaults to Taleen")
	app=load("res://scenes/main/game.tscn").instantiate(); add_child(app)
	await get_tree().create_timer(1.1).timeout
	if reopen:
		await click("Play"); await click("ForestWorld"); await click("StartLevel")
		await verify_spawn(expected)
	else:
		var roster: Array[HeroProfile]=HeroRoster.PROFILES if mode=="all" else [expected]
		for hero: HeroProfile in roster:
			await click("ChooseCharacter")
			check(app.page==&"character","home button opens character page")
			var target:=floori(float(HeroRoster.PROFILES.find(hero))/app.roster_capacity())
			var delta: int=target-app.roster_page
			for page_index in range(absi(delta)):
				await click("NextCharacters" if delta>0 else "PreviousCharacters")
			await click(hero.display_name+"Choice")
			check(Progress.selected_hero()==hero and Progress.read_save().selected_character==String(hero.character_id),"%s saved to disk"%hero.display_name)
			await click("ContinueFromCharacters"); await click("ForestWorld"); await click("StartLevel")
			await verify_spawn(hero)
			app._home()
	check_legacy_progress()
	app._home(); Soundscape.silence(); await get_tree().create_timer(0.45,true).timeout
	get_tree().quit(fails)
