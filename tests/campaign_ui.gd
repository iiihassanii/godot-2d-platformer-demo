extends Node

var failures:=0
func _ready() -> void:
	var args:=OS.get_cmdline_user_args(); var out:=args[0]; var tag:=args[1]
	var app=preload("res://scenes/main/game.tscn").instantiate(); add_child(app)
	await get_tree().create_timer(1.1).timeout
	app.show_page(&"world"); await capture(out,tag+"-worlds-1"); assert_buttons_fit(app.ui)
	app._world_page(1); await capture(out,tag+"-worlds-2"); assert_buttons_fit(app.ui)
	app.show_page(&"character"); app._turn_roster_page(1); await capture(out,tag+"-roster"); assert_buttons_fit(app.ui)
	app._pick_character(HeroRoster.MAJOUDI); app._pick_map(AdventureMaps.FOREST); app._start_game()
	var player: AdventurePlayer=app.active.player
	await get_tree().create_timer(0.32).timeout
	player.mobile_axis=1
	await get_tree().create_timer(0.28).timeout
	if player.puppet.pose!=&"run" or not player.puppet.crawls or player.puppet.sprite.texture!=player.puppet.gaits:
		push_error("Crawl gait fixture did not enter running speed"); failures+=1
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join(tag+"-crawl.png"))
	app._home(); Soundscape.silence(); await get_tree().process_frame
	get_tree().quit(failures)

func assert_buttons_fit(root: Node) -> void:
	for b: Button in root.find_children("*","Button",true,false):
		if not get_viewport().get_visible_rect().encloses(b.get_global_rect()):
			push_error("Button outside viewport: " + b.text); failures+=1

func capture(out: String, stem: String) -> void:
	await get_tree().create_timer(0.32).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join(stem+".png"))
