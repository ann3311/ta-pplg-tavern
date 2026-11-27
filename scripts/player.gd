extends CharacterBody2D

# ==========================================
# SIGNAL UNTUK HUD (Satu sinyal untuk update semua)
# ==========================================
signal stat_berubah

# ==========================================
# EXPORT VARIABLES (Bisa diubah di Inspector)
# ==========================================
@export var speed: float = 100.0
@export var max_energy: int = 100
@export var max_lives: int = 3
@export var magic_cost: int = 10 # Biaya energy tiap nembak sihir
@onready var sfx_damage: AudioStreamPlayer2D = $SfxDamage

# ==========================================
# REFERENSI NODE & SCENE
# ==========================================
const MAGIC_ATTACK_SCENE = preload("res://scenes/magic_attack.tscn")

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var attack_point: Marker2D = $AttackPoint

# ==========================================
# VARIABEL ATRIBUT & STATUS
# ==========================================
var current_energy: int
var current_lives: int
var current_coins: int = 0

var last_direction: String = "down"
var can_move: bool = false

# --- Variabel Kekebalan (Invincibility) ---
var is_invincible: bool = false
var invincible_timer: float = 0.0
const INVINCIBLE_DURATION: float = 1.0 # 1 detik kebal setelah kena serang


func _ready() -> void:
	# Inisialisasi atribut awal
	current_energy = max_energy
	current_lives = max_lives
	
	# Kabari HUD nilai awal
	stat_berubah.emit()


func _physics_process(delta):
	# 1. Logika Timer Kekebalan
	if is_invincible:
		invincible_timer -= delta
		if invincible_timer <= 0:
			is_invincible = false
			sprite.modulate = Color(1, 1, 1, 1) # Kembalikan warna normal

	# 2. Kunci pergerakan sebelum game dimulai
	if not can_move:
		velocity = Vector2.ZERO
		move_and_slide()
		sprite.stop()
		return

	# 3. Logika Pergerakan
	var direction = Vector2.ZERO
	direction.x = Input.get_axis("left", "right")
	direction.y = Input.get_axis("up", "down")
	direction = direction.normalized()

	velocity = direction * speed
	move_and_slide()

	# 4. Logika Animasi Arah
	if direction != Vector2.ZERO:
		if abs(direction.x) > abs(direction.y):
			if direction.x > 0: last_direction = "right"
			else: last_direction = "left"
		else:
			if direction.y > 0: last_direction = "down"
			else: last_direction = "up"

		sprite.play("walk_" + last_direction)
	else:
		sprite.stop()

	# 5. Logika Menembak Sihir
	if Input.is_action_just_pressed("ui_accept"):
		if current_energy >= magic_cost:
			shoot_magic()
			current_energy -= magic_cost
			stat_berubah.emit() # Update HUD
			print("Menembak sihir! Sisa energy: ", current_energy)
		else:
			print("ENERGY TIDAK CUKUP UNTUK MENYERANG!")


# ==========================================
# FUNGSI ATRIBUT (DIPANGGIL DARI SCRIPT LAIN)
# ==========================================

# 1. Dipanggil oleh Enemy saat menyerang
func kurangi_energy(jumlah: int) -> void:
	if is_invincible: return # Kalau lagi kebal, gak ngurangin
	
	current_energy -= jumlah
	if current_energy < 0: current_energy = 0
	
	stat_berubah.emit() # Update HUD
	print("Kena serang! Sisa energy: ", current_energy)
	
	# Efek Visual: Kedip Merah
	sprite.modulate = Color(1, 0.3, 0.3, 1)
	is_invincible = true
	invincible_timer = INVINCIBLE_DURATION
	
	sfx_damage.pitch_scale = randf_range(0.9, 1.1)
	sfx_damage.play()
	
	# (Opsional) Efek Mundur (Knockback)
	velocity = -velocity.normalized() * 150 # Mundur sedikit
	
	if current_energy <= 0:
		print("ENERGY HABIS! Tidak bisa menyerang.")


# 2. Dipanggil oleh Quiz Pop-up saat salah jawab
func kurangi_lives(jumlah: int) -> void:
	current_lives -= jumlah
	if current_lives < 0: current_lives = 0
	
	stat_berubah.emit() # Update HUD
	print("Salah jawab! Sisa lives: ", current_lives)
	
	if current_lives <= 0:
		mati()


# 3. Dipanggil oleh Small Coin
func tambah_coins(jumlah: int) -> void:
	current_coins += jumlah
	stat_berubah.emit() # Update HUD
	print("Dapat coins! Total: ", current_coins)


# 4. Dipanggil oleh Merchant (Nanti)
func tambah_energy(jumlah: int) -> void:
	current_energy = min(current_energy + jumlah, max_energy)
	stat_berubah.emit()
	print("Energy pulih: ", current_energy)

func tambah_lives(jumlah: int) -> void:
	current_lives = min(current_lives + jumlah, max_lives)
	stat_berubah.emit()
	print("Lives bertambah: ", current_lives)


func mati() -> void:
	print("GAME OVER! Lives mencapai 0.")
	can_move = false
	velocity = Vector2.ZERO

	var game_over = get_tree().current_scene.find_child("GameOver", true, false)

	if game_over:
		game_over.show_game_over()
	else:
		print("ERROR: NODE GAMEOVER TIDAK DITEMUKAN!")

# ==========================================
# FUNGSI PENDUKUNG
# ==========================================

func shoot_magic():
	var attack_direction = Vector2.ZERO

	match last_direction:
		"right": attack_direction = Vector2.RIGHT
		"left": attack_direction = Vector2.LEFT
		"up": attack_direction = Vector2.UP
		"down": attack_direction = Vector2.DOWN

	var magic = MAGIC_ATTACK_SCENE.instantiate()
	get_tree().current_scene.add_child(magic)

	# Muncul 30 pixel di depan Player
	magic.global_position = sprite.global_position + (attack_direction * 30.0)
	magic.direction = attack_direction
	magic.rotation = attack_direction.angle()


# Dipanggil setelah tombol START ADVENTURE ditekan (Opening Story selesai)
func start_moving():
	can_move = true
