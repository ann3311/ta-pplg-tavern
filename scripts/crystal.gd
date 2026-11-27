extends Area2D
class_name Crystal # <-- Nama class beda dengan Coin
@export var pickup_sound: AudioStream

# Variabel static khusus crystal
static var total_crystal: int = 0 

func _ready() -> void:
	# Karena pakai Sprite2D, kita gak perlu manggil sprite.play("idle")
	# Langsung hubungkan sinyalnya aja
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if body.name != "Player":
		return
	
	Crystal.total_crystal += 1
	print("Ambil Crystal! Total: ", Crystal.total_crystal)
	Sfx.play(get_tree(), pickup_sound)

	queue_free()
