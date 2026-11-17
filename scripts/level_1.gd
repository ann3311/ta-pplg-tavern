
extends Node2D

@onready var player = $Player
@onready var exit_door = $ExitDoor

# SISTEM MISI
var total_machines: int = 4
var activated_machines: int = 0
var mission_completed: bool = false

# STATUS PINTU
var player_near_exit: bool = false


func _ready():
	player.start_moving()

	# Deteksi Player di area pintu
	exit_door.body_entered.connect(_on_exit_body_entered)
	exit_door.body_exited.connect(_on_exit_body_exited)

	print("MISI DIMULAI: 0/4 MESIN AKTIF")


# DIPANGGIL KETIKA MESIN BERHASIL DIAKTIFKAN
func register_machine_activated():

	if mission_completed:
		return

	activated_machines += 1

	print("MESIN AKTIF: ", activated_machines, "/", total_machines)

	if activated_machines >= total_machines:
		mission_completed = true
		print("SEMUA MESIN BERHASIL DIAKTIFKAN!")
		print("EXIT DOOR SEKARANG TERBUKA UNTUK DIGUNAKAN!")


# PLAYER MASUK AREA PINTU
func _on_exit_body_entered(body):

	if body == player:
		player_near_exit = true
		print("PLAYER BERADA DI DEPAN EXIT DOOR")

		if not mission_completed:
			print("SELESAIKAN 4 MESIN TERLEBIH DAHULU!")


# PLAYER KELUAR AREA PINTU
func _on_exit_body_exited(body):

	if body == player:
		player_near_exit = false


# TOMBOL F UNTUK MEMBUKA PINTU
func _unhandled_input(event):

	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_F:

			if not player_near_exit:
				return

			if not mission_completed:
				print("PINTU TERKUNCI! SELESAIKAN 4 MESIN!")
				return

			buka_pintu()


func buka_pintu():

	print("EXIT DOOR TERBUKA!")

	var door_sprite = exit_door.get_node_or_null("AnimatedSprite2D")

	if door_sprite != null:
		if door_sprite.sprite_frames.has_animation("close"):
			door_sprite.play_backwards("close")
