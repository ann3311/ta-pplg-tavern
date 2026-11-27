extends Node2D

const MERCHANT_UI := preload("res://scenes/merchant_exchange.tscn")
var merchant_ui: Node = null

# =================================
# PENGATURAN (bisa diubah di Inspector)
# =================================
@export var total_machines: int = 4
@export var nama_node_core: String = "CoreSystemCenter"   # nama node core di scene Level 3
@export_file("*.tscn") var scene_berikutnya: String = "res://scenes/main_menu.tscn"
@export var nomor_soal_pertama: int = 8   # nomor soal Mesin 1

# =================================
# REFERENSI NODE
# =================================
@onready var player = $Player
@onready var exit_door = get_node_or_null("ExitDoor")
@onready var door_sprite: AnimatedSprite2D = get_node_or_null("ExitDoor/AnimatedSprite2D")
@onready var exit_prompt: Label = get_node_or_null("ExitDoor/ExitPrompt")

var core_sprite: AnimatedSprite2D = null

# =================================
# SISTEM MISI
# =================================
var activated_machines: int = 0
var mission_completed: bool = false

# =================================
# STATUS PINTU
# =================================
var player_near_exit: bool = false
var door_opening: bool = false
var door_opened: bool = false


func _ready() -> void:
	print("=== LEVEL 3 JALAN ===")

	player.start_moving()

	# --- SETUP CORE SYSTEM (AWALNYA MATI) ---
	core_sprite = find_child(nama_node_core, true, false) as AnimatedSprite2D
	if core_sprite:
		core_sprite.animation = "default"
		core_sprite.frame = 0
		core_sprite.stop()
		core_sprite.modulate = Color(0.35, 0.35, 0.35, 1)   # redup = mati
	else:
		print("PERINGATAN: Node core '", nama_node_core, "' tidak ditemukan!")

	# --- SETUP PINTU ---
	if exit_prompt:
		exit_prompt.hide()

	if exit_door:
		exit_door.body_entered.connect(_on_exit_body_entered)
		exit_door.body_exited.connect(_on_exit_body_exited)

	if door_sprite and door_sprite.sprite_frames and door_sprite.sprite_frames.has_animation("close"):
		door_sprite.stop()
		door_sprite.animation = "close"
		door_sprite.frame = 0

	print("MISI LEVEL 3 DIMULAI: 0/", total_machines, " MESIN AKTIF")


# =================================
# SISTEM PENYELESAIAN MISI
# =================================
# Dipanggil oleh tiap mesin saat jawaban benar
func register_machine_activated() -> void:
	if mission_completed:
		return

	activated_machines += 1
	print("MESIN AKTIF: ", activated_machines, "/", total_machines)

	if activated_machines >= total_machines:
		mission_completed = true
		print("SEMUA MESIN BERHASIL DIAKTIFKAN!")
		nyalakan_core()
		print("EXIT DOOR SEKARANG DAPAT DIGUNAKAN!")

# Mesin hanya boleh dibuka sesuai urutan (nomor soal 8, 9, 10, 11)
func boleh_buka_mesin(nomor_soal: int) -> bool:
	return nomor_soal == nomor_soal_pertama + activated_machines


func nomor_mesin_berikutnya() -> int:
	return activated_machines + 1

# =================================
# MENYALAKAN CORE SYSTEM
# =================================
func nyalakan_core() -> void:
	if core_sprite == null:
		return

	core_sprite.play("default")

	var tween = create_tween()
	tween.tween_property(core_sprite, "modulate", Color(1, 1, 1, 1), 1.0)

	print("CORE SYSTEM MENYALA!")


# =================================
# PLAYER MASUK / KELUAR AREA PINTU
# =================================
func _on_exit_body_entered(body: Node2D) -> void:
	if body == player:
		player_near_exit = true
		if exit_prompt:
			exit_prompt.show()
		print("PLAYER BERADA DI DEPAN EXIT DOOR")

		if not mission_completed:
			print("SELESAIKAN ", total_machines, " MESIN TERLEBIH DAHULU!")


func _on_exit_body_exited(body: Node2D) -> void:
	if body == player:
		player_near_exit = false
		if exit_prompt:
			exit_prompt.hide()


# =================================
# INPUT
# =================================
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
# LOGIKA MEMBUKA PINTU
# =================================
func buka_pintu() -> void:
	door_opening = true
	print("MEMBUKA PINTU...")

	if door_sprite and door_sprite.sprite_frames and door_sprite.sprite_frames.has_animation("open"):
		door_sprite.play("open")
		await door_sprite.animation_finished

	print("PINTU TERBUKA! LANJUT...")
	door_opened = true
	door_opening = false
	
	Global.selesaikan_level(3)

	get_tree().change_scene_to_file("res://scenes/select_level.tscn")


# =================================
# MERCHANT
# =================================
func buka_merchant() -> void:
	merchant_ui = MERCHANT_UI.instantiate()
	merchant_ui.tree_exiting.connect(_on_merchant_closed)
	add_child(merchant_ui)
	get_tree().paused = true


func _on_merchant_closed() -> void:
	merchant_ui = null
	if is_inside_tree():
		get_tree().paused = false
