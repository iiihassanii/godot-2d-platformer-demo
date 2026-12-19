extends Node

func _ready() -> void:
	var args:=OS.get_cmdline_user_args()
	var id:=StringName(args[0]); var out:=args[1]
	var level:=preload("res://scenes/levels/forest.tscn").instantiate() as AdventureForest
	level.map_id=id; add_child(level)
	var layout:=CampaignMaps.layout(id)
	await get_tree().create_timer(0.4).timeout
	for i in [0,4,6,8]:
		var r: Rect2=layout.stone[i]
		level.player.position=Vector2(r.get_center().x,r.position.y-4)
		level.player.velocity=Vector2.ZERO
		level.cam.reset_smoothing()
		await get_tree().create_timer(0.27).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(out.path_join("%s-%d.png" % [id,i]))
	level.queue_free(); await get_tree().process_frame
	get_tree().quit()
