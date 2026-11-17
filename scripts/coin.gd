
extends Area2D

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

func _ready() -> void:
	sprite.play("idle")
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	print("Ada yang menyentuh koin: ", body.name)
	if body.name == "Player":
		print("GOLD COIN BERHASIL DIAMBIL!")
		queue_free()
