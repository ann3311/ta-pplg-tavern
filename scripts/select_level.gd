extends Control

@onready var easy = $Easy
@onready var medium = $Medium
@onready var hard = $Hard
@onready var popup = $"Pop Up"
@onready var next_button = $"Pop Up/SynopsisPage/NextButton"

# Satu tween per kartu, supaya hover antar kartu tidak saling mematikan
var tweens: Dictionary = {}

func _ready():
	for kartu in [easy, medium, hard]:
		kartu.pivot_offset = kartu.size / 2

	easy.mouse_entered.connect(_on_hover.bind(easy, 1))
	easy.mouse_exited.connect(_on_exit.bind(easy, 1))

	medium.mouse_entered.connect(_on_hover.bind(medium, 2))
	medium.mouse_exited.connect(_on_exit.bind(medium, 2))

	hard.mouse_entered.connect(_on_hover.bind(hard, 3))
	hard.mouse_exited.connect(_on_exit.bind(hard, 3))

	_atur_kartu(medium, 2)
	_atur_kartu(hard, 3)


func _atur_kartu(kartu: TextureRect, nomor: int) -> void:
	if Global.is_terbuka(nomor):
		kartu.modulate = Color.WHITE
	else:
		kartu.modulate = Color(0.4, 0.4, 0.4, 1.0)  # abu-abu gelap


func animate_card(kartu: Control, target_scale: Vector2, target_color: Color) -> void:
	if tweens.has(kartu) and tweens[kartu].is_running():
		tweens[kartu].kill()

	var t := create_tween()
	t.set_parallel(true)
	t.set_trans(Tween.TRANS_SINE)
	t.set_ease(Tween.EASE_OUT)
	t.tween_property(kartu, "scale", target_scale, 0.2)
	t.tween_property(kartu, "modulate", target_color, 0.2)
	tweens[kartu] = t


func _on_hover(kartu: Control, nomor: int) -> void:
	if not Global.is_terbuka(nomor):
		return  # kartu terkunci: tidak ada efek hover
	animate_card(kartu, Vector2(1.06, 1.06), Color(1.0, 0.85, 0.65))


func _on_exit(kartu: Control, nomor: int) -> void:
	if not Global.is_terbuka(nomor):
		return
	animate_card(kartu, Vector2(1.0, 1.0), Color.WHITE)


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

func _on_medium_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if Global.is_terbuka(2):
			get_tree().change_scene_to_file("res://scenes/level_2.tscn")

func _on_hard_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if Global.is_terbuka(3):
			get_tree().change_scene_to_file("res://scenes/level_3.tscn")
