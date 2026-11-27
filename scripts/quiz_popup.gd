extends Control

# =================================
# NODE
# =================================

@onready var scroll_container: ScrollContainer = $MarginContainer/VBoxContainer/ScrollContainer
@onready var question_label: RichTextLabel = $MarginContainer/VBoxContainer/ScrollContainer/ContentBox/QuestionLabel
@onready var code_label: RichTextLabel = $MarginContainer/VBoxContainer/ScrollContainer/ContentBox/CodeLabel

@onready var answer_container = $MarginContainer/VBoxContainer/AnswerContainer
@onready var answer_a = $MarginContainer/VBoxContainer/AnswerContainer/AnswerA
@onready var answer_b = $MarginContainer/VBoxContainer/AnswerContainer/AnswerB
@onready var answer_c = $MarginContainer/VBoxContainer/AnswerContainer/AnswerC
@onready var answer_d = $MarginContainer/VBoxContainer/AnswerContainer/AnswerD

@onready var answer_input = $MarginContainer/VBoxContainer/AnswerInput

@onready var true_false_container = $MarginContainer/VBoxContainer/TrueFalseContainer
@onready var button_true = $MarginContainer/VBoxContainer/TrueFalseContainer/ButtonTrue
@onready var button_false = $MarginContainer/VBoxContainer/TrueFalseContainer/ButtonFalse

@onready var next_button = $MarginContainer/VBoxContainer/NextButton

@onready var feedback_label: Label = $Control/FeedbackLabel
@onready var content_box: VBoxContainer = $MarginContainer/VBoxContainer/ScrollContainer/ContentBox

@onready var close_button = $CloseButton


# =================================
# VARIABEL
# =================================

var current_question = 0
var selected_answer = ""
var score = 0

var current_machine: Area2D = null

var awaiting_close = false
var answer_processing = false

var popup_session = 0   # penanda sesi popup, mencegah timer nyasar

var player: CharacterBody2D = null

var feedback_tween: Tween = null

var paused_by_quiz: bool = false

# =================================
# UKURAN FONT
# =================================

const QUESTION_FONT_SIZE = 19
const CODE_FONT_SIZE = 17

const SUCCESS_TITLE_FONT_SIZE = 22
const SUCCESS_CODE_FONT_SIZE = 19

const POPPINS_BOLD = preload("res://assets/fonts/Poppins-Bold.ttf")
const POPPINS_LIGHT = preload("res://assets/fonts/Poppins-Light.ttf")

# =================================
# PALET WARNA (ubah di sini kalau mau ganti tema)
# =================================

const COL_BTN_BASE   := Color("#5D4037")   # coklat tua
const COL_BTN_BORDER := Color("#C69B52")   # emas
const COL_BTN_TEXT   := Color("#FFF3D6")   # krem terang

const COL_TRUE_BASE  := Color("#3E7C45")   # hijau
const COL_FALSE_BASE := Color("#A23B3B")   # merah

const COL_NEXT_BASE  := Color("#C69B52")   # emas
const COL_NEXT_TEXT  := Color("#2B1B12")   # coklat gelap

const COL_OK_BASE    := Color("#2E7D32")
const COL_OK_BORDER  := Color("#A5D6A7")
const COL_BAD_BASE   := Color("#B71C1C")
const COL_BAD_BORDER := Color("#FF8A80")

const BUTTON_FONT_SIZE = 18
const FEEDBACK_FONT_SIZE = 18
const CONTROL_HEIGHT = 40


# =================================
# PENGATURAN FEEDBACK
# =================================

const FEEDBACK_SIZE := Vector2(340, 46)   # ukuran panel feedback
const FEEDBACK_OFFSET_Y := 6.0            # jarak dari atas area soal (makin besar = makin naik)
const FEEDBACK_HOLD_OK := 0.8             # lama tampil saat benar (detik)
const FEEDBACK_HOLD_BAD := 1.2            # lama tampil saat salah (detik)


# =================================
# DAFTAR SOAL
# =================================

