
extends Area2D

@onready var exit_prompt: Label = $ExitPrompt

var player_near: bool = false
var door_opened: bool = false

var locked_popup: PanelContainer
var locked_popup_label: Label
var popup_showing: bool = false
const POPPINS_BOLD: FontFile = preload("res://assets/fonts/Poppins-Bold.ttf")


func _ready() -> void:
	setup_exit_prompt()
	setup_locked_popup()

	exit_prompt.hide()

	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

	print("EXIT DOOR LEVEL 2 SIAP!")


# =========================================
# EXIT PROMPT
# =========================================

func setup_exit_prompt() -> void:
	exit_prompt.text = "E  EXIT"
	exit_prompt.size = Vector2(115, 32)

	exit_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	exit_prompt.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

	exit_prompt.add_theme_color_override("font_color", Color("#F5D58A"))
	exit_prompt.add_theme_font_size_override("font_size", 14)

	var style := StyleBoxFlat.new()
	style.bg_color = Color("#211B24")
	style.border_color = Color("#C69B52")
	style.set_border_width_all(1)
	style.set_corner_radius_all(6)

	exit_prompt.add_theme_stylebox_override("normal", style)
	exit_prompt.mouse_filter = Control.MOUSE_FILTER_IGNORE


# =========================================
# LOCKED POPUP
# =========================================

func setup_locked_popup() -> void:
	# Membuat CanvasLayer agar popup tetap berada di posisi UI
	var canvas := CanvasLayer.new()
	canvas.name = "LockedPopupLayer"
	add_child(canvas)

	# Membuat panel popup
	locked_popup = PanelContainer.new()
	locked_popup.name = "LockedPopup"

	locked_popup.set_anchors_preset(Control.PRESET_CENTER)
	locked_popup.offset_left = -210
	locked_popup.offset_top = -65
	locked_popup.offset_right = 210
	locked_popup.offset_bottom = 65

	# Mengatur tampilan panel
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#211B24")
	style.border_color = Color("#C69B52")
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)

	style.content_margin_left = 15
	style.content_margin_right = 15
	style.content_margin_top = 10
	style.content_margin_bottom = 10

	locked_popup.add_theme_stylebox_override("panel", style)
	locked_popup.mouse_filter = Control.MOUSE_FILTER_IGNORE

	# Membuat Label di dalam panel
	locked_popup_label = Label.new()
	locked_popup_label.name = "PopupText"

	locked_popup_label.text = "PINTU TERKUNCI!\nSelesaikan semua misi terlebih dahulu."

	locked_popup_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	locked_popup_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

	locked_popup_label.add_theme_color_override(
		"font_color",
		Color("#F5D58A")
	)

	locked_popup_label.add_theme_font_override("font", POPPINS_BOLD)
	locked_popup_label.add_theme_font_size_override("font_size", 18)
	locked_popup_label.mouse_filter = Control.MOUSE_FILTER_IGNORE

	locked_popup.add_child(locked_popup_label)
	canvas.add_child(locked_popup)

	locked_popup.hide()


func show_locked_popup() -> void:
	if popup_showing:
		return

	popup_showing = true

	var level = get_tree().current_scene

	locked_popup_label.text = (
		"PINTU TERKUNCI!\n"
		+ "Selesaikan semua misi terlebih dahulu.\n"
		+ "MESIN SELESAI: %d/%d"
		% [
			level.activated_machines,
			level.total_machines
		]
	)

	locked_popup.show()

	await get_tree().create_timer(2.5).timeout

	if is_instance_valid(locked_popup):
		locked_popup.hide()

	popup_showing = false


# =========================================
# INPUT EXIT
# =========================================

func _process(_delta: float) -> void:
	if not player_near or door_opened:
		return

	if Input.is_action_just_pressed("exit"):
		var level = get_tree().current_scene

		if not level.mission_completed:
			print("PINTU MASIH TERKUNCI!")
			print(
				"MESIN SELESAI: ",
				level.activated_machines,
				"/",
				level.total_machines
			)

			show_locked_popup()
			return

		buka_pintu()


# =========================================
# PLAYER DETECTION
# =========================================

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_near = true
		exit_prompt.show()

		print("PLAYER BERADA DI DEPAN EXIT DOOR")


func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_near = false
		exit_prompt.hide()


# =========================================
# OPEN EXIT DOOR
# =========================================

func buka_pintu() -> void:
	door_opened = true

	print("SEMUA MISI BERHASIL DISELESAIKAN!")
	print("MEMBUKA EXIT DOOR...")
	
	Global.selesaikan_level(2)

	get_tree().change_scene_to_file("res://scenes/select_level.tscn")
