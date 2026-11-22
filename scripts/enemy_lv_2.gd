extends CharacterBody2D

@export var hp: int = 3
@export var jarak_serang: float = 60.0
@export var sprite_asli_hadap_kanan: bool = true

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D

var player: Node2D = null
var sudah_mati: bool = false

func _ready() -> void:
	add_to_group("enemy")
	player = get_tree().get_first_node_in_group("player")
	anim.play("idle")

func _physics_process(_delta: float) -> void:
	if sudah_mati:
		return

	if player == null:
		player = get_tree().get_first_node_in_group("player")
		return

	var jarak = global_position.distance_to(player.global_position)

	if jarak <= jarak_serang:
		var player_di_kanan = player.global_position.x > global_position.x
		anim.flip_h = (not player_di_kanan) if sprite_asli_hadap_kanan else player_di_kanan
		if anim.animation != "attack":
			anim.play("attack")
	else:
		if anim.animation != "idle":
			anim.play("idle")

func take_damage(jumlah: int = 1) -> void:
	if sudah_mati:
		return

	hp -= jumlah
	print("Enemy terkena serangan! HP Enemy: ", hp)

	if hp <= 0:
		sudah_mati = true
		print("ENEMY MATI!")
		queue_free()
		return

	#
