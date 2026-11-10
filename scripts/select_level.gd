extends Control

@onready var easy = $Easy
@onready var popup = $"Pop Up"
@onready var next_button = $"Pop Up/SynopsisPage/NextButton"

var hover_tween: Tween

func _ready():
	easy.pivot_offset = easy.size / 2

	easy.mouse_entered.connect(_on_easy_hover)
	easy.mouse_exited.connect(_on_easy_exit)


func animate_button(target_scale: Vector2, target_color: Color):
	if hover_tween and hover_tween.is_running():
		hover_tween.kill()

	hover_tween = create_tween()
	hover_tween.set_parallel(true)
	hover_tween.set_trans(Tween.TRANS_SINE)
	hover_tween.set_ease(Tween.EASE_OUT)

	hover_tween.tween_property(
		easy, "scale", target_scale, 0.2
	)

	hover_tween.tween_property(
		easy, "modulate", target_color, 0.2
	)


func _on_easy_hover():
	animate_button(
		Vector2(1.06, 1.06),
		Color(1.0, 0.85, 0.65)
	)


func _on_easy_exit():
	animate_button(
		Vector2(1.0, 1.0),
		Color.WHITE
	)


func _on_back_pressed():
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

func _on_easy_pressed():
	popup.show()

func _on_next_button_pressed():
	get_tree().change_scene_to_file("res://scenes/level_1.tscn")

func _on_easy_gui_input(event: InputEvent):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			popup.show()
