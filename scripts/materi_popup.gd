class_name MateriPopup
extends CanvasLayer

# Kalau true, game di-pause saat materi terbuka (matikan di menu select_level)
@export var pause_saat_buka: bool = true

const FONT_PATH := "res://assets/fonts/Poppins-Bold.ttf"

const COL_BG     := Color("#211B24")
const COL_BORDER := Color("#C69B52")
const COL_TEXT   := Color("#F5D58A")
const COL_KEYBG  := Color("#5D4037")
const COL_DESC   := Color("#FFF3D6")
const COL_CODEBG := Color("#14101A")
const COL_CODE   := Color("#A5D6A7")

const PANEL_W := 520
const SCROLL_H := 170

# =================================
# ISI MATERI (ubah teks di sini)
# =================================
# Tiap halaman: judul, isi, kode (kode boleh dikosongkan)

var materi := {

	1: [
		{
			"judul": "Operator Aritmatika",
			"isi": "Operator untuk menghitung:\n+  penjumlahan\n-  pengurangan\n*  perkalian\n/  pembagian\n%  sisa bagi (modulus)",
			"kode": "int a = 10;\nint b = 3;\ncout << a + b;   // 13\ncout << a * b;   // 30"
		},
		{
			"judul": "Pembagian dan Sisa Bagi",
			"isi": "Pembagian bilangan bulat menghasilkan bilangan bulat. Operator % memberi sisa dari pembagian.",
			"kode": "cout << 15 / 5;   // 3\ncout << 10 / 3;   // 3\ncout << 10 % 3;   // 1"
		},
		{
			"judul": "Urutan Operasi",
			"isi": "Perkalian, pembagian, dan sisa bagi dihitung lebih dulu daripada penjumlahan dan pengurangan. Kurung () didahulukan.",
			"kode": "int a = 10;\nint b = 3;\ncout << a % b + 5;   // (10 % 3) + 5 = 6\ncout << (2 + 3) * 4;  // 20"
		}
	],

	2: [
		{
			"judul": "Operator Perbandingan",
			"isi": "Operator untuk membandingkan dua nilai:\n>   lebih besar\n<   lebih kecil\n>=  lebih besar atau sama dengan\n<=  lebih kecil atau sama dengan\n==  sama dengan\n!=  tidak sama dengan",
			"kode": ""
		},
		{
			"judul": "Hasilnya Benar atau Salah",
			"isi": "Hasil perbandingan adalah nilai Boolean. Di C++, benar dicetak sebagai 1 dan salah dicetak sebagai 0.",
			"kode": "cout << (10 > 7);    // 1 (benar)\ncout << (20 < 15);   // 0 (salah)\ncout << (8 != 12);   // 1 (benar)"
		},
		{
			"judul": "= dan == Itu Berbeda",
			"isi": "Satu tanda sama dengan (=) berarti mengisi nilai. Dua tanda sama dengan (==) berarti membandingkan.",
			"kode": "int x = 15;          // mengisi nilai\ncout << (x == 15);   // 1 (dibandingkan)"
		}
	],

	3: [
		{
			"judul": "Variabel dan Tipe Data",
			"isi": "Variabel menyimpan data. Pilih tipe data yang sesuai:\nint     bilangan bulat\nstring  teks\nbool    benar (true) atau salah (false)\nchar    satu karakter",
			"kode": "int crystalCount = 8;\nstring nama = \"Core\";\nbool aktif = true;\nchar huruf = 'A';"
		},
		{
			"judul": "Aritmatika dan Perbandingan",
			"isi": "Hasil perhitungan bisa langsung dibandingkan, lalu disimpan ke variabel bool.",
			"kode": "int total = 8 * 12 - 15;   // 81\nbool cukup = total >= 80;  // true"
		},
		{
			"judul": "Operator Logika",
			"isi": "Menggabungkan beberapa kondisi:\n&&  DAN (semua harus benar)\n||  ATAU (salah satu benar)\n!   NOT (membalik hasil)",
			"kode": "cout << (10 > 5 && 5 > 2);   // 1\ncout << (8 < 5 || 10 > 5);   // 1\ncout << !(5 > 8);            // 1"
		},
		{
			"judul": "Struktur if-else",
			"isi": "Program memilih jalan berdasarkan kondisi. Kondisi di dalam if harus bernilai benar atau salah.",
			"kode": "if (total >= 80) {\n    cout << \"AKTIF\";\n}\nelse {\n    cout << \"KURANG\";\n}"
		}
	]
}

# =================================
# VARIABEL
# =================================

var tema: Theme
var root: Control
var panel: PanelContainer
var title_label: Label
var page_label: Label
var body_label: Label
var code_panel: PanelContainer
var code_label: Label
var scroll: ScrollContainer
var prev_btn: Button
var next_btn: Button

var level_now: int = 1
var page_now: int = 0
var paused_by_me: bool = false


func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS

	siapkan_font()
	build_ui()
	root.hide()


# =================================
# BUKA / TUTUP
# =================================

func tampilkan(level: int) -> void:
	if not materi.has(level):
		print("MATERI LEVEL ", level, " BELUM ADA")
		return

	level_now = level
	page_now = 0
	render_page()

	root.show()

	if pause_saat_buka and not get_tree().paused:
		get_tree().paused = true
		paused_by_me = true


func tutup() -> void:
	root.hide()

	if paused_by_me:
		get_tree().paused = false
		paused_by_me = false


