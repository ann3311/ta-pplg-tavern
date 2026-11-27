extends Node2D
const MERCHANT_UI := preload("res://scenes/merchant_exchange.tscn")
var merchant_ui: Node = null
# =================================
# REFERENSI NODE
# =================================
@onready var player = $Player
# Kita pakai get_node_or_null biar gak crash kalau node-nya gak lengkap
@onready var exit_door = get_node_or_null("ExitDoor")
@onready var door_sprite: AnimatedSprite2D = get_node_or_null("ExitDoor/AnimatedSprite2D")
@onready var exit_prompt: Label = get_node_or_null("ExitDoor/ExitPrompt")

# =================================
# SISTEM MISI
# =================================
var total_machines: int = 4
var activated_machines: int = 0
var mission_completed: bool = false

# =================================
# STATUS PINTU
# =================================
var player_near_exit: bool = false
var door_opening: bool = false
var door_opened: bool = false

func _ready() -> void:
	# --- KODE ASLI DARI KAMU ---
	print("=== LEVEL 2 JALAN ===")
	for c in get_children():
		if "Enemy" in c.name:
			print(c.name, " | script: ", c.get_script(), " | enemy? ", c.is_in_group("enemy"))
	
	player.start_moving()
	# ---------------------------

	# --- SETUP PINTU & MISI ---
	if exit_prompt:
		exit_prompt.hide()

	if exit_door:
		exit_door.body_entered.connect(_on_exit_body_entered)
		exit_door.body_exited.connect(_on_exit_body_exited)

	# Kalau ada sprite pintu, matiin dulu di awal
	if door_sprite and door_sprite.sprite_frames and door_sprite.sprite_frames.has_animation("close"):
		door_sprite.stop()
		door_sprite.animation = "close"
		door_sprite.frame = 0

	print("MISI LEVEL 2 DIMULAI: 0/", total_machines, " MESIN AKTIF")

# =================================
# SISTEM PENYELESAIAN MISI
# =================================
func register_machine_activated() -> void:
	if mission_completed:
		return

	activated_machines += 1
	print("MESIN AKTIF: ", activated_machines, "/", total_machines)

	if activated_machines >= total_machines:
		mission_completed = true
		print("SEMUA MESIN TRANSAKSI BERHASIL DIAKTIFKAN!")
		print("EXIT DOOR SEKARANG DAPAT DIGUNAKAN!")

# =================================
# PLAYER MASUK AREA PINTU
# =================================
func _on_exit_body_entered(body: Node2D) -> void:
	if body == player:
		player_near_exit = true
		if exit_prompt:
			exit_prompt.show()
		print("PLAYER BERADA DI DEPAN EXIT DOOR")

		if not mission_completed:
			print("SELESAIKAN 4 MESIN TERLEBIH DAHULU!")

# =================================
# PLAYER KELUAR AREA PINTU
# =================================
func _on_exit_body_exited(body: Node2D) -> void:
	if body == player:
		player_near_exit = false
		if exit_prompt:
			exit_prompt.hide()

# =================================
# INPUT TOMBOL INTERACT
# =================================
# BUKA MERCHANT (tombol I)
func _unhandled_input(event: InputEvent) -> void:
	# BUKA MERCHANT (tombol I)
	if event.is_action_pressed("merchant") and merchant_ui == null and not get_tree().paused:
		buka_merchant()
		get_viewport().set_input_as_handled()
		return

	if event is InputEventKey and event.pressed and not event.echo:
		if event.is_action_pressed("interact"):

			if not player_near_exit:
				return

			if door_opening or door_opened:
				return

			if not mission_completed:
				print("PINTU TERKUNCI!")
				print("MESIN SELESAI: ", activated_machines, "/", total_machines)
				return

			buka_pintu()

# =================================
# LOGIKA MEMBUKA PINTU (FLEKSIBEL)
# =================================
func buka_pintu() -> void:
	door_opening = true
	print("MEMBUKA PINTU...")

	# KALAU ADA SPRITE ANIMASI PINTU
	if door_sprite and door_sprite.sprite_frames and door_sprite.sprite_frames.has_animation("open"):
		door_sprite.play("open")
		print("ANIMASI PINTU SEDANG BERJALAN...")
		await door_sprite.animation_finished
		
	# KALAU GAK ADA SPRITE / ANIMASI (Langsung pindah aja)
	print("PINTU TERBUKA! LANJUT KE LEVEL BERIKUTNYA...")
	door_opened = true
	door_opening = false
	
	# Tandai Level 2 selesai agar Level 3 terbuka di select_level
	Global.selesaikan_level(2)
	
	# Pindah ke Level 3 (atau main menu kalau level 3 belum ada)
	get_tree().change_scene_to_file("res://scenes/level_3.tscn") 

func buka_merchant() -> void:
	merchant_ui = MERCHANT_UI.instantiate()
	merchant_ui.tree_exiting.connect(_on_merchant_closed)
	add_child(merchant_ui)
	get_tree().paused = true


func _on_merchant_closed() -> void:
	merchant_ui = null
	if is_inside_tree():
		get_tree().paused = false
