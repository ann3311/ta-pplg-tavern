extends CharacterBody2D

@export var ukuran_area: Vector2 = Vector2(200, 200)   # diperbesar supaya player leluasa
@export var tutup_lagi: bool = false                   # default: tetap terbuka

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var collision: CollisionShape2D = $CollisionShape2D

var area: Area2D
var terbuka: bool = false

func _ready() -> void:
	sprite.play("stay")

	# Pakai AreaDeteksi kalau sudah ada, kalau belum buat otomatis
	area = find_child("AreaDeteksi", true, false)
	if area == null:
		area = Area2D.new()
		area.name = "AreaDeteksi"
		var shape_node = CollisionShape2D.new()
		var rect = RectangleShape2D.new()
		rect.size = ukuran_area
		shape_node.shape = rect
		area.add_child(shape_node)
		add_child(area)

	area.body_entered.connect(_on_body_entered)
	area.body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		buka_pintu()

func _on_body_exited(body: Node2D) -> void:
	if tutup_lagi and body.is_in_group("player"):
		# jangan menutup kalau player masih ada di dalam zona
		await get_tree().create_timer(0.3).timeout
		for b in area.get_overlapping_bodies():
			if b.is_in_group("player"):
				return
		tutup_pintu()

func buka_pintu() -> void:
	if terbuka:
		return
	terbuka = true
	collision.set_deferred("disabled", true)   # player bisa lewat
	sprite.play("open")

func tutup_pintu() -> void:
	if not terbuka:
		return
	terbuka = false
	sprite.play_backwards("open")
	await sprite.animation_finished
	if not terbuka:                            # cek lagi kalau player masuk lagi saat menutup
		collision.set_deferred("disabled", false)
		sprite.play("stay")
