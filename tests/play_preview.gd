extends Node

func _ready() -> void:
	var app:=load("res://scenes/main/game.tscn").instantiate() as Node
	add_child(app)
	app._start_game()
