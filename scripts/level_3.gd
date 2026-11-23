extends Node2D

const MERCHANT_UI := preload("res://scenes/merchant_exchange.tscn")
var merchant_ui: Node = null

@onready var player = find_child("Player", true, false)

func _ready() -> void:
	if player:
		player.start_moving()
	else:
		print("Player tidak ditemukan!")


func _unhandled_input(event: InputEvent) -> void:
	# BUKA MERCHANT (tombol I)
	if event.is_action_pressed("merchant") and merchant_ui == null and not get_tree().paused:
		buka_merchant()
		get_viewport().set_input_as_handled()


func buka_merchant() -> void:
	merchant_ui = MERCHANT_UI.instantiate()
	merchant_ui.tree_exiting.connect(_on_merchant_closed)
	add_child(merchant_ui)
	get_tree().paused = true


func _on_merchant_closed() -> void:
	merchant_ui = null
	if is_inside_tree():
		get_tree().paused = false
