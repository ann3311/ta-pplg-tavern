extends CharacterBody2D

# ==========================================
# EXPORT VARIABLES (Bisa diubah di Inspector)
# ==========================================
@export var speed: float = 40.0
@export var patrol_distance: float = 80.0
@export var max_health: int = 50
@export var damage_per_hit: int = 10        # HP enemy berkurang tiap kena sihir
@export var damage_to_player: int = 30      # Energy player berkurang
@export var cooldown_serang: float = 1.0

# ==========================================
# REFERENSI NODE
# ==========================================
@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var health_bar: ProgressBar = $HealthBar
@onready var hitbox: Area2D = $Hitbox

# ==========================================
# VARIABEL INTERNAL
# ==========================================
var current_health: int
var start_position: float
var direction: int = 1
var bisa_menyerang: bool = true
var sudah_mati: bool = false


func _ready() -> void:
	add_to_group("enemy")
	start_position = global_position.x

	# Setup Health Bar
	current_health = max_health
	health_bar.min_value = 0
	health_bar.max_value = max_health
	health_bar.value = current_health
	health_bar.show_percentage = false

	anim.play("Walk_Right")


func _physics_process(_delta: float) -> void:
	if sudah_mati:
		return

	# Patroli kanan - kiri
	velocity.x = speed * direction
	velocity.y = 0
	move_and_slide()

	if global_position.x >= start_position + patrol_distance:
		direction = -1
	elif global_position.x <= start_position - patrol_distance:
		direction = 1

	# Animasi sesuai arah
	var animasi_target = "Walk_Right" if direction > 0 else "Walk_Left"
	if anim.animation != animasi_target:
		anim.play(animasi_target)

	# Serang player kalau menyentuh Hitbox
	if bisa_menyerang:
		for body in hitbox.get_overlapping_bodies():
			if body.is_in_group("player") and body.has_method("kurangi_energy"):
				serang_player(body)
				break


func serang_player(body: Node2D) -> void:
	bisa_menyerang = false
	body.kurangi_energy(damage_to_player)

	await get_tree().create_timer(cooldown_serang).timeout
	bisa_menyerang = true


# ==========================================
# MENERIMA DAMAGE & MATI
# ==========================================
func take_damage(_jumlah: int = 1) -> void:
	if sudah_mati:
		return

	current_health = max(current_health - damage_per_hit, 0)
	health_bar.value = current_health
	print("Enemy Level 3 terkena serangan! HP: ", current_health)

	if current_health <= 0:
		sudah_mati = true
		print("ENEMY MATI!")
		queue_free()
