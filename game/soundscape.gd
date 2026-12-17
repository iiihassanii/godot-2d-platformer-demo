extends Node

var loop_track: AudioStreamOggVorbis = load("res://audio/lanterns.ogg")
var cues: Dictionary={
	&"jump":load("res://audio/jump.wav"),&"coin":load("res://audio/coin.wav"),
	&"crystal":load("res://audio/crystal.wav"),&"checkpoint":load("res://audio/checkpoint.wav"),
	&"button":load("res://audio/button.wav"),&"complete":load("res://audio/complete.wav"),
	&"hurt":load("res://audio/hurt.wav")
}
var music: AudioStreamPlayer
var players: Array[AudioStreamPlayer] = []
var cursor:=0

func _ready() -> void:
	process_mode=Node.PROCESS_MODE_ALWAYS
	music=AudioStreamPlayer.new(); music.stream=loop_track; music.volume_db=-12; add_child(music); loop_track.loop=true
	for i in range(6):
		var p:=AudioStreamPlayer.new(); p.volume_db=-11; add_child(p); players.append(p)

func set_music(on: bool) -> void:
	if on and not music.playing: music.play()
	elif not on: music.stop()

func cue(name: StringName) -> void:
	if not bool(Progress.data.sfx) or not cues.has(name): return
	var p:=players[cursor]; cursor=(cursor+1)%players.size(); p.stream=cues[name]; p.play()

func silence() -> void:
	music.stop()
	for p in players: p.stop(); p.stream=null