var questions = [

	# ===== LEVEL 1: THE BROKEN POTION MACHINE =====

	{
		"code": "int a = 10;\nint b = 3;\ncout << a % b + 5;",
		"question": "Berapakah output program tersebut?",
		"type": "multiple",
		"answers": ["A. 6", "B. 7", "C. 8", "D. 9"],
		"correct": "A. 6"
	},

	{
		"code": "int a = 15;\nint b = 5;\ncout << a ___ b;",
		"question": "Output yang diinginkan adalah 3.\nTuliskan operator yang tepat untuk mengisi bagian kosong!",
		"type": "input",
		"correct": "/"
	},

	{
		"code": "int x = 6;\nint y = 4;\nint z = 2;\ncout << x * y - z;",
		"question": "Tuliskan hasil output program tersebut!",
		"type": "input",
		"correct": "22"
	},

	{
		"code": "int a = 8;\nint b = 2;\ncout << a / b + 3;",
		"question": "\"Output dari program tersebut adalah 7.\"\nApakah pernyataan tersebut benar atau salah?",
		"type": "true_false",
		"correct": "Benar"
	},


	# ===== LEVEL 2: THE MERCHANT'S LOCKED VAULT =====

	{
		"code": "int a = 10;\nint b = 7;\ncout << (a > b);",
		"question": "Berapakah output program tersebut?",
		"type": "multiple",
		"answers": ["A. 0", "B. 1", "C. 7", "D. 10"],
		"correct": "B. 1"
	},

	{
		"code": "int x = 15;\nint y = 15;\ncout << (x _ y);",
		"question": "Output yang diinginkan adalah 1. Tuliskan operator yang tepat untuk mengisi bagian kosong!",
		"type": "input",
		"correct": "=="
	},

	{
		"code": "int a = 8;\nint b = 12;\ncout << (a != b);",
		"question": "Tuliskan hasil output program tersebut!",
		"type": "input",
		"correct": "1"
	},

	{
		"code": "int x = 20;\nint y = 15;\ncout << (x < y);",
		"question": "\"Output dari program tersebut adalah 1.\"\nApakah pernyataan tersebut benar atau salah?",
		"type": "true_false",
		"correct": "Salah"
	},


	# ===== LEVEL 3: THE CORE SYSTEM CHAMBER (HARD - CERITA BERSAMBUNG) =====
	# Data cerita: 8 kristal, 12 energi per kristal, 15 energi hilang, minimum 80

	# CHECKPOINT 1 (nomor soal 8): Data Recovery Terminal - pilihan ganda
	{
		"question": "[b]TERMINAL 1/4 — Data Recovery[/b]\nSistem kehilangan data jumlah kristal. Berdasarkan catatan, terdapat 8 kristal.\nVariabel C++ manakah yang tepat untuk menyimpan jumlah kristal?",
		"code": "// Catatan: jumlah kristal = 8 (bilangan bulat)\n// Nama variabel: crystalCount",
		"type": "multiple",
		"answers": [
			"A. string",
			"B. int",
			"C. bool",
			"D. char"
		],
		"correct": "B. int"
	},

	# CHECKPOINT 2 (nomor soal 9): Energy Calculation Terminal - menghitung
	{
		"question": "[b]TERMINAL 2/4 — Energy Calculation[/b]\nTerdapat 8 kristal dengan energi masing-masing 12. Namun, 15 energi hilang akibat kerusakan.\nBerapa total energi yang tersisa? Tulis angkanya saja!",
		"code": "int crystalCount = 8;\nint crystalEnergy = 12;\nint lostEnergy = 15;\n\n// totalEnergy = (crystalCount * crystalEnergy) - lostEnergy",
		"hint": "Kerjakan perkalian dulu, baru dikurangi.",
		"type": "input",
		"correct": "81"
	},

	# CHECKPOINT 3 (nomor soal 10): Energy Verification Terminal - melengkapi operator
	{
		"question": "[b]TERMINAL 3/4 — Energy Verification[/b]\nCore System membutuhkan minimal 80 energi, sedangkan total energi yang tersedia adalah 81.\nPilih operator perbandingan yang tepat untuk mengisi bagian kosong!",
		"code": "int totalEnergy = 81;\nint minimumEnergy = 80;\n\nbool isEnergyEnough = totalEnergy ___ minimumEnergy;",
		"hint": "Energi harus lebih besar dari ATAU sama dengan minimum.",
		"type": "multiple",
		"answers": ["A. >", "B. <", "C. >=", "D. =="],
		"correct": "C. >="
	},

	# CHECKPOINT 4 (nomor soal 11): Core Activation Terminal - menulis kode
	{
		"question": "[b]TERMINAL 4/4 — Core Activation[/b]\nGabungkan hasil tiga terminal sebelumnya untuk mengaktifkan Core System. Core harus menyala jika energi mencukupi.\nTulis kondisi yang tepat untuk mengisi bagian kosong pada if!",
		"code": "int totalEnergy = 81;\nint minimumEnergy = 80;\n\nbool isEnergyEnough = totalEnergy >= minimumEnergy;\n\nif (__________) {\n    cout << \"CORE SYSTEM ACTIVATED!\";\n}\nelse {\n    cout << \"INSUFFICIENT ENERGY!\";\n}",
		"hint": "Gunakan variabel bool yang sudah dibuat.",
		"type": "code",
		"accepted": [
			"isEnergyEnough",
			"isEnergyEnough == true",
			"totalEnergy >= minimumEnergy",
			"(isEnergyEnough)",
			"(totalEnergy >= minimumEnergy)"
		]
	}

]


