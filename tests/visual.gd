extends Node

var app: Node
var out := "/tmp"
var tag := "16x9"

func capture(label: String) -> void:
	await get_tree().create_timer(0.32,true).timeout
	await RenderingServer.frame_post_draw
	var path:=out.path_join("family-%s-%s.png"%[tag,label]); var err:=get_viewport().get_texture().get_image().save_png(path)
	print("IMAGE ",path," : ",err)

func _ready() -> void:
	process_mode=Node.PROCESS_MODE_ALWAYS
	var args:=OS.get_cmdline_user_args()
	if args.size()>0: out=args[0]
	if args.size()>1: tag=args[1]
	app=load("res://scenes/main/game.tscn").instantiate(); add_child(app)
	await get_tree().create_timer(1.06,true).timeout
	await capture("menu")
	app.show_page(&"character"); await capture("roster")
	for profile: HeroProfile in HeroRoster.PROFILES:
		app.show_page(&"character"); app._pick_character(profile)
		if profile==HeroRoster.PROFILES.back():
			app._turn_roster_page(floori(float(HeroRoster.PROFILES.find(profile))/app.roster_capacity())-app.roster_page)
			await capture("last-selected")
		app._start_game(); await capture(profile.display_name.to_lower()+"-forest")
		app._home()
	Progress.data.unlocked_world=3
	app.show_page(&"world"); await capture("world-map")
	for id: StringName in [AdventureMaps.CAVE,AdventureMaps.SKY]:
		app._pick_map(id)
		app._start_game(); await capture(String(id))
		app._home()
	app._home(); Soundscape.silence(); await get_tree().create_timer(0.35,true).timeout; get_tree().quit()
