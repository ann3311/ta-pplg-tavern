extends Area2D

@onready var exit_prompt: Label = $ExitPrompt

var player_near: bool = false
var door_opened: bool = false

func _ready() -> void:
	setup_exit_prompt()
	exit_prompt.hide()

	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

	print("EXIT DOOR LEVEL 2 SIAP!")

# =================================
# TAMPILAN TOMBOL EXIT
# =================================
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

# =================================
# INPUT TOMBOL E
# =================================
func _process(_delta: float) -> void:
	if not player_near or door_opened:
		return

	if Input.is_action_just_pressed("exit"):
		var level = get_tree().current_scene

		# Cek apakah semua misi selesai
		if not level.mission_completed:
			print("PINTU MASIH TERKUNCI!")
			print("MESIN SELESAI: ", level.activated_machines, "/", level.total_machines)
			return

		# Jika selesai, langsung buka pintu
		buka_pintu()

# =================================
# PLAYER MASUK & KELUAR AREA
# =================================
func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_near = true
		exit_prompt.show()
		print("PLAYER BERADA DI DEPAN EXIT DOOR")

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_near = false
		exit_prompt.hide()

# =================================
# MEMBUKA PINTU (TANPA ANIMASI)
# =================================
func buka_pintu() -> void:
	door_opened = true
	print("SEMUA MISI BERHASIL DISELESAIKAN!")
	print("MEMBUKA EXIT DOOR...")

	# Langsung pindah ke Level 3
	get_tree().change_scene_to_file("res://scenes/select_level.tscn")