func _unhandled_input(event: InputEvent) -> void:
	if root.visible and event.is_action_pressed("ui_cancel"):
		tutup()
		get_viewport().set_input_as_handled()


# =================================
# HALAMAN
# =================================

func render_page() -> void:
	var halaman: Array = materi[level_now]
	var p: Dictionary = halaman[page_now]

	title_label.text = "MATERI LEVEL %d: %s" % [level_now, p["judul"]]
	body_label.text = p["isi"]

	var kode: String = p["kode"]
	code_panel.visible = kode != ""
	code_label.text = kode

	page_label.text = "%d / %d" % [page_now + 1, halaman.size()]

	prev_btn.disabled = page_now == 0
	next_btn.text = "Selesai" if page_now == halaman.size() - 1 else "Berikutnya"

	scroll.scroll_vertical = 0


func _on_prev() -> void:
	if page_now > 0:
		page_now -= 1
		render_page()


func _on_next() -> void:
	var halaman: Array = materi[level_now]

	if page_now >= halaman.size() - 1:
		tutup()
	else:
		page_now += 1
		render_page()


# =================================
# FONT
# =================================

func siapkan_font() -> void:
	tema = Theme.new()

	if ResourceLoader.exists(FONT_PATH):
		tema.default_font = load(FONT_PATH)
	else:
		print("ERROR: Font tidak ditemukan di ", FONT_PATH)


# =================================
# MEMBANGUN TAMPILAN
# =================================

func make_box(bg: Color, border: Color, radius: int, border_w: int) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(border_w)
	s.set_corner_radius_all(radius)
	s.content_margin_left = 10
	s.content_margin_right = 10
	s.content_margin_top = 4
	s.content_margin_bottom = 4
	return s


func make_button(teks: String, bg: Color, border: Color, font_color: Color) -> Button:
	var b := Button.new()
	b.text = teks
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(110, 30)
	b.add_theme_font_size_override("font_size", 13)
	b.add_theme_color_override("font_color", font_color)
	b.add_theme_color_override("font_hover_color", font_color)
	b.add_theme_color_override("font_pressed_color", font_color)
	b.add_theme_color_override("font_disabled_color", Color(font_color, 0.4))
	b.add_theme_stylebox_override("normal", make_box(bg, border, 8, 2))
	b.add_theme_stylebox_override("hover", make_box(bg.lightened(0.15), border, 8, 2))
	b.add_theme_stylebox_override("pressed", make_box(bg.darkened(0.2), border, 8, 2))
	b.add_theme_stylebox_override("disabled", make_box(bg.darkened(0.4), border.darkened(0.5), 8, 2))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	return b


func build_ui() -> void:
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.theme = tema
	add_child(root)

	# Latar gelap (menahan klik ke belakang)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.7)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	root.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(center)

	panel = PanelContainer.new()
	panel.custom_minimum_size = Vector2(PANEL_W, 0)
	panel.add_theme_stylebox_override("panel", make_box(COL_BG, COL_BORDER, 12, 3))
	center.add_child(panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 18)
	margin.add_theme_constant_override("margin_right", 18)
	margin.add_theme_constant_override("margin_top", 8)
	margin.add_theme_constant_override("margin_bottom", 8)
	panel.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 6)
	margin.add_child(vbox)

	# Baris judul + tombol tutup
	var head := HBoxContainer.new()
	vbox.add_child(head)

	title_label = Label.new()
	title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.add_theme_font_size_override("font_size", 16)
	title_label.add_theme_color_override("font_color", COL_TEXT)
	head.add_child(title_label)

	var close_btn := make_button("X", Color("#A23B3B"), Color("#FF8A80"), Color.WHITE)
	close_btn.custom_minimum_size = Vector2(32, 28)
	close_btn.pressed.connect(tutup)
	head.add_child(close_btn)

	vbox.add_child(HSeparator.new())

	# Area isi (bisa di-scroll)
	scroll = ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(PANEL_W - 36, SCROLL_H)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	vbox.add_child(scroll)

	var content := VBoxContainer.new()
	content.custom_minimum_size = Vector2(PANEL_W - 60, 0)
	content.add_theme_constant_override("separation", 8)
	scroll.add_child(content)

	body_label = Label.new()
	body_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body_label.add_theme_font_size_override("font_size", 13)
	body_label.add_theme_color_override("font_color", COL_DESC)
	content.add_child(body_label)

	code_panel = PanelContainer.new()
	code_panel.add_theme_stylebox_override("panel", make_box(COL_CODEBG, COL_KEYBG, 8, 2))
	content.add_child(code_panel)

	code_label = Label.new()
	code_label.add_theme_font_size_override("font_size", 12)
	code_label.add_theme_color_override("font_color", COL_CODE)
	code_panel.add_child(code_label)

	vbox.add_child(HSeparator.new())

	# Navigasi halaman
	var nav := HBoxContainer.new()
	vbox.add_child(nav)

	prev_btn = make_button("Kembali", COL_KEYBG, COL_BORDER, COL_DESC)
	prev_btn.pressed.connect(_on_prev)
	nav.add_child(prev_btn)

	page_label = Label.new()
	page_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	page_label.add_theme_font_size_override("font_size", 13)
	page_label.add_theme_color_override("font_color", COL_TEXT)
	nav.add_child(page_label)

	next_btn = make_button("Berikutnya", Color("#C69B52"), Color("#F5D58A"), Color("#2B1B12"))
	next_btn.pressed.connect(_on_next)
	nav.add_child(next_btn)
