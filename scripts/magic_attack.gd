
extends Area2D

@export var speed: float = 150.0
@export var max_distance: float = 250.0
@export var pickup_sound: AudioStream


var direction: Vector2 = Vector2.RIGHT
var traveled_distance: float = 0.0

func _ready() -> void:
	$AnimatedSprite2D.play("flight")
	body_entered.connect(_on_body_entered)

func _physics_process(delta: float) -> void:
	var movement = direction.normalized() * speed * delta

	global_position += movement
	traveled_distance += movement.length()

	if traveled_distance >= max_distance:
		queue_free()

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("enemy"):
		if body.has_method("take_damage"):
			body.take_damage(1)
		Sfx.play(get_tree(), pickup_sound)
		queue_free()
