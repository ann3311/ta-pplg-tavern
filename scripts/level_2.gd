extends Node2D

@onready var player = $Player

func _ready() -> void:
	print("=== LEVEL 2 JALAN ===")
	for c in get_children():
		if "Enemy" in c.name:
			print(c.name, " | script: ", c.get_script(), " | enemy? ", c.is_in_group("enemy"))
	player.start_moving()
