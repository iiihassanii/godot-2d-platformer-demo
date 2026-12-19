extends Node

func _ready() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps=0
	var args := OS.get_cmdline_user_args()
	var supported:= {"cave": AdventureMaps.CAVE, "sky": AdventureMaps.SKY, "coral": AdventureMaps.CORAL, "candy": AdventureMaps.CANDY, "castle": AdventureMaps.CASTLE}
	if args.is_empty() or not supported.has(args[0]):
		push_error("Pass cave, sky, coral, candy or castle after --; optionally add a screenshot file path.")
		get_tree().quit(2)
		return
	var id: StringName = supported[args[0]]
	var level := preload("res://scenes/levels/forest.tscn").instantiate() as AdventureForest
	level.map_id=id
	add_child(level)
	var points: Array = AdventureMaps.layout(id).stone
	var samples := PackedFloat64Array()
	var draws := PackedFloat64Array()
	for p: Rect2 in points:
		level.player.position=Vector2(p.get_center().x,p.position.y-4)
		level.player.velocity=Vector2.ZERO
		level.cam.reset_smoothing()
		for i in range(25): await RenderingServer.frame_post_draw
		var previous := Time.get_ticks_usec()
		for i in range(110):
			await RenderingServer.frame_post_draw
			var now := Time.get_ticks_usec()
			samples.append((now-previous)/1000.0)
			previous=now
			draws.append(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
		if p==points[1] and args.size()>1:
			get_viewport().get_texture().get_image().save_png(args[1])
	samples.sort()
	draws.sort()
	print("PERF %s frames=%d ms_p50=%.2f ms_p95=%.2f ms_p99=%.2f draws_p50=%.0f draws_p95=%.0f" % [id,samples.size(),q(samples,0.50),q(samples,0.95),q(samples,0.99),q(draws,0.5),q(draws,0.95)])
	level.queue_free()
	await get_tree().process_frame
	get_tree().quit()

func q(samples: PackedFloat64Array, quantile: float) -> float:
	return samples[int((samples.size()-1)*quantile)]