# =================================
# READY
# =================================

func _ready():

	hide()

	feedback_label.hide()
	feedback_label.add_theme_font_override("font", POPPINS_BOLD)
	feedback_label.add_theme_font_size_override("font_size", 18)

	# AKTIFKAN BBCode
	question_label.bbcode_enabled = true
	code_label.bbcode_enabled = true

	# TERAPKAN FONT POPPINS PADA SOAL DAN KODE
	apply_quiz_font(question_label)

	# HUBUNGKAN TOMBOL JAWAB
	next_button.pressed.connect(_on_next_button_pressed)
	answer_input.text_submitted.connect(_on_input_submitted)

	# HUBUNGKAN PILIHAN GANDA
	answer_a.pressed.connect(func(): check_answer(answer_a.text))
	answer_b.pressed.connect(func(): check_answer(answer_b.text))
	answer_c.pressed.connect(func(): check_answer(answer_c.text))
	answer_d.pressed.connect(func(): check_answer(answer_d.text))

	# HUBUNGKAN BENAR ATAU SALAH
	button_true.pressed.connect(func(): check_answer("Benar"))
	button_false.pressed.connect(func(): check_answer("Salah"))

	# HUBUNGKAN TOMBOL CLOSE
	if not close_button.pressed.is_connected(_on_close_button_pressed):
		close_button.pressed.connect(_on_close_button_pressed)

	# Pengaturan scroll
	scroll_container.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll_container.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	style_scrollbar()

	# Percantik tampilan
	reset_button_styles()
	style_input(false)

	print("QUIZ POPUP SIAP!")

	player = get_tree().current_scene.get_node_or_null("Player")

	if player == null:
		print("ERROR: NODE PLAYER TIDAK DITEMUKAN!")

# =================================
# PENGECEKAN JAWABAN
# =================================

# Soal yang jawabannya diketik pemain
func is_text_type(q: Dictionary) -> bool:
	return q["type"] == "input" or q["type"] == "code"


# Rapikan kode C++: buang spasi/tab/enter, dan ';' atau '{' di akhir
func normalize_code(s: String) -> String:

	var r = s.replace(" ", "").replace("\t", "").replace("\n", "").replace("\r", "")

	while r.ends_with(";") or r.ends_with("{"):
		r = r.substr(0, r.length() - 1)

	return r


func is_answer_correct(q: Dictionary, answer: String) -> bool:

	if q["type"] == "code":

		var user_code = normalize_code(answer)

		if user_code.is_empty():
			return false

		for ok in q["accepted"]:
			if user_code == normalize_code(str(ok)):
				return true

		return false

	return answer.to_lower() == str(q["correct"]).to_lower()


