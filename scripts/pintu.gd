extends CharacterBody2D

@onready var area: Area2D = $AreaDeteksi
@onready var collision: CollisionShape2D = $CollisionShape2D
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

var terbuka: bool = false

func _ready() -> void:
	# Mulai dalam keadaan tertutup (frame 0)
	sprite.animation = "default"
	sprite.frame = 0
	sprite.stop()

	area.body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		buka_pintu()

func buka_pintu() -> void:
	if terbuka:
		return
	terbuka = true
	collision.set_deferred("disabled", true)   # player bisa lewat
	sprite.play("default")                     # putar maju: tertutup -> terbuka
