extends Node2D

@onready var player = $CharacterBody2D

func _ready():
	player.start_moving()
