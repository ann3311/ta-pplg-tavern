extends CanvasLayer

@onready var retry_button = $CenterContainer/VBoxContainer/RetryButton
@onready var exit_button = $CenterContainer/VBoxContainer/ExitButton

func _ready():
	visible = false
	retry_button.pressed.connect(_on_retry_pressed)
	exit_button.pressed.connect(_on_exit_pressed)

func show_game_over():
	print("SHOW GAME OVER | paused sebelum:", get_tree().paused)
	visible = true
	get_tree().paused = true
	print("SHOW GAME OVER | paused sesudah:", get_tree().paused)

func _on_retry_pressed():
	print("retry diklik")
	get_tree().paused = false
	get_tree().reload_current_scene()

func _on_exit_pressed():
	print("exit di klik")
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/select_level.tscn")
