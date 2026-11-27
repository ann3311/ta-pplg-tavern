extends Area2D
class_name Coin

enum Type { SMALL, GOLD }
@export var coin_type: Type = Type.SMALL

static var small_coin: int = 0
static var gold_coin: int = 0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@export var pickup_sound: AudioStream

func _ready() -> void:
	sprite.play("idle")
	body_entered.connect(_on_body_entered)
	

func _on_body_entered(body: Node2D) -> void:
	if body.name != "Player":
		return
	
	if coin_type == Type.SMALL:
		Coin.small_coin += 1
		# Tambahin ini biar tau nama nodenya
		print("Ambil SMALL coin dari: ", name, " | Total: ", Coin.small_coin)
	else:
		Coin.gold_coin += 1
		# Tambahin ini biar tau nama nodenya
		print("Ambil GOLD coin dari: ", name, " | Total: ", Coin.gold_coin)
	
	Sfx.play(get_tree(), pickup_sound)
	queue_free()
