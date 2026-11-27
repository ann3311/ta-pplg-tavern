class_name PetunjukPopup
extends CanvasLayer

# Ingat selama game berjalan: popup otomatis hanya tampil sekali
static var sudah_tampil: bool = false

@export var tampil_otomatis: bool = true
@export var tampilkan_tombol_bantuan: bool = true

const COL_BG     := Color("#211B24")
const COL_BORDER := Color("#C69B52")
const COL_TEXT   := Color("#F5D58A")
const COL_KEYBG  := Color("#5D4037")
const COL_DESC   := Color("#FFF3D6")

const FONT_PATH := "res://assets/fonts/Poppins-Bold.ttf"

var panel: PanelContainer
var tema: Theme

var root: Control
var help_button: Button
var paused_by_me: bool = false


func _ready() -> void:
	layer = 50
	process_mode = Node.PROCESS_MODE_ALWAYS

	siapkan_font()
	build_ui()
	root.hide()

	if tampilkan_tombol_bantuan:
		build_help_button()

	if tampil_otomatis and not sudah_tampil:
		sudah_tampil = true
		await get_tree().process_frame
		buka()


# =================================
# BUKA / TUTUP
# =================================

func buka() -> void:
	if root.visible:
		return

	if help_button:
		help_button.hide()

	root.show()

	if not get_tree().paused:
		get_tree().paused = true
		paused_by_me = true


func tutup() -> void:
	root.hide()

	if help_button:
		help_button.show()

	if paused_by_me:
		get_tree().paused = false
		paused_by_me = false



func _unhandled_input(event: InputEvent) -> void:
	if root.visible and (event.is_action_pressed("ui_cancel") or event.is_action_pressed("ui_accept")):
		tutup()
		get_viewport().set_input_as_handled()


# =================================
# NAMA TOMBOL DARI INPUT MAP
# =================================
func key_text(action: String) -> String:
	if not InputMap.has_action(action):
		return "?"

	for ev in InputMap.action_get_events(action):
		if ev is InputEventKey:
			var kode = ev.physical_keycode
			if kode == KEY_NONE:
				kode = ev.keycode
			return OS.get_keycode_string(kode)

	return "?"


func keys_text(actions: Array) -> String:
	var parts: Array = []
	for a in actions:
		parts.append(key_text(a))
	return " ".join(parts)


# =================================
# MEMBANGUN TAMPILAN
# =================================

func make_box(bg: Color, border: Color, radius: int, border_w: int) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(border_w)
	s.set_corner_radius_all(radius)
	s.content_margin_left = 14
	s.content_margin_right = 14
	s.content_margin_top = 3
	s.content_margin_bottom = 3
	return s


func make_key_chip(text: String) -> Control:
	var chip := PanelContainer.new()
	chip.add_theme_stylebox_override("panel", make_box(COL_KEYBG, COL_BORDER, 6, 2))
	chip.custom_minimum_size = Vector2(70, 0)
	
	var lbl := Label.new()
	lbl.text = text
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", 15)
	lbl.add_theme_color_override("font_color", COL_TEXT)
	chip.add_child(lbl)

	return chip


func make_desc(text: String) -> Label:
	var lbl := Label.new()
	lbl.text = text
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", 20)
	lbl.add_theme_color_override("font_color", COL_DESC)
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl.custom_minimum_size = Vector2(300, 0)
	return lbl


func build_ui() -> void:
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(root)
	root.theme = tema
	
	# Latar gelap
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.65)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	root.add_child(dim)

	# Tengahkan panel
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(center)

	panel = PanelContainer.new()
	panel.add_theme_stylebox_override("panel", make_box(COL_BG, COL_BORDER, 12, 3))
	center.add_child(panel)
	panel.custom_minimum_size = Vector2(520, 0)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 24)
	margin.add_theme_constant_override("margin_right", 24)
	margin.add_theme_constant_override("margin_top", 8)
	margin.add_theme_constant_override("margin_bottom", 8)
	panel.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 4)
	margin.add_child(vbox)

	# Judul
	var title := Label.new()
	title.text = "PETUNJUK BERMAIN"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 28)
	title.add_theme_color_override("font_color", COL_TEXT)
	vbox.add_child(title)

	vbox.add_child(HSeparator.new())

	# Daftar tombol
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 20)
	grid.add_theme_constant_override("v_separation", 3)
	vbox.add_child(grid)

	var rows := [
		[keys_text(["up", "left", "down", "right"]), "Bergerak"],
		[key_text("interact"), "Interaksi dengan mesin"],
		[key_text("exit"), "Keluar lewat pintu"],
		[key_text("attack"), "Menembak sihir"],
		[key_text("merchant"), "Buka toko merchant"],
	]
	
	for r in rows:
		grid.add_child(make_key_chip(r[0]))
		grid.add_child(make_desc(r[1]))

	vbox.add_child(HSeparator.new())

	# Aturan singkat
	var rules := Label.new()
	rules.text = (
		"• Salah menjawab: nyawa -1. Terkena musuh: energy berkurang.\n"
		+ "• Kumpulkan koin dan kristal, tukar di merchant."
	)
	
	rules.add_theme_font_size_override("font_size", 13)
	rules.add_theme_color_override("font_color", COL_DESC)
	rules.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rules.custom_minimum_size = Vector2(480, 0)
	vbox.add_child(rules)

	# Tombol tutup
	var btn := Button.new()
	btn.text = "Mengerti!"
	btn.custom_minimum_size = Vector2(0, 44)
	btn.add_theme_font_size_override("font_size", 20)
	btn.add_theme_color_override("font_color", Color("#2B1B12"))
	btn.add_theme_color_override("font_hover_color", Color("#2B1B12"))
	btn.add_theme_color_override("font_pressed_color", Color("#2B1B12"))
	btn.add_theme_stylebox_override("normal", make_box(Color("#C69B52"), Color("#F5D58A"), 10, 3))
	btn.add_theme_stylebox_override("hover", make_box(Color("#D8AE63"), Color("#FFE9AF"), 10, 3))
	btn.add_theme_stylebox_override("pressed", make_box(Color("#A98040"), Color("#F5D58A"), 10, 3))
	btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	btn.pressed.connect(tutup)
	vbox.add_child(btn)


func build_help_button() -> void:
	help_button = Button.new()
	help_button.theme = tema
	help_button.text = "?"
	help_button.focus_mode = Control.FOCUS_NONE
	help_button.tooltip_text = "Petunjuk bermain"

	help_button.anchor_left = 1.0
	help_button.anchor_right = 1.0
	help_button.anchor_top = 1.0
	help_button.anchor_bottom = 1.0
	help_button.offset_left = -70
	help_button.offset_right = -20
	help_button.offset_top = -70
	help_button.offset_bottom = -20

	help_button.add_theme_font_size_override("font_size", 26)
	help_button.add_theme_color_override("font_color", COL_TEXT)
	help_button.add_theme_color_override("font_hover_color", Color.WHITE)
	help_button.add_theme_stylebox_override("normal", make_box(COL_BG, COL_BORDER, 25, 3))
	help_button.add_theme_stylebox_override("hover", make_box(COL_KEYBG, COL_BORDER, 25, 3))
	help_button.add_theme_stylebox_override("pressed", make_box(COL_KEYBG, COL_TEXT, 25, 3))
	help_button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	help_button.pressed.connect(buka)

	add_child(help_button)

func siapkan_font() -> void:
	tema = Theme.new()

	if ResourceLoader.exists(FONT_PATH):
		tema.default_font = load(FONT_PATH)
	else:
		print("ERROR: Font tidak ditemukan di ", FONT_PATH)
