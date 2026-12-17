extends Node
# Events autoload


signal fruit_collected

signal transition_finished

signal room_changed(room_position: Vector2)

signal sound_button_pressed

# Adventure-wide story and presentation events. Level-specific data stays on the level.
signal trail_restored
