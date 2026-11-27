
extends CharacterBody2D

# =====================================
# NODE REFERENCES
# =====================================

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var interaction_area: Area2D = $InteractionArea

@onready var prompt: Label = get_node("/root/Story/UI/Prompt")

@onready var dialogue_panel: Panel = get_node("/root/Story/UI/DialoguePanel")
@onready var character_name: Label = get_node("/root/Story/UI/DialoguePanel/CharacterName")
@onready var dialogue_text: Label = get_node("/root/Story/UI/DialoguePanel/DialogueText")
@onready var next_button: Button = get_node("/root/Story/UI/DialoguePanel/NextButton")

@onready var keeper_portrait: Sprite2D = get_node("/root/Story/UI/KeeperPotrait")
@onready var next_sound: AudioStreamPlayer2D = get_node("/root/Story/UI/DialoguePanel/NextSound")
# =====================================
# VARIABLES
# =====================================

var player_near: bool = false
var dialogue_open: bool = false
var dialogue_page: int = 0

var prompt_time: float = 0.0
var prompt_start_position: Vector2


# =====================================
# DIALOGUE CONTENT
# =====================================

# =====================================
# DIALOGUE CONTENT
# =====================================

var dialogues: Array[String] = [
	"Ah, seorang petualang! Selamat datang di Tavern of Numbers. Silakan masuk, tempat ini biasanya selalu ramai dikunjungi para pengelana.",

	"Namun, sepertinya kedatanganmu terjadi pada waktu yang kurang tepat. Sudah beberapa hari ini tavern kami mengalami masalah yang cukup serius.",

	"Sistem sihir yang mengendalikan seluruh mesin di tavern tiba-tiba mengalami kerusakan. Angka-angka menjadi kacau, mesin berhenti bekerja, dan beberapa ruangan bahkan tidak bisa diakses.",

	"Aku sudah mencoba memperbaikinya sendiri, tetapi masalahnya jauh lebih rumit dari yang kubayangkan. Sepertinya seseorang dengan kemampuan memahami kode dibutuhkan untuk mengatasi kekacauan ini.",

	"Jadi, bagaimana, petualang? Maukah kamu membantuku memperbaiki sistem sihir tavern ini dan mengembalikan semuanya seperti semula? Aku akan sangat berterima kasih jika kamu bersedia membantu!"
]


# =====================================
# READY
# =====================================

func _ready() -> void:

	# NPC tetap muncul sejak awal
	sprite.play("idle")

	# Setup UI
	setup_prompt()
	setup_dialogue_layout()
	setup_dialogue_style()

	# Sembunyikan elemen interaksi saat awal
	prompt.hide()
	dialogue_panel.hide()
	keeper_portrait.hide()

	# Nama karakter
	character_name.text = "TAVERN KEEPER"

	# Hubungkan tombol Next
	if not next_button.pressed.is_connected(_on_next_pressed):
		next_button.pressed.connect(_on_next_pressed)

	# Hubungkan area interaksi
	if not interaction_area.body_entered.is_connected(_on_body_entered):
		interaction_area.body_entered.connect(_on_body_entered)

	if not interaction_area.body_exited.is_connected(_on_body_exited):
		interaction_area.body_exited.connect(_on_body_exited)


# =====================================
# PROMPT SETUP
# =====================================

func setup_prompt() -> void:

	prompt.text = "I  TALK"
	prompt.size = Vector2(115, 32)

	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

	prompt.add_theme_color_override("font_color", Color("#F5D58A"))
	prompt.add_theme_font_size_override("font_size", 14)

	var style := StyleBoxFlat.new()

	style.bg_color = Color("#211B24")
	style.border_color = Color("#C69B52")

	style.set_border_width_all(1)
	style.set_corner_radius_all(6)

	prompt.add_theme_stylebox_override("normal", style)

	prompt.mouse_filter = Control.MOUSE_FILTER_IGNORE

	prompt_start_position = prompt.position


