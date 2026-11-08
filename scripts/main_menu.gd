extends Control

func _on_story_button_pressed():
	get_tree().change_scene_to_file("res://scenes/story.tscn")

func _on_about_button_pressed():
	get_tree().change_scene_to_file("res://scenes/about.tscn")
	
func _on_play_button_pressed():
	get_tree().change_scene_to_file("res://scenes/select_level.tscn")


func _on_exit_button_pressed():
	get_tree().quit()
