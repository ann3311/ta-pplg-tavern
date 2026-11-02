
extends Control

@onready var profile_popup = $ProfilePopup
@onready var profile_sprite = $ProfilePopup/ProfileSprite
@onready var name_label = $ProfilePopup/NameLabel
@onready var role_label = $ProfilePopup/RoleLabel

func _ready():
	profile_popup.hide()

func show_profile(character_name: String, character_role: String):
	name_label.text = character_name
	role_label.text = character_role
	profile_popup.show()

func _on_angel_button_pressed():
	show_profile("Angel", "Programmer")
