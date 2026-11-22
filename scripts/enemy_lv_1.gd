extends CharacterBody2D

# ==========================================
# EXPORT VARIABLES (Bisa diubah di Inspector)
# ==========================================
@export var speed: float = 40.0
@export var patrol_distance: float = 50.0
@export var max_health: int = 3
@export var damage_to_player: int = 10 # Slime = -10 Energy

# ==========================================
# REFERENSI NODE
# ==========================================
@onready var health_bar: ProgressBar = $HealthBar
var hitbox: Area2D 
# ==========================================
# VARIABEL INTERNAL
# ==========================================
var current_health: int
var start_position: float
var direction: int = 1


func _ready() -> void:
	# Simpan posisi awal untuk patroli
	start_position = global_position.x
	
	# Setup Health Bar
	current_health = max_health
	health_bar.min_value = 0
	health_bar.max_value = max_health
	health_bar.value = current_health
	health_bar.show_percentage = false
	
	await get_tree().process_frame 
		
	hitbox = find_child("Hitbox", true, false)
		
	if hitbox:
		hitbox.body_entered.connect(_on_hitbox_body_entered)
		print("Hitbox berhasil ditemukan di: ", name) # Biar ketahuan
	else:
		print("ERROR BENERAN: Hitbox gak ada di scene musuh: ", name)

func _physics_process(_delta: float) -> void:
	# Logika Patroli (Kanan - Kiri)
	velocity.x = speed * direction
	velocity.y = 0
	move_and_slide()

	# Balik arah kalau udah sampai batas jarak
	if global_position.x >= start_position + patrol_distance:
		direction = -1
	elif global_position.x <= start_position - patrol_distance:
		direction = 1


# ==========================================
# LOGIKA SAAT MENYERANG PLAYER
# ==========================================
func _on_hitbox_body_entered(body: Node2D) -> void:
	# Kalau yang nabrak adalah Player
	if body.name == "Player":
		# Panggil fungsi kurangi_energy di script Player
		if body.has_method("kurangi_energy"):
			body.kurangi_energy(damage_to_player)
			
			# Mundurkan musuh sedikit biar gak nempel terus (opsional)
			direction *= -1 
			velocity.x = speed * direction


# ==========================================
# LOGIKA MENERIMA DAMAGE & MATI
# ==========================================
func take_damage(damage: int) -> void:
	if current_health <= 0: 
		return

	current_health = max(current_health - damage, 0)
	
	# Update tampilan Health Bar
	if health_bar:
		health_bar.value = current_health
	
	print("Enemy terkena serangan! HP: ", current_health)

	if current_health <= 0:
		die()


func die() -> void:
	# Karena kita sepakat musuh TIDAK ngasih reward, 
	# di sini kita cuma hapus musuhnya aja.
	print("ENEMY MATI!")
	queue_free()