func _on_input_submitted(_text: String):

	if answer_input.visible and not awaiting_close:
		submit_answer()

# =================================
# FUNGSI STYLING
# =================================

func make_box(bg: Color, border: Color, radius: int = 10, border_w: int = 3) -> StyleBoxFlat:

	var s := StyleBoxFlat.new()

	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(border_w)
	s.set_corner_radius_all(radius)

	s.content_margin_left = 14
	s.content_margin_right = 14
	s.content_margin_top = 6
	s.content_margin_bottom = 6

	s.shadow_color = Color(0, 0, 0, 0.35)
	s.shadow_size = 4
	s.shadow_offset = Vector2(0, 3)

	return s


# Scrollbar senada tema coklat-emas
func style_scrollbar():

	var vbar = scroll_container.get_v_scroll_bar()

	var grabber = StyleBoxFlat.new()
	grabber.bg_color = COL_BTN_BORDER
	grabber.set_corner_radius_all(4)

	var track = StyleBoxFlat.new()
	track.bg_color = Color(0.36, 0.25, 0.22, 0.25)
	track.set_corner_radius_all(4)

	vbar.add_theme_stylebox_override("grabber", grabber)
	vbar.add_theme_stylebox_override("grabber_highlight", grabber)
	vbar.add_theme_stylebox_override("grabber_pressed", grabber)
	vbar.add_theme_stylebox_override("scroll", track)


func style_button(btn: Button, base: Color, border: Color, text_color: Color):

	btn.add_theme_stylebox_override("normal", make_box(base, border))
	btn.add_theme_stylebox_override("hover", make_box(base.lightened(0.18), border.lightened(0.25)))
	btn.add_theme_stylebox_override("pressed", make_box(base.darkened(0.2), border))
	btn.add_theme_stylebox_override("disabled", make_box(base.darkened(0.4), border.darkened(0.4)))
	btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())

	btn.add_theme_color_override("font_color", text_color)
	btn.add_theme_color_override("font_hover_color", text_color)
	btn.add_theme_color_override("font_pressed_color", text_color)
	btn.add_theme_color_override("font_focus_color", text_color)

	btn.add_theme_font_size_override("font_size", BUTTON_FONT_SIZE)

	btn.custom_minimum_size.y = CONTROL_HEIGHT
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND


# Kembalikan semua tombol ke warna normal
func reset_button_styles():

	for btn in [answer_a, answer_b, answer_c, answer_d]:
		style_button(btn, COL_BTN_BASE, COL_BTN_BORDER, COL_BTN_TEXT)

	style_button(button_true, COL_TRUE_BASE, COL_OK_BORDER, Color.WHITE)
	style_button(button_false, COL_FALSE_BASE, COL_BAD_BORDER, Color.WHITE)

	style_button(next_button, COL_NEXT_BASE, Color("#F5D58A"), COL_NEXT_TEXT)


func style_input(is_error: bool):

	var border = COL_BAD_BORDER if is_error else COL_BTN_BORDER
	var bg = Color("#FFF3D6")

	if is_error:
		bg = Color("#FFD9D6")

	var normal = make_box(bg, border, 8, 3)
	var focus = make_box(bg, border.lightened(0.2), 8, 3)

	answer_input.add_theme_stylebox_override("normal", normal)
	answer_input.add_theme_stylebox_override("focus", focus)

	answer_input.add_theme_color_override("font_color", Color("#3E2723"))
	answer_input.add_theme_color_override("font_placeholder_color", Color("#8D6E63"))
	answer_input.add_theme_color_override("caret_color", Color("#3E2723"))
	answer_input.add_theme_font_size_override("font_size", BUTTON_FONT_SIZE)

	answer_input.alignment = HORIZONTAL_ALIGNMENT_CENTER
	answer_input.custom_minimum_size.y = CONTROL_HEIGHT


