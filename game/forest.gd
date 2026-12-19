class_name AdventureForest
extends Node2D

signal counts_changed(coins: int, stars: int, crystals: int, has_key: bool)
signal notice(text: String)
signal completed(result: Dictionary)
signal sound(cue: StringName)
@export var map_id: StringName=AdventureMaps.FOREST
@onready var player: AdventurePlayer = $Player
var terrain: ForestTerrain
var cam: Camera2D
var checkpoint := Vector2(157,465)
var coins := 0
var stars: Array[StringName] = []
var crystals := 0
var has_key := false
var complete := false
var fall_y:=685.0
var door: StaticBody2D
var portal: ForestWaypoint
const CRYSTALS_NEEDED := 3

func _ready() -> void:
	var is_forest:=map_id==AdventureMaps.FOREST
	var layout:=AdventureMaps.layout(map_id)
	fall_y=float(layout.get("fall_y",685.0))
	if is_forest: terrain=ForestTerrain.new()
	else:
		if AdventureMaps.GEOMETRY.has(map_id):
			var biome:=AdventureBiome.new(); biome.map_id=map_id; terrain=biome
		else:
			var campaign:=CampaignTerrain.new(); campaign.map_id=map_id; terrain=campaign
		checkpoint=layout.spawn
		player.position=checkpoint
	terrain.name="Terrain"; add_child(terrain); move_child(terrain,0)
	cam=Camera2D.new(); cam.position_smoothing_enabled=true; cam.position_smoothing_speed=6
	cam.limit_left=0; cam.limit_right=5240 if is_forest else int(layout.bounds); cam.limit_bottom=650; cam.limit_top=-145
	cam.position=Vector2(115,-102); player.add_child(cam); cam.make_current(); terrain.camera=cam
	player.jumped.connect(func(_air: bool): sound.emit(&"jump"))
	if is_forest: _forest_layout()
	else: _biome_layout(layout)

func _forest_layout() -> void:
	var idx := 0
	for p: Vector2 in [Vector2(240,438),Vector2(322,348),Vector2(462,427),Vector2(553,403),Vector2(654,441),Vector2(736,442),Vector2(1000,434),Vector2(1087,394),Vector2(1180,421),Vector2(1370,425),Vector2(1510,255),Vector2(1790,294),Vector2(1915,395),Vector2(2025,430),Vector2(2180,328),Vector2(2260,325),Vector2(2485,393),Vector2(2650,410),Vector2(2823,308),Vector2(3024,252),Vector2(3170,339),Vector2(3305,445),Vector2(3500,338),Vector2(3680,274),Vector2(3848,391),Vector2(4140,311),Vector2(4315,233),Vector2(4510,308),Vector2(4700,411),Vector2(4870,296)]:
		_add_token(&"coin",StringName("c%d"%idx),p); idx+=1
	_add_token(&"star",&"fern",Vector2(880,326)); _add_token(&"star",&"hollow",Vector2(3055,409)); _add_token(&"star",&"canopy",Vector2(4320,229))
	_add_token(&"crystal",&"rose",Vector2(1304,304)); _add_token(&"crystal",&"mist",Vector2(2353,251)); _add_token(&"crystal",&"moon",Vector2(3671,270))
	_add_token(&"key",&"gate_key",Vector2(4068,302))
	_waypoint(&"checkpoint",Vector2(1197,465)); _waypoint(&"checkpoint",Vector2(2672,453)); _waypoint(&"checkpoint",Vector2(4005,482))
	portal = _waypoint(&"exit",Vector2(5070,458))
	for p: Vector2 in [Vector2(954,485),Vector2(2300,482),Vector2(3440,493),Vector2(4410,482)]:
		_monster(p,&"moss")
	door=terrain.add_collider(Rect2(4532,291,26,191),false)
	door.draw.connect(_door_draw)

