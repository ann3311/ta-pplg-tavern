extends CharacterBody2D

@export var jarak_serang := 60.0        # player masuk sini: musuh menyerang
@export var cooldown_serang := 1.5      # jeda antar serangan (detik)

var menyerang := false
var bisa_serang := true
var player: Node2D

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player")
	sprite.play("diam")

func _physics_process(_delta: float) -> void:
	if menyerang or not bisa_serang or player == null:
		return

	if global_position.distance_to(player.global_position) <= jarak_serang:
		_serang()


func _serang() -> void:
	menyerang = true
	bisa_serang = false
	sprite.play("attack")

	# Lama serangan mengikuti durasi animasi
	var durasi := 0.6
	var frames := sprite.sprite_frames
	if frames:
		var fps := frames.get_animation_speed("attack")
		var jumlah := frames.get_frame_count("attack")
		if fps > 0:
			durasi = jumlah / fps
	await get_tree().create_timer(durasi).timeout

	# Selesai menyerang, kembali diam
	menyerang = false
	sprite.play("diam")

	await get_tree().create_timer(cooldown_serang).timeout
	bisa_serang = true