# Cari tombol berdasarkan teks jawaban yang dipilih
func get_answer_button(answer: String) -> Button:

	for btn in [answer_a, answer_b, answer_c, answer_d]:
		if btn.text == answer:
			return btn

	if answer == "Benar":
		return button_true

	if answer == "Salah":
		return button_false

	return null


# Warnai tombol yang dipilih: hijau (benar) atau merah (salah)
func mark_button(btn: Button, is_correct: bool):

	if btn == null:
		return

	if is_correct:
		style_button(btn, COL_OK_BASE, COL_OK_BORDER, Color.WHITE)
	else:
		style_button(btn, COL_BAD_BASE, COL_BAD_BORDER, Color.WHITE)


# =================================
# FEEDBACK (MUNCUL DI ATAS AREA SOAL, HILANG OTOMATIS)
# =================================

func hide_feedback():

	if feedback_tween:
		feedback_tween.kill()

	feedback_label.hide()


func show_feedback(text: String, is_correct: bool):

	if feedback_tween:
		feedback_tween.kill()

	var bg = COL_OK_BASE if is_correct else COL_BAD_BASE
	var border = COL_OK_BORDER if is_correct else COL_BAD_BORDER
	var hold = FEEDBACK_HOLD_OK if is_correct else FEEDBACK_HOLD_BAD

	feedback_label.text = text
	feedback_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	feedback_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	feedback_label.autowrap_mode = TextServer.AUTOWRAP_OFF

	feedback_label.add_theme_stylebox_override("normal", make_box(bg, border, 10, 3))
	feedback_label.add_theme_color_override("font_color", Color.WHITE)
	feedback_label.add_theme_color_override("font_color", Color.WHITE)

	# Menggunakan font Poppins Bold
	feedback_label.add_theme_font_override("font", POPPINS_BOLD)
	feedback_label.add_theme_font_size_override("font_size", FEEDBACK_FONT_SIZE)
	feedback_label.add_theme_font_size_override("font_size", FEEDBACK_FONT_SIZE)

	# Selalu tampil di depan elemen lain
	feedback_label.z_index = 100

	# Ukuran panel
	feedback_label.custom_minimum_size = FEEDBACK_SIZE
	feedback_label.size = FEEDBACK_SIZE

	# POSISI: tepat di atas area soal, rata tengah
	var center_x = scroll_container.global_position.x + scroll_container.size.x / 2.0
	var top_y = scroll_container.global_position.y

	feedback_label.global_position = Vector2(
		center_x - FEEDBACK_SIZE.x / 2.0,
		top_y - FEEDBACK_SIZE.y - FEEDBACK_OFFSET_Y
	)

	var base_x = feedback_label.position.x

	feedback_label.modulate.a = 0.0
	feedback_label.show()

	feedback_tween = create_tween()
	feedback_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)

	# Fade in
	feedback_tween.tween_property(feedback_label, "modulate:a", 1.0, 0.15)

	# Getar kalau salah
	if not is_correct:
		feedback_tween.tween_property(feedback_label, "position:x", base_x + 8, 0.05)
		feedback_tween.tween_property(feedback_label, "position:x", base_x - 8, 0.05)
		feedback_tween.tween_property(feedback_label, "position:x", base_x + 5, 0.05)
		feedback_tween.tween_property(feedback_label, "position:x", base_x, 0.05)

	# Tahan sebentar, lalu fade out dan sembunyikan
	feedback_tween.tween_interval(hold)
	feedback_tween.tween_property(feedback_label, "modulate:a", 0.0, 0.3)
	feedback_tween.tween_callback(feedback_label.hide)


# =================================
# PENGATURAN FONT SOAL KUIS
# =================================

func apply_quiz_font(label: RichTextLabel) -> void:

	# Tulisan normal
	label.add_theme_font_override("normal_font", POPPINS_BOLD)

	# Tulisan tebal
	label.add_theme_font_override("bold_font", POPPINS_BOLD)

	# Tulisan miring
	label.add_theme_font_override("italics_font", POPPINS_LIGHT)

	# Tulisan tebal dan miring
	label.add_theme_font_override("bold_italics_font", POPPINS_BOLD)

	# Font kode
	label.add_theme_font_override("mono_font", POPPINS_LIGHT)



