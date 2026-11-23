extends CanvasLayer

@onready var retry_button = $CenterContainer/VBoxContainer/RetryButton
@onready var exit_button = $CenterContainer/VBoxContainer/ExitButton

func _ready():
	visible = false
	retry_button.pressed.connect(_on_retry_pressed)
	exit_button.pressed.connect(_on_exit_pressed)

func show_game_over():
	visible = true
	get_tree().paused = true

func _on_retry_pressed():
	get_tree().paused = false
	get_tree().reload_current_scene()

func _on_exit_pressed():
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/select_level.tscn")