func _biome_layout(layout: Dictionary) -> void:
	var coin_positions: Array=layout.get("coins",[])
	if layout.has("coin_pattern"):
		for i in range(layout.stone.size()):
			var r: Rect2=layout.stone[i]
			var count: int=layout.coin_pattern[i]
			for j in range(count):
				coin_positions.append(Vector2(r.position.x+lerpf(47.0,r.size.x-47.0,float(j+1)/(count+1)),r.position.y-40))
	for kind: String in ["coin","star","crystal"]:
		var index:=0
		for point: Vector2 in (coin_positions if kind=="coin" else layout[kind+"s"]):
			_add_token(StringName(kind),StringName("%s_%d"%[kind,index+1]),point); index+=1
	_add_token(&"key",&"gate_key",layout.key)
	for point: Vector2 in layout.checks: _waypoint(&"checkpoint",point)
	portal=_waypoint(&"exit",layout.exit)
	if layout.has("monsters"):
		for enemy: Dictionary in layout.monsters: _monster(enemy.at,enemy.kind,enemy.range)
	else: _monster(layout.enemy,&"glow" if map_id==AdventureMaps.CAVE else &"cloud",26.0)
	door=terrain.add_collider(layout.gate,false)
	door.draw.connect(_door_draw)

func _monster(at: Vector2, style: StringName, radius:=60.0) -> void:
	var enemy:=Mossling.new(); enemy.position=at; enemy.variant=style; enemy.range_x=radius
	add_child(enemy)
	enemy.startled.connect(_respawn)
	enemy.defeated.connect(func(): sound.emit(&"checkpoint"))

func _door_draw() -> void:
	var size: Vector2=(door.get_child(0) as CollisionShape2D).shape.size
	door.draw_style_box(ForestTerrain.surface(Color("5f4676"),Color("b294ba"),7),Rect2(-size*0.5,size))
	for y in range(-77,83,23): door.draw_circle(Vector2(0,y),2.7,Color("efce96"),true,-1,true)
	door.draw_circle(Vector2.ZERO,8,Color("c6e7a4"),false,2,true)

func _add_token(kind: StringName,id: StringName,p: Vector2) -> void:
	var token:=ForestToken.new(); token.kind=kind; token.token_id=id; token.position=p; add_child(token); token.picked.connect(_on_token)

func _waypoint(kind: StringName,p: Vector2) -> ForestWaypoint:
	var marker:=ForestWaypoint.new(); marker.kind=kind; marker.position=p; add_child(marker); marker.visited.connect(_on_waypoint); return marker

func _on_token(kind: StringName,id: StringName,_p: Vector2) -> void:
	match kind:
		&"coin": coins+=1; sound.emit(&"coin")
		&"star":
			if not stars.has(id): stars.append(id)
			sound.emit(&"crystal")
			if id==&"hollow": notice.emit("Secret found: Moonleaf Hollow")
		&"crystal": crystals+=1; sound.emit(&"crystal"); notice.emit("Crystal found  ·  %d / %d"%[crystals,CRYSTALS_NEEDED])
		&"key":
			has_key=true; sound.emit(&"crystal"); notice.emit("Gate key found. The old door has opened.")
			door.call_deferred("queue_free")
	counts_changed.emit(coins,stars.size(),crystals,has_key)
	portal.lit=crystals>=CRYSTALS_NEEDED and has_key

func _on_waypoint(marker: ForestWaypoint) -> void:
	if marker.kind==&"checkpoint":
		if checkpoint != marker.position+Vector2(25,-9):
			checkpoint=marker.position+Vector2(25,-9); marker.lit=true; sound.emit(&"checkpoint"); notice.emit("Lantern lit  ·  Checkpoint")
		return
	if complete: return
	if not has_key or crystals < CRYSTALS_NEEDED:
		notice.emit("To open the portal, find the gate key and all three crystals."); return
	complete=true; player.celebrating=true; sound.emit(&"complete")
	completed.emit({"coins":coins,"stars":stars.duplicate(),"crystals":crystals,"level_id":String(map_id)})

func _respawn() -> void:
	if complete: return
	player.call_deferred("return_to",checkpoint); sound.emit(&"hurt"); notice.emit("Back to your lantern. Your treasures are safe!")

func _physics_process(_dt: float) -> void:
	if player.position.y>fall_y: _respawn()
