
extends Node2D
const MERCHANT_UI := preload("res://scenes/merchant_exchange.tscn")
var merchant_ui: Node = null

@onready var player = $Player
@onready var exit_door = $ExitDoor
@onready var door_sprite: AnimatedSprite2D = $ExitDoor/AnimatedSprite2D
@onready var exit_prompt: Label = $ExitDoor/ExitPrompt
@onready var sfx_back: AudioStreamPlayer2D = $SfxBack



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
	print("TEST: LEVEL 1 BERHASIL DIMUAT!")
	
	player.start_moving()

	# Sembunyikan tombol EXIT
	exit_prompt.hide()

	# Hubungkan sinyal Area2D
	exit_door.body_entered.connect(_on_exit_body_entered)
	exit_door.body_exited.connect(_on_exit_body_exited)

	# Kondisi awal pintu tertutup
	door_sprite.stop()
	door_sprite.animation = "close"
	door_sprite.frame = 0

	print("MISI DIMULAI: 0/4 MESIN AKTIF")


# =================================
# SISTEM PENYELESAIAN MISI
# =================================

func register_machine_activated() -> void:

	if mission_completed:
		return

	activated_machines += 1

	print(
		"MESIN AKTIF: ",
		activated_machines,
		"/",
		total_machines
	)

	if activated_machines >= total_machines:

		mission_completed = true

		print("SEMUA MESIN BERHASIL DIAKTIFKAN!")
		print("EXIT DOOR SEKARANG DAPAT DIGUNAKAN!")


# =================================
# PLAYER MASUK AREA PINTU
# =================================

func _on_exit_body_entered(body: Node2D) -> void:

	if body == player:

		player_near_exit = true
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
		exit_prompt.hide()


# =================================
# INPUT TOMBOL F
# =================================

func _unhandled_input(event: InputEvent) -> void:

	# BUKA MERCHANT (tombol I)
	if event.is_action_pressed("merchant") and merchant_ui == null and not get_tree().paused:
		buka_merchant()
		get_viewport().set_input_as_handled()
		return
		
	if event is InputEventKey and event.pressed and not event.echo:

		if event.keycode == KEY_F:

			if not player_near_exit:
				return

			if door_opening or door_opened:
				return

			if not mission_completed:
				print("PINTU TERKUNCI!")
				print(
					"MESIN SELESAI: ",
					activated_machines,
					"/",
					total_machines
				)
				return

			buka_pintu()

# =================================
# ANIMASI MEMBUKA PINTU
# =================================

func buka_pintu() -> void:

	door_opening = true

	print("SEMUA MISI BERHASIL DISELESAIKAN!")
	print("MEMBUKA EXIT DOOR...")

	# PERIKSA SPRITE FRAMES
	if door_sprite.sprite_frames == null:

		print("ERROR: SPRITE FRAMES BELUM DIISI!")

		door_opening = false
		return

	# PERIKSA ANIMASI OPEN
	if not door_sprite.sprite_frames.has_animation("open"):

		print("ERROR: ANIMASI OPEN TIDAK DITEMUKAN!")

		door_opening = false
		return

	# PASTIKAN ANIMASI TIDAK LOOPING
	if door_sprite.sprite_frames.get_animation_loop("open"):

		print("ERROR: MATIKAN LOOP ANIMASI OPEN!")

		door_opening = false
		return

	# PUTAR ANIMASI MEMBUKA PINTU
	door_sprite.play("open")

	print("ANIMASI PINTU SEDANG BERJALAN...")

	# TUNGGU SAMPAI ANIMASI SELESAI
	await door_sprite.animation_finished

	door_opened = true
	door_opening = false

	print("PINTU BERHASIL DIBUKA!")

	# PINDAH KE MAIN MENU
	get_tree().change_scene_to_file(
		"res://scenes/select_level.tscn"
	)
	
func buka_merchant() -> void:
	merchant_ui = MERCHANT_UI.instantiate()
	merchant_ui.tree_exiting.connect(_on_merchant_closed)
	add_child(merchant_ui)
	get_tree().paused = true


func _on_merchant_closed() -> void:
	merchant_ui = null
	if is_inside_tree():
		get_tree().paused = false


func _play(nama_node: String) -> void:
	var sfx = get_node_or_null(nama_node)
	if sfx:
		sfx.play()
		
func _on_back_pressed() -> void:	
	if sfx_back:
		sfx_back.play()
	await get_tree().create_timer(0.25).timeout
	get_tree().change_scene_to_file("res://scenes/select_level.tscn")
