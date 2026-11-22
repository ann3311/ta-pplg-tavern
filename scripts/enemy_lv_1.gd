
extends CharacterBody2D

@export var speed: float = 40.0
@export var patrol_distance: float = 50.0
@export var max_health: int = 3

@onready var health_bar: ProgressBar = $HealthBar

var current_health: int
var start_position: float
var direction: int = 1


func _ready() -> void:
	start_position = global_position.x
	current_health = max_health

	# Atur HP awal
	health_bar.min_value = 0
	health_bar.max_value = max_health
	health_bar.value = current_health
	health_bar.show_percentage = false


func _physics_process(_delta: float) -> void:
	velocity.x = speed * direction
	velocity.y = 0

	move_and_slide()

	if global_position.x >= start_position + patrol_distance:
		direction = -1
	elif global_position.x <= start_position - patrol_distance:
		direction = 1


func take_damage(damage: int) -> void:
	if current_health <= 0:
		return

	current_health = max(current_health - damage, 0)

	# Perbarui tampilan HP
	health_bar.value = current_health

	print("Enemy terkena serangan!")
	print("HP Enemy: ", current_health)

	if current_health <= 0:
		die()


func die() -> void:
	print("ENEMY MATI!")
	queue_free()
