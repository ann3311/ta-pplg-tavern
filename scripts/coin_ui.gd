extends CanvasLayer

@onready var small_label: Label = $HBoxContainer/smallcoinLabel

# Path file scene yang BOLEH menampilkan HUD koin
const SCENE_LEVEL := [
	"res://scenes/level_1.tscn",
	"res://scenes/level_2.tscn",
	"res://scenes/level_3.tscn",
]


func _process(_delta: float) -> void:
	var scene := get_tree().current_scene
	visible = scene != null and scene.scene_file_path in SCENE_LEVEL

	if small_label.text != str(Coin.small_coin):
		small_label.text = str(Coin.small_coin)
