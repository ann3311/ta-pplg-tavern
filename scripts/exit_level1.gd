
extends Area2D

@onready var exit_prompt: Label = $ExitPrompt

var player_near: bool = false

func _ready() -> void:
	setup_exit_prompt()
	exit_prompt.hide()

	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func setup_exit_prompt() -> void:
	exit_prompt.text = "F  EXIT"
	exit_prompt.size = Vector2(115, 32)

	exit_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	exit_prompt.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

	exit_prompt.add_theme_color_override(
		"font_color",
		Color("#F5D58A")
	)
	exit_prompt.add_theme_font_size_override("font_size", 14)

	var style := StyleBoxFlat.new()
	style.bg_color = Color("#211B24")
	style.border_color = Color("#C69B52")
	style.set_border_width_all(1)
	style.set_corner_radius_all(6)

	exit_prompt.add_theme_stylebox_override("normal", style)
	exit_prompt.mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(_delta: float) -> void:
	if player_near and Input.is_action_just_pressed("exit"):
		go_to_select_level()


func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		player_near = true
		exit_prompt.show()


func _on_body_exited(body: Node2D) -> void:
	if body.name == "Player":
		player_near = false
		exit_prompt.hide()


func go_to_select_level() -> void:
	get_tree().change_scene_to_file("res://scenes/select_level.tscn")
