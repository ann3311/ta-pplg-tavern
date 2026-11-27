extends Area2D
class_name HeartCrystal
@export var pickup_sound: AudioStream

# Variabel static buat nyimpen total heart
static var total_heart: int = 0

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if body.name != "Player":
		return
		
	# Cuma nambah counter, gak nambah nyawa
	HeartCrystal.total_heart += 1
	print("Ambil Heart Crystal! Total tersimpan: ", HeartCrystal.total_heart)
	
	Sfx.play(get_tree(), pickup_sound)
	queue_free()