# =====================================
# DIALOGUE LAYOUT
# =====================================

func setup_dialogue_layout() -> void:

	# Panel dialog
	dialogue_panel.position = Vector2(90, 225)
	dialogue_panel.size = Vector2(500, 115)
	dialogue_panel.z_index = 1

	# Nama karakter
	character_name.position = Vector2(90, 12)
	character_name.size = Vector2(350, 22)

	# Teks dialog
	dialogue_text.position = Vector2(90, 30)
	dialogue_text.size = Vector2(350, 48)

	dialogue_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialogue_text.vertical_alignment = VERTICAL_ALIGNMENT_TOP

	# Tombol
	next_button.position = Vector2(395, 85)
	next_button.size = Vector2(85, 22)

	# Portrait NPC
	# Ukuran mengikuti pengaturan Inspector
	keeper_portrait.position = Vector2(95, 265)
	keeper_portrait.z_index = 2


# =====================================
# DIALOGUE STYLE
# =====================================

func setup_dialogue_style() -> void:

	var panel_style := StyleBoxFlat.new()

	panel_style.bg_color = Color("#211B24")
	panel_style.border_color = Color("#C69B52")

	panel_style.set_border_width_all(2)
	panel_style.set_corner_radius_all(5)

	dialogue_panel.add_theme_stylebox_override("panel", panel_style)

	# Nama karakter
	character_name.add_theme_color_override(
		"font_color",
		Color("#F5D58A")
	)

	character_name.add_theme_font_size_override("font_size", 12)

	# Teks dialog
	dialogue_text.add_theme_color_override(
		"font_color",
		Color("#EEE5D5")
	)

	dialogue_text.add_theme_font_size_override("font_size", 10)

	# Tombol
	next_button.text = "NEXT  >"

	next_button.add_theme_font_size_override("font_size", 9)

	next_button.add_theme_color_override(
		"font_color",
		Color("#F5D58A")
	)


# =====================================
# PROCESS
# =====================================

func _process(delta: float) -> void:

	# Animasi prompt
	if player_near and not dialogue_open:

		prompt_time += delta

		prompt.position.y = prompt_start_position.y + sin(prompt_time * 3.0) * 4.0

	# Tekan E untuk membuka dialog
	if player_near and not dialogue_open:

		if Input.is_action_just_pressed("interact"):

			open_dialogue()


# =====================================
# OPEN DIALOGUE
# =====================================

func open_dialogue() -> void:

	dialogue_open = true
	dialogue_page = 0

	prompt.hide()

	# Portrait dan panel muncul saat E ditekan
	keeper_portrait.show()
	dialogue_panel.show()

	show_dialogue_page()


# =====================================
# SHOW DIALOGUE PAGE
# =====================================

func show_dialogue_page() -> void:

	dialogue_text.text = dialogues[dialogue_page]

	if dialogue_page == dialogues.size() - 1:

		next_button.text = "FINISH  >"

	else:

		next_button.text = "NEXT  >"


# =====================================
# NEXT BUTTON
# =====================================

func _on_next_pressed() -> void:
	next_sound.play()

	if not dialogue_open:
		return

	dialogue_page += 1

	if dialogue_page >= dialogues.size():

		close_dialogue()

	else:

		show_dialogue_page()


# =====================================
# CLOSE DIALOGUE
# =====================================

func close_dialogue() -> void:

	dialogue_open = false

	dialogue_panel.hide()
	keeper_portrait.hide()

	if player_near:
		prompt.show()


# =====================================
# PLAYER ENTER AREA
# =====================================

func _on_body_entered(body: Node2D) -> void:

	if body.name == "Player":

		player_near = true

		if not dialogue_open:
			prompt.show()


# =====================================
# PLAYER EXIT AREA
# =====================================

func _on_body_exited(body: Node2D) -> void:

	if body.name == "Player":

		player_near = false

		prompt.hide()

		if dialogue_open:
			close_dialogue()
