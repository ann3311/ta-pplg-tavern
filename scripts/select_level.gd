
extends Control

@onready var easy = $Easy
@onready var medium = $Medium
@onready var hard = $Hard

@onready var popup = $"Pop Up"
@onready var title_label: Label = $"Pop Up/TitleLabel"
@onready var synopsis_label: RichTextLabel = $"Pop Up/SynopsisPage/RichTextLabel"
@onready var sfx_back: AudioStreamPlayer2D = $SfxBack
@onready var sfx_select: AudioStreamPlayer2D = $SfxSelect
@onready var sfx_next: AudioStreamPlayer2D = $SfxNext

# Menyimpan level yang dipilih
var selected_level: int = 0

# Satu tween per kartu
var tweens: Dictionary = {}

const MATERI_POPUP := preload("res://scenes/materi_popup.tscn")

@onready var materi_button: TextureButton = $"Pop Up/MateriButton"
var materi_popup: MateriPopup = null


func _ready() -> void:
	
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

	materi_popup = MATERI_POPUP.instantiate()
	materi_popup.pause_saat_buka = false   # di menu tidak perlu pause
	add_child(materi_popup)

	materi_button.pressed.connect(_on_materi_button_pressed)

	# Popup disembunyikan saat awal
	popup.hide()


# =========================================
# LEVEL CARD
# =========================================

func _atur_kartu(kartu: TextureRect, nomor: int) -> void:
	if Global.is_terbuka(nomor):
		kartu.modulate = Color.WHITE
	else:
		kartu.modulate = Color(0.4, 0.4, 0.4, 1.0)


# =========================================
# HOVER ANIMATION
# =========================================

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
		return

	animate_card(
		kartu,
		Vector2(1.06, 1.06),
		Color(1.0, 0.85, 0.65)
	)


func _on_exit(kartu: Control, nomor: int) -> void:
	if not Global.is_terbuka(nomor):
		return

	animate_card(
		kartu,
		Vector2(1.0, 1.0),
		Color.WHITE
	)


# =========================================
# SYNOPSIS POPUP
# =========================================


func _tampilkan_synopsis(nomor: int) -> void:
	if sfx_select:
			sfx_select.play()
	selected_level = nomor

	match nomor:

		1:
			title_label.text = "The Broken Potion Machine"

			synopsis_label.text = (
				"Welcome to the Potion Bar!\n\n"
				+ "The potion machines have mysteriously "
				+ "stopped working. Your mission is to repair "
				+ "all four machines by solving basic arithmetic "
				+ "challenges.\n\n"
				+ "Complete each challenge to reactivate the "
				+ "potion machines and restore the bar!\n\n"
				+ "Difficulty: Easy\n"
				+ "Challenges: 4 Checkpoints: 4"
			)

		2:
			title_label.text = "The Merchant's Locked Vault"

			synopsis_label.text = (
				"Welcome to the Merchant Area!\n\n"
				+ "The merchant's transaction system has been "
				+ "corrupted, locking the vault and disrupting "
				+ "the tavern's economy. Your mission is to "
				+ "restore the system by solving challenges "
				+ "using comparison operators and Boolean values.\n\n"
				+ "Compare values, determine true or false "
				+ "results, and repair the transaction system!\n\n"
				+ "Difficulty: Medium\n"
				+ "Challenges: 4 Checkpoints: 4"
			)

		3:
			title_label.text = "The Core System Chamber"

			synopsis_label.text = (
				"Welcome to the Core Chamber!\n\n"
				+ "The Core System is still corrupted, and its "
				+ "main code must be repaired. Your mission is "
				+ "to restore the tavern by solving challenges "
				+ "that combine arithmetic, comparison, and "
				+ "Boolean operators.\n\n"
				+ "Analyze code expressions, determine their "
				+ "results, and fix logical errors to reactivate "
				+ "the Core System!\n\n"
				+ "Difficulty: Hard\n"
				+ "Challenges: 4 Checkpoints: 4"
			)

		_:
			return

	popup.show()



# =========================================
# LEVEL SELECTION
# =========================================

func _on_easy_pressed() -> void:
	_tampilkan_synopsis(1)


func _on_easy_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			_tampilkan_synopsis(1)


func _on_medium_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			if Global.is_terbuka(2):
				_tampilkan_synopsis(2)


func _on_hard_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			if Global.is_terbuka(3):
				_tampilkan_synopsis(3)


# =========================================
# NEXT BUTTON
# =========================================

func _on_next_button_pressed() -> void:
	

	var scene_path: String = ""

	match selected_level:
		1:
			scene_path = "res://scenes/level_1.tscn"

		2:
			scene_path = "res://scenes/level_2.tscn"

		3:
			scene_path = "res://scenes/level_3.tscn"

	if scene_path.is_empty():
		return
	
	if sfx_next:
		sfx_next.play()
	await get_tree().create_timer(0.25).timeout
	
	get_tree().change_scene_to_file(scene_path)

# =========================================
# BACK BUTTON
# =========================================
func _play(nama_node: String) -> void:
	var sfx = get_node_or_null(nama_node)
	if sfx:
		sfx.play()
		
func _on_back_pressed() -> void:	
	if sfx_back:
		sfx_back.play()
	await get_tree().create_timer(0.25).timeout
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

func _on_close_button_pressed() -> void:
	popup.hide()
	pass # Replace with function body.

func _on_materi_button_pressed() -> void:
	if selected_level > 0:
		materi_popup.tampilkan(selected_level)
