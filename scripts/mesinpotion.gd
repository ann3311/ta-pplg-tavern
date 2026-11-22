extends Area2D

# STATUS MESIN
var player_nearby: bool = false
var sudah_aktif: bool = false

@export var nomor_soal: int = 0

# REFERENSI NODE
@onready var quiz_popup = get_tree().current_scene.get_node("QuizLayer/QuizPopup")
@onready var mesin: AnimatedSprite2D = get_parent()
@onready var interact_prompt: Label = $InteractPrompt # <-- Node Label baru

func _ready():
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

	mesin.play("idle")
	
	# Setup tampilan Label
	setup_interact_prompt()
	interact_prompt.hide()

	print("MESIN POTION SIAP!")

func _process(_delta):
	if player_nearby and not sudah_aktif:
		if Input.is_action_just_pressed("interact"): # Pastikan action "interact" ada di Input Map
			print("TOMBOL INTERACT DITEKAN")
			interact_prompt.hide() # Sembunyikan pop up pas dialog dibuka
			quiz_popup.show_question(nomor_soal, self)

func _on_body_entered(body):
	if body.name == "Player":
		player_nearby = true
		if not sudah_aktif:
			interact_prompt.show()
		print("PLAYER MASUK AREA")

func _on_body_exited(body):
	if body.name == "Player":
		player_nearby = false
		interact_prompt.hide()
		print("PLAYER KELUAR AREA")

func aktifkan_mesin():
	if sudah_aktif:
		return

	sudah_aktif = true
	interact_prompt.hide() # Pastikan hilang setelah mesin aktif
	mesin.play("activate")
	print("MESIN BERHASIL DIAKTIFKAN!")
	
	var level = get_tree().current_scene
	if level.has_method("register_machine_activated"):
		level.register_machine_activated()

func is_already_activated() -> bool:
	return sudah_aktif

# =================================
# UI POP UP "I TO INTERACT"
# =================================
func setup_interact_prompt() -> void:
	interact_prompt.text = " I  INTERACT "
	
	# Perbesar ukurannya
	interact_prompt.size = Vector2(150, 40) 
	
	# Posisi di atas mesin (karena mesinnya agak tinggi, mungkin perlu disesuaikan)
	interact_prompt.position = Vector2(-75, -80) 
	
	# Teks rata tengah
	interact_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	interact_prompt.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	
	# Perbesar fontnya (dari 14 jadi 24 atau 32)
	interact_prompt.add_theme_font_size_override("font_size", 80)
	
	# Warna teks
	interact_prompt.add_theme_color_override(
		"font_color",
		Color("#F5D58A")
	)
	
	# Style Border & Background
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#211B24")
	style.border_color = Color("#C69B52")
	style.set_border_width_all(2) # Pertebal border dikit
	style.set_corner_radius_all(6)
	
	interact_prompt.add_theme_stylebox_override("normal", style)
	interact_prompt.mouse_filter = Control.MOUSE_FILTER_IGNORE
