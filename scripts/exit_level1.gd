
extends Area2D

@onready var exit_prompt: Label = $ExitPrompt
@onready var door_sprite: AnimatedSprite2D = $AnimatedSprite2D

var player_near: bool = false
var door_opening: bool = false
var door_opened: bool = false

var locked_popup: PanelContainer
var locked_popup_label: Label
var popup_showing: bool = false
const POPPINS_BOLD: FontFile = preload("res://assets/fonts/Poppins-Bold.ttf")



func _ready() -> void:
	setup_exit_prompt()
	setup_locked_popup()

	exit_prompt.hide()

	# Menghubungkan sinyal Area2D
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

	# Pastikan pintu berada dalam kondisi tertutup
	door_sprite.play("close")
	door_sprite.stop()
	door_sprite.frame = 0

	print("EXIT DOOR LEVEL 1 SIAP!")


# =================================
# TAMPILAN TOMBOL EXIT
# =================================

func setup_exit_prompt() -> void:
	exit_prompt.text = "E  EXIT"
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


# =================================
# LOCKED POPUP
# =================================

func setup_locked_popup() -> void:
	# Membuat CanvasLayer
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

	# Membuat teks popup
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


# =================================
# INPUT TOMBOL E
# =================================

func _process(_delta: float) -> void:
	if not player_near:
		return

	if door_opening or door_opened:
		return

	if Input.is_action_just_pressed("exit"):
		var level = get_tree().current_scene

		# Periksa apakah semua misi sudah selesai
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

		# Jika seluruh misi selesai
		buka_pintu()


# =================================
# PLAYER MEMASUKI AREA EXIT
# =================================

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_near = true
		exit_prompt.show()

		print("PLAYER BERADA DI DEPAN EXIT DOOR")


# =================================
# PLAYER KELUAR DARI AREA EXIT
# =================================

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_near = false
		exit_prompt.hide()


# =================================
# MEMBUKA PINTU
# =================================

func buka_pintu() -> void:
	door_opening = true

	print("SEMUA MISI BERHASIL DISELESAIKAN!")
	print("MEMBUKA EXIT DOOR...")

	# Periksa SpriteFrames
	if door_sprite.sprite_frames == null:
		print("ERROR: SPRITE FRAMES BELUM DIISI!")
		door_opening = false
		return

	# Periksa animasi open
	if not door_sprite.sprite_frames.has_animation("open"):
		print("ERROR: ANIMASI OPEN TIDAK DITEMUKAN!")
		door_opening = false
		return

	# Periksa apakah animasi open looping
	if door_sprite.sprite_frames.get_animation_loop("open"):
		print("PERINGATAN: MATIKAN LOOP ANIMASI OPEN!")

	# Putar animasi membuka pintu
	door_sprite.play("open")

	# Tunggu sampai animasi selesai
	await door_sprite.animation_finished

	door_opened = true
	door_opening = false

	print("PINTU BERHASIL DIBUKA!")

	# Catat level 1 selesai -> level 2 kebuka
	Global.selesaikan_level(1)

	# Pindah ke Select Level setelah pintu terbuka
	get_tree().change_scene_to_file(
		"res://scenes/select_level.tscn"
	)
