class_name Sfx

static func play(tree: SceneTree, stream: AudioStream, volume_db: float = 0.0) -> void:
	if stream == null:
		return

	var player := AudioStreamPlayer.new()
	player.stream = stream
	player.volume_db = volume_db
	tree.current_scene.add_child(player)
	player.finished.connect(player.queue_free)
	player.play()
