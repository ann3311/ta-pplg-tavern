
extends CharacterBody2D

@export var speed: float = 100.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

var last_direction: String = "down"
var can_move: bool = false


func _physics_process(_delta):
	# Player terkunci sebelum opening selesai
	if not can_move:
		velocity = Vector2.ZERO
		move_and_slide()
		sprite.stop()
		return

	var direction = Vector2.ZERO

	direction.x = Input.get_axis("ui_left", "ui_right")
	direction.y = Input.get_axis("ui_up", "ui_down")

	direction = direction.normalized()

	velocity = direction * speed
	move_and_slide()

	if direction != Vector2.ZERO:
		if abs(direction.x) > abs(direction.y):
			if direction.x > 0:
				last_direction = "right"
			else:
				last_direction = "left"
		else:
			if direction.y > 0:
				last_direction = "down"
			else:
				last_direction = "up"

		sprite.play("walk_" + last_direction)
	else:
		sprite.stop()


# Dipanggil setelah tombol START ADVENTURE ditekan
func start_moving():
	can_move = true
