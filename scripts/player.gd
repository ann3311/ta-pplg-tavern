
extends CharacterBody2D

@export var speed: float = 100.0

const MAGIC_ATTACK_SCENE = preload("res://scenes/magic_attack.tscn")

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var attack_point: Marker2D = $AttackPoint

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

	# Mengingat arah terakhir Player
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

	# Magic Attack
	if Input.is_action_just_pressed("ui_accept"):
		shoot_magic()



func shoot_magic():
	var attack_direction = Vector2.ZERO

	match last_direction:
		"right":
			attack_direction = Vector2.RIGHT
		"left":
			attack_direction = Vector2.LEFT
		"up":
			attack_direction = Vector2.UP
		"down":
			attack_direction = Vector2.DOWN

	var magic = MAGIC_ATTACK_SCENE.instantiate()

	get_tree().current_scene.add_child(magic)

	# Muncul 30 pixel di depan Player
	magic.global_position = sprite.global_position + (attack_direction * 30.0)

	magic.direction = attack_direction
	magic.rotation = attack_direction.angle()

	print("PLAYER: ", sprite.global_position)
	print("MAGIC: ", magic.global_position)
	print("ARAH: ", attack_direction)



# Dipanggil setelah tombol START ADVENTURE ditekan
func start_moving():
	can_move = true