# =================================
# ATUR UKURAN FONT (SEMUA VARIAN)
# =================================

func apply_font_size(label: RichTextLabel, size: int):

	label.add_theme_font_size_override("normal_font_size", size)
	label.add_theme_font_size_override("bold_font_size", size)
	label.add_theme_font_size_override("italics_font_size", size)
	label.add_theme_font_size_override("bold_italics_font_size", size)
	label.add_theme_font_size_override("mono_font_size", size)


func reset_font_size():

	apply_font_size(question_label, QUESTION_FONT_SIZE)
	apply_font_size(code_label, CODE_FONT_SIZE)


# =================================
# MEMBUKA SOAL
# =================================

func show_question(question_index: int, machine: Area2D):

	if question_index < 0 or question_index >= questions.size():
		print("ERROR: Nomor soal tidak tersedia: ", question_index)
		return

	popup_session += 1

	current_question = question_index
	current_machine = machine

	score = 0

	awaiting_close = false
	answer_processing = false

	show()
	pause_game()

	# Tunggu 1 frame supaya ukuran container sudah dihitung
	await get_tree().process_frame

	# Paksa lebar isi mengikuti lebar area scroll
	content_box.custom_minimum_size.x = scroll_container.size.x - 12

	show_current_question()


# =================================
# MENAMPILKAN SOAL
# =================================

func show_current_question():

	var q = questions[current_question]

	hide_feedback()

	# Reset warna tombol & kolom isian tiap soal
	reset_button_styles()
	style_input(false)

	# RESET FONT SETIAP MEMBUKA SOAL
	reset_font_size()

	# RESET PERATAAN
	question_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	code_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT

	# PERTANYAAN (tanpa judul)
	question_label.text = (
		"[center]"
		+ "[color=#3E2723]"
		+ "[font_size=" + str(QUESTION_FONT_SIZE) + "]"
		+ q["question"]
		+ "[/font_size]"
		+ "[/color]"
		+ "[/center]"
	)

	# KODE PROGRAM
	code_label.text = (
		"[font_size=" + str(CODE_FONT_SIZE) + "]"
		+ "[i][color=#5D4037]"
		+ q["code"]
		+ "[/color][/i]"
		+ "[/font_size]"
	)

	code_label.fit_content = true

	# Kembalikan scroll ke atas setiap soal baru
	scroll_container.scroll_vertical = 0

	# SEMBUNYIKAN SEMUA JENIS JAWABAN
	answer_container.hide()
	answer_input.hide()
	true_false_container.hide()
	next_button.hide()

	selected_answer = ""

	answer_input.clear()

	# TAMPILKAN JAWABAN BERDASARKAN TIPE SOAL
	match q["type"]:

		"multiple":

			answer_container.show()

			answer_a.text = q["answers"][0]
			answer_b.text = q["answers"][1]
			answer_c.text = q["answers"][2]
			answer_d.text = q["answers"][3]

		"input":

			answer_input.placeholder_text = ""
			answer_input.show()

			next_button.show()
			next_button.text = "Jawab"

		"true_false":

			true_false_container.show()
		
		"code":

			answer_input.placeholder_text = "Ketik kode C++ di sini..."
			answer_input.show()

			next_button.show()
			next_button.text = "Jalankan Kode"


# =================================
# CEK JAWABAN
# =================================

func check_answer(answer):

	if awaiting_close or answer_processing:
		return

	selected_answer = answer

	submit_answer()


# =================================
# SUBMIT JAWABAN
# =================================

