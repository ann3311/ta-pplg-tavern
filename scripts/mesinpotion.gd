
extends Area2D

# STATUS MESIN
var player_nearby: bool = false
var sudah_aktif: bool = false

# Nomor soal untuk masing-masing mesin
# Mesin 1 = 0
# Mesin 2 = 1
# Mesin 3 = 2
# Mesin 4 = 3
@export var nomor_soal: int = 0

# REFERENSI NODE
@onready var quiz_popup = get_tree().current_scene.get_node("QuizLayer/QuizPopup")
@onready var mesin: AnimatedSprite2D = get_parent()


func _ready():
	# Deteksi player masuk dan keluar area
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

	# Animasi awal mesin
	mesin.play("idle")

	print("MESIN POTION SIAP!")


func _process(_delta):
	# Player harus dekat dan mesin belum aktif
	if player_nearby and not sudah_aktif:

		if Input.is_action_just_pressed("interact"):
			print("TOMBOL E DITEKAN")

			# Panggil soal sesuai nomor mesin
			quiz_popup.show_question(nomor_soal, self)


func _on_body_entered(body):
	if body.name == "Player":
		player_nearby = true
		print("PLAYER MASUK AREA")


func _on_body_exited(body):
	if body.name == "Player":
		player_nearby = false
		print("PLAYER KELUAR AREA")


# DIPANGGIL SETELAH PEMAIN MENYELESAIKAN SOAL
func aktifkan_mesin():

	if sudah_aktif:
		return

	sudah_aktif = true

	# Jalankan animasi mesin
	mesin.play("activate")

	print("MESIN BERHASIL DIAKTIFKAN!")
	
	# Beritahu Level1 bahwa mesin sudah aktif
	var level = get_tree().current_scene
	
	if level.has_method("register_machine_activated"):
		level.register_machine_activated()
		
	print("MESIN BERHASIL DIAKTIFKAN!")



# CEGAH MESIN DIPANGGIL LAGI
func is_already_activated() -> bool:
	return sudah_aktif
