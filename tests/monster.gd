extends Node

var failures:=0
var side_hits:=0
var stomp_hits:=0
var bounce:=0.0

func check(ok: bool, text: String) -> void:
	print("PASS " if ok else "FAIL ",text)
	if not ok: failures+=1

func frames(n: int) -> void:
	for i in range(n): await get_tree().physics_frame

func _ready() -> void:
	for id: StringName in AdventureMaps.IDS:
		var level:=load("res://scenes/levels/forest.tscn").instantiate() as AdventureForest
		level.map_id=id; add_child(level)
		var monster: Mossling
		for node: Node in level.get_children():
			if node is Mossling: monster=node; break
		check(is_instance_valid(monster),"monster exists in %s"%id)
		if not is_instance_valid(monster): level.queue_free(); continue
		var variant:=monster.variant; var p:=level.player
		if variant==&"moss": monster.origin.x+=18.0 # clear part of its existing patrol, beyond the upper ledge
		monster.range_x=0.0; monster.position=monster.origin
		side_hits=0; stomp_hits=0; bounce=0
		monster.startled.connect(func(): side_hits+=1)
		monster.defeated.connect(func(): stomp_hits+=1; bounce=p.velocity.y)
		var enemy_at:=monster.origin
		p.return_to(enemy_at+Vector2(-56,-1)); p.mobile_axis=1
		await frames(16); p.mobile_axis=0; await frames(5)
		check(side_hits==1 and stomp_hits==0 and is_instance_valid(monster) and absf(p.position.x-level.checkpoint.x)<28,"%s: side contact respawns player and does not defeat monster"%variant)
		p.return_to(enemy_at+Vector2(0,-118)); p.mobile_axis=0
		await frames(32)
		check(stomp_hits==1 and side_hits==1 and bounce<0,"%s: downward contact defeats monster and bounces player"%variant)
		await frames(23)
		check(not is_instance_valid(monster),"%s disappears after the non-graphic burst, once"%variant)
		level.queue_free(); await get_tree().process_frame
	get_tree().quit(failures)