func submit_answer():

	if answer_processing or awaiting_close:
		return

	var q = questions[current_question]

	if is_text_type(q): 
		selected_answer = answer_input.text.strip_edges()

	# CEK JAWABAN
	if is_answer_correct(q, selected_answer):  

		answer_processing = true

		var session = popup_session

		# JAWABAN BENAR
		show_feedback("✔  JAWABAN BENAR!", true)
		mark_button(get_answer_button(selected_answer), true)

		print("JAWABAN BENAR!")

		await get_tree().create_timer(1.0, true).timeout

		# PASTIKAN POPUP MASIH ADA
		if not is_inside_tree():
			return

		# batalkan kalau popup sudah ditutup/dibuka ulang saat menunggu
		if session != popup_session:
			return

		show_success()

	else:

		# JAWABAN SALAH
		show_feedback("✘  JAWABAN SALAH!  -1 LIFE", false)
		mark_button(get_answer_button(selected_answer), false)

		if is_text_type(q):         # sebelumnya: if q["type"] == "input":
			style_input(true)

		print("JAWABAN SALAH!")

# KURANGI 1 NYAWA PLAYER
		if is_instance_valid(player):
			player.kurangi_lives(1)

			# Jika nyawa habis, tutup popup dan biarkan GameOver memegang status pause
			if player.current_lives <= 0:
				answer_processing = true
				paused_by_quiz = false
				hide()
				hide_feedback()
				current_machine = null
				return
		else:
			print("ERROR: PLAYER TIDAK DITEMUKAN!")

		# Jika soal diketik, kosongkan jawaban
		if is_text_type(q):
			answer_input.clear()
			answer_input.grab_focus()

		# Kembalikan warna tombol setelah 0,8 detik supaya bisa mencoba lagi
		var session_salah = popup_session
		await get_tree().create_timer(0.8, true).timeout

		if not is_inside_tree() or session_salah != popup_session or awaiting_close:
			return

		reset_button_styles()
		style_input(false)


# =================================
# TAMPILAN JAWABAN BENAR
# =================================

func show_success():

	awaiting_close = true

	hide_feedback()

	# ATUR UKURAN FONT SUKSES
	apply_font_size(question_label, SUCCESS_TITLE_FONT_SIZE)
	apply_font_size(code_label, SUCCESS_CODE_FONT_SIZE)

	# JUDUL SUKSES
	question_label.text = (
		"[center]"
		+ "[font_size=" + str(SUCCESS_TITLE_FONT_SIZE) + "]"
		+ "[b][color=#3E2723]YAY! JAWABAN KAMU BENAR![/color][/b]"
		+ "[/font_size]"
		+ "[/center]"
	)

	question_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	# PESAN SUKSES
	code_label.text = (
		"[center]"
		+ "[font_size=" + str(SUCCESS_CODE_FONT_SIZE) + "]"
		+ "[color=#3E2723]Mesin berhasil diaktifkan!"
		+ "[/color]"
		+ "[/font_size]"
		+ "[/center]"
	)

	code_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	scroll_container.scroll_vertical = 0

	# SEMBUNYIKAN JAWABAN
	answer_container.hide()
	answer_input.hide()
	true_false_container.hide()

	# Pastikan tombol Tutup tampil dengan gaya emas
	reset_button_styles()

	# TOMBOL TUTUP
	next_button.show()
	next_button.text = "Tutup"


# =================================
# TOMBOL JAWAB / TUTUP
# =================================

func _on_next_button_pressed():

	# JIKA TOMBOL TUTUP
	if awaiting_close:

		popup_session += 1

		hide()
		resume_game()

		awaiting_close = false
		answer_processing = false

		if is_instance_valid(current_machine):

			current_machine.aktifkan_mesin()

		current_machine = null

		return

	# JIKA SOAL DIKETIK (input / code)
	if is_text_type(questions[current_question]):   # sebelumnya: == "input"
		submit_answer()

func pause_game():

	if not get_tree().paused:
		get_tree().paused = true
		paused_by_quiz = true


func resume_game():

	if paused_by_quiz:
		get_tree().paused = false
		paused_by_quiz = false

# =================================
# TOMBOL CLOSE
# =================================

func _on_close_button_pressed() -> void:

	popup_session += 1

	hide()
	resume_game()

	awaiting_close = false
	answer_processing = false

	current_machine = null

	hide_feedback()
