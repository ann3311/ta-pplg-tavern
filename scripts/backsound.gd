extends Node

var music := AudioStreamPlayer.new()
var last_scene: Node = null

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var stream = preload("res://assets/audio/In game.ogg")
	stream.loop = true # loop otomatis lewat kode, tidak perlu setting Import
	music.stream = stream
	music.volume_db = -8.0
	add_child(music)

func _process(_delta: float) -> void:
	var scene := get_tree().current_scene
	if scene != last_scene:
		last_scene = scene
		music.play() # play() selalu mulai dari detik 0
