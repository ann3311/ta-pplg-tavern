extends Control

func _pindah(path: String) -> void:
	$SfxKlik.play()
	await get_tree().create_timer(0.25).timeout
	get_tree().change_scene_to_file(path)

func _on_story_button_pressed():
	_pindah("res://scenes/story.tscn")

func _on_about_button_pressed():
	_pindah("res://scenes/about.tscn")

func _on_play_button_pressed():
	_pindah("res://scenes/select_level.tscn")

func _on_exit_button_pressed():
	$SfxKlik.play()
	await get_tree().create_timer(0.25).timeout
	get_tree().quit()
