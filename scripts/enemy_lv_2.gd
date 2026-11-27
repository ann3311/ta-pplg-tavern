extends CharacterBody2D

@export var max_health: int = 30            # BARU: menggantikan hp
@export var damage_per_hit: int = 10        # BARU: HP enemy berkurang tiap kena serangan
@export var jarak_serang: float = 60.0
@export var sprite_asli_hadap_kanan: bool = true
@export var damage_to_player: int = 20
@export var cooldown_serang: float = 1.0

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var health_bar: ProgressBar = $HealthBar   # BARU
@onready var sfx_attack: AudioStreamPlayer2D = $SfxAttack

var current_health: int                     # BARU
var player: Node2D = null
var sudah_mati: bool = false
var bisa_menyerang: bool = true

func _ready() -> void:
	add_to_group("enemy")
	player = get_tree().get_first_node_in_group("player")
	anim.play("idle")

	# BARU: setup Health Bar
	current_health = max_health
	health_bar.min_value = 0
	health_bar.max_value = max_health
	health_bar.value = current_health
	health_bar.show_percentage = false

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

		if bisa_menyerang:
			serang_player()
	else:
		if anim.animation != "idle":
			anim.play("idle")

func serang_player() -> void:
	if not is_instance_valid(player):
		return
	if not player.has_method("kurangi_energy"):
		return

	bisa_menyerang = false
	sfx_attack.pitch_scale = randf_range(0.9, 1.1)
	sfx_attack.play()
	player.kurangi_energy(damage_to_player)

	await get_tree().create_timer(cooldown_serang).timeout
	bisa_menyerang = true

func take_damage(_jumlah: int = 1) -> void:
	if sudah_mati:
		return

	# BARU: pakai damage_per_hit, bukan angka dari sihir
	current_health = max(current_health - damage_per_hit, 0)
	health_bar.value = current_health
	print("Enemy terkena serangan! HP Enemy: ", current_health)

	if current_health <= 0:
		sudah_mati = true
		print("ENEMY MATI!")
		queue_free()
