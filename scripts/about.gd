extends Control

@onready var profile_popup = $ProfilePopup
@onready var profile_sprite = $ProfilePopup/ProfileSprite
@onready var name_label = $ProfilePopup/NameLabel
@onready var nim_label = $ProfilePopup/NIMLabel
@onready var role_label = $ProfilePopup/RoleLabel

func _ready():
	profile_popup.hide()

func _play(nama_node: String) -> void:
	var s = get_node_or_null(nama_node)
	if s:
		s.play()

func show_profile(character_name: String, character_nim: String, character_role: String, character_sprite: SpriteFrames, flip_character: bool = false):
	_play("SfxAvatar")
	name_label.text = character_name
	nim_label.text = character_nim
	role_label.text = character_role
	profile_sprite.sprite_frames = character_sprite
	profile_sprite.flip_h = flip_character
	profile_sprite.play("default")
	profile_popup.show()

func _on_angel_button_pressed():
	show_profile("Angelina Christiani S.", "240533604052", "Programmer", $CharacterContainer/AngelButton/AnimatedSprite2D.sprite_frames)

func _on_firda_button_pressed():
	show_profile("Firda Aulia Putri D.", "240533608576", "Artist", $CharacterContainer/FirdaButton/AnimatedSprite2D.sprite_frames)

func _on_fitri_button_pressed():
	show_profile("Fitria Nuriana", "240533601867", "Project Level", $CharacterContainer/FitriButton/AnimatedSprite2D.sprite_frames, true)

func _on_dosen_button_pressed():
	show_profile("Harits Ar Rosyid", "198108112009121003", "Dosen Pengampu", $CharacterContainer/DosenButton/AnimatedSprite2D.sprite_frames)

func _on_close_button_pressed():
	profile_popup.hide()

func _on_texture_button_pressed():	
	_play("SfxBack")
	await get_tree().create_timer(0.25).timeout
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
