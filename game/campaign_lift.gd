class_name CampaignLift
extends AnimatableBody2D

var track: Dictionary
var phase := 0.0

func _ready() -> void:
	phase=track.get("phase",0.0)
	var width: float=track.width
	var collision:=CollisionShape2D.new()
	var box:=RectangleShape2D.new(); box.size=Vector2(width,20)
	collision.shape=box; collision.position.y=10
	collision.one_way_collision=true
	add_child(collision)
	position=_point()

func _physics_process(dt: float) -> void:
	phase=fposmod(phase+dt/float(track.period),1.0)
	position=_point()

func _point() -> Vector2:
	var swing: Vector2=track.swing
	return track.at+Vector2(sin(phase*TAU)*swing.x,cos(phase*TAU)*swing.y)
