
extends Panel

@onready var story_title: Label = $StoryTitle
@onready var story_text: Label = $StoryText
@onready var next_button: Button = $NextButton
@onready var next_sound: AudioStreamPlayer2D = get_node("/root/Story/UI/DialoguePanel/NextSound")


var current_page: int = 1


func _ready():
	# Pastikan Player terkunci ketika popup muncul
	var player = get_node_or_null("/root/Story/Player")

	if player:
		player.can_move = false

	_setup_panel()
	_setup_title()
	_setup_text()
	_setup_button()

	next_button.pressed.connect(_on_next_button_pressed)


# =========================
# PANEL STYLE
# =========================
func _setup_panel():
	var panel_style = StyleBoxFlat.new()
	panel_style.bg_color = Color("#211b24")
	panel_style.border_color = Color("#c69b52")
	panel_style.set_border_width_all(3)
	panel_style.set_corner_radius_all(10)

	panel_style.shadow_color = Color(0, 0, 0, 0.7)
	panel_style.shadow_size = 12
	panel_style.shadow_offset = Vector2(0, 6)

	add_theme_stylebox_override("panel", panel_style)


# =========================
# TITLE
# =========================
func _setup_title():
	story_title.position = Vector2(20, 15)
	story_title.size = Vector2(460, 35)

	story_title.text = "TAVERN OF NUMBERS"
	story_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	story_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

	story_title.add_theme_font_size_override("font_size", 23)
	story_title.add_theme_color_override(
		"font_color", Color("#f5d58a")
	)


# =========================
# STORY TEXT
# =========================
func _setup_text():
	story_text.position = Vector2(30, 55)
	story_text.size = Vector2(440, 90)

	story_text.text = "Di sebuah dunia ajaib, tempat angka dan kode dapat menghidupkan segala sesuatu, berdirilah sebuah kedai kecil yang dikenal sebagai Kedai Angka (Tavern of Numbers). Sebuah tempat yang dipenuhi keajaiban, mesin-mesin misterius, dan petualangan yang luar biasa."

	story_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	story_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	story_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	story_text.add_theme_font_size_override("font_size", 13)
	story_text.add_theme_color_override(
		"font_color", Color("#eee5d5")
	)


# =========================
# BUTTON STYLE
# =========================
func _setup_button():
	next_button.position = Vector2(175, 150)
	next_button.size = Vector2(150, 35)

	next_button.text = "NEXT"
	next_button.add_theme_font_size_override("font_size", 14)

	var normal = StyleBoxFlat.new()
	normal.bg_color = Color("#79502f")
	normal.border_color = Color("#e2b65e")
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(6)

	var hover = StyleBoxFlat.new()
	hover.bg_color = Color("#a8753d")
	hover.border_color = Color("#ffe09a")
	hover.set_border_width_all(2)
	hover.set_corner_radius_all(6)

	var pressed = StyleBoxFlat.new()
	pressed.bg_color = Color("#51351f")
	pressed.border_color = Color("#e2b65e")
	pressed.set_border_width_all(2)
	pressed.set_corner_radius_all(6)

	next_button.add_theme_stylebox_override("normal", normal)
	next_button.add_theme_stylebox_override("hover", hover)
	next_button.add_theme_stylebox_override("pressed", pressed)

	next_button.add_theme_color_override(
		"font_color", Color("#fff0cf")
	)


# =========================
# NEXT / START ADVENTURE
# =========================
func _on_next_button_pressed():
	next_sound.play()

	if current_page == 1:
		current_page = 2

		story_title.text = "THE BROKEN SYSTEM"

		story_text.text = "Suatu hari, sebuah kejadian mengerikan terjadi. Sistem sihir di kedai tiba-tiba mengalami kerusakan. Mesin pembuat ramuan berhenti bekerja, brankas pedagang terkunci, dan kekacauan menyebar ke kedai. Seseorang harus menemukan cara memperbaikinya..."

		next_button.text = "START ADVENTURE"

	else:
		var player = get_node_or_null("/root/Story/Player")

		# Hilangkan popup
		get_parent().hide()

		# Aktifkan kembali Player
		if player:
			player.start_moving()
			
