extends Control

# =================================
# NODE
# =================================

@onready var question_label: RichTextLabel = $MarginContainer/VBoxContainer/QuestionLabel
@onready var code_label: RichTextLabel = $MarginContainer/VBoxContainer/CodeLabel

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

# BARU: untuk animasi feedback
var feedback_origin: Vector2 = Vector2.ZERO
var feedback_origin_set: bool = false
var feedback_tween: Tween

# =================================
# UKURAN FONT
# =================================

const TITLE_FONT_SIZE = 20
const QUESTION_FONT_SIZE = 19
const CODE_FONT_SIZE = 17

const SUCCESS_TITLE_FONT_SIZE = 22
const SUCCESS_CODE_FONT_SIZE = 19


# =================================
# BARU: PALET WARNA (ubah di sini kalau mau ganti tema)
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


# =================================
# DAFTAR SOAL
# =================================

var questions = [

	# ===== LEVEL 1: THE BROKEN POTION MACHINE =====

	{
		"title": "Hitung Output",
		"code": "int a = 10;\nint b = 3;\ncout << a % b + 5;",
		"question": "Berapakah output program tersebut?",
		"type": "multiple",
		"answers": ["A. 6", "B. 7", "C. 8", "D. 9"],
		"correct": "A. 6"
	},

	{
		"title": "Lengkapi Operator",
		"code": "int a = 15;\nint b = 5;\ncout << a ___ b;",
		"question": "Output yang diinginkan adalah 3.\nTuliskan operator yang tepat untuk mengisi bagian kosong!",
		"type": "input",
		"correct": "/"
	},

	{
		"title": "Isi Output",
		"code": "int x = 6;\nint y = 4;\nint z = 2;\ncout << x * y - z;",
		"question": "Tuliskan hasil output program tersebut!",
		"type": "input",
		"correct": "22"
	},

	{
		"title": "Benar atau Salah?",
		"code": "int a = 8;\nint b = 2;\ncout << a / b + 3;",
		"question": "\"Output dari program tersebut adalah 7.\"\nApakah pernyataan tersebut benar atau salah?",
		"type": "true_false",
		"correct": "Benar"
	},


	# ===== LEVEL 2: THE MERCHANT'S LOCKED VAULT =====

	{
		"title": "Perbandingan Dasar",
		"code": "int a = 10;\nint b = 7;\ncout << (a > b);",
		"question": "Berapakah output program tersebut?",
		"type": "multiple",
		"answers": ["A. 0", "B. 1", "C. 7", "D. 10"],
		"correct": "B. 1"
	},

	{
		"title": "Lengkapi Operator",
		"code": "int x = 15;\nint y = 15;\ncout << (x _ y);",
		"question": "Output yang diinginkan adalah 1. Tuliskan operator yang tepat untuk mengisi bagian kosong!",
		"type": "input",
		"correct": "=="
	},

	{
		"title": "Isi Output",
		"code": "int a = 8;\nint b = 12;\ncout << (a != b);",
		"question": "Tuliskan hasil output program tersebut!",
		"type": "input",
		"correct": "1"
	},

	{
		"title": "Benar atau Salah?",
		"code": "int x = 20;\nint y = 15;\ncout << (x < y);",
		"question": "\"Output dari program tersebut adalah 1.\"\nApakah pernyataan tersebut benar atau salah?",
		"type": "true_false",
		"correct": "Salah"
	},


	# ===== LEVEL 3: LOGIC & OPERATOR MASTER =====

	{
		"title": "Operator Logika",
		"code": "int a = 10;\nint b = 5;\nint c = 2;\ncout << (a > b && b > c);",
		"question": "Berapakah output program tersebut?",
		"type": "multiple",
		"answers": ["A. 0", "B. 1", "C. 10", "D. 5"],
		"correct": "B. 1"
	},

	{
		"title": "Lengkapi Operator",
		"code": "int a = 8;\nint b = 10;\ncout << (a < 5 ___ b > 5);",
		"question": "Output yang diinginkan adalah 1. Tuliskan operator yang tepat untuk mengisi bagian kosong!",
		"type": "input",
		"correct": "||"
	},

	{
		"title": "Isi Output",
		"code": "int x = 6;\nint y = 3;\ncout << (x * 2 >= y + 9);",
		"question": "Tuliskan hasil output program tersebut!",
		"type": "input",
		"correct": "1"
	},

	{
		"title": "Benar atau Salah?",
		"code": "int a = 5;\nint b = 8;\ncout << !(a > b);",
		"question": "\"Output dari program tersebut adalah 0.\"\nApakah pernyataan tersebut benar atau salah?",
		"type": "true_false",
		"correct": "Salah"
	}

]


# =================================
# READY
# =================================

func _ready():

	hide()

	feedback_label.hide()

	# AKTIFKAN BBCode
	question_label.bbcode_enabled = true
	code_label.bbcode_enabled = true

	# HUBUNGKAN TOMBOL JAWAB
	next_button.pressed.connect(_on_next_button_pressed)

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

	# BARU: percantik tampilan
	reset_button_styles()
	style_input(false)

	print("QUIZ POPUP SIAP!")

	player = get_tree().current_scene.get_node_or_null("Player")

	if player == null:
		print("ERROR: NODE PLAYER TIDAK DITEMUKAN!")


# =================================
# BARU: FUNGSI STYLING
# =================================

func make_box(bg: Color, border: Color, radius: int = 10, border_w: int = 3) -> StyleBoxFlat:

	var s := StyleBoxFlat.new()

	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(border_w)
	s.set_corner_radius_all(radius)

	s.content_margin_left = 14
	s.content_margin_right = 14
	s.content_margin_top = 8
	s.content_margin_bottom = 8

	s.shadow_color = Color(0, 0, 0, 0.35)
	s.shadow_size = 4
	s.shadow_offset = Vector2(0, 3)

	return s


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

	btn.custom_minimum_size.y = 44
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
	answer_input.custom_minimum_size.y = 44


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


# Tampilkan feedback berupa panel berwarna
func show_feedback(text: String, is_correct: bool):

	if not feedback_origin_set:
		feedback_origin = feedback_label.position
		feedback_origin_set = true

	if feedback_tween:
		feedback_tween.kill()

	var bg = COL_OK_BASE if is_correct else COL_BAD_BASE
	var border = COL_OK_BORDER if is_correct else COL_BAD_BORDER

	feedback_label.text = text
	feedback_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	feedback_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

	feedback_label.add_theme_stylebox_override("normal", make_box(bg, border, 10, 3))
	feedback_label.add_theme_color_override("font_color", Color.WHITE)
	feedback_label.add_theme_font_size_override("font_size", FEEDBACK_FONT_SIZE)

	feedback_label.position = feedback_origin
	feedback_label.modulate.a = 0.0
	feedback_label.show()

	feedback_tween = create_tween()
	feedback_tween.tween_property(feedback_label, "modulate:a", 1.0, 0.15)

	# Getar kalau salah
	if not is_correct:
		var ox = feedback_origin.x
		feedback_tween.tween_property(feedback_label, "position:x", ox + 8, 0.05)
		feedback_tween.tween_property(feedback_label, "position:x", ox - 8, 0.05)
		feedback_tween.tween_property(feedback_label, "position:x", ox + 5, 0.05)
		feedback_tween.tween_property(feedback_label, "position:x", ox, 0.05)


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

	show_current_question()

	show()


# =================================
# MENAMPILKAN SOAL
# =================================

func show_current_question():

	var q = questions[current_question]

	feedback_label.hide()

	# BARU: reset warna tombol & kolom isian tiap soal
	reset_button_styles()
	style_input(false)

	# RESET FONT SETIAP MEMBUKA SOAL
	reset_font_size()

	# RESET PERATAAN
	question_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	code_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT

	# JUDUL DAN PERTANYAAN
	question_label.text = (
		"[center]"
		+ "[color=#3E2723]"
		+ "[font_size=" + str(TITLE_FONT_SIZE) + "]"
		+ "[b]" + q["title"] + "[/b]"
		+ "[/font_size]"
		+ "\n"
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

			answer_input.show()

			next_button.show()
			next_button.text = "Jawab"

		"true_false":

			true_false_container.show()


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

	if q["type"] == "input":

		selected_answer = answer_input.text.strip_edges()

	# CEK JAWABAN
	if selected_answer.to_lower() == str(q["correct"]).to_lower():

		answer_processing = true

		var session = popup_session

		# JAWABAN BENAR
		show_feedback("✔  JAWABAN BENAR!", true)   # DIUBAH
		mark_button(get_answer_button(selected_answer), true)   # BARU

		print("JAWABAN BENAR!")

		await get_tree().create_timer(1.0).timeout

		# PASTIKAN POPUP MASIH ADA
		if not is_inside_tree():
			return

		# batalkan kalau popup sudah ditutup/dibuka ulang saat menunggu
		if session != popup_session:
			return

		show_success()

	else:

		# JAWABAN SALAH
		show_feedback("✘  JAWABAN SALAH!  -1 LIFE", false)   # DIUBAH
		mark_button(get_answer_button(selected_answer), false)   # BARU

		if q["type"] == "input":
			style_input(true)   # BARU

		print("JAWABAN SALAH!")

		# KURANGI 1 NYAWA PLAYER
		if is_instance_valid(player):
			player.kurangi_lives(1)

			# Jika nyawa habis, tutup popup (game over ditangani player.mati())
			if player.current_lives <= 0:

				answer_processing = true  # cegah klik jawaban lagi

				hide()

				feedback_label.hide()

				current_machine = null

				return
		else:
			print("ERROR: PLAYER TIDAK DITEMUKAN!")

		# Jika tipe soal input, kosongkan jawaban
		if q["type"] == "input":

			answer_input.clear()
			answer_input.grab_focus()

		# BARU: kembalikan warna tombol setelah 0,8 detik supaya bisa mencoba lagi
		var session_salah = popup_session
		await get_tree().create_timer(0.8).timeout

		if not is_inside_tree() or session_salah != popup_session or awaiting_close:
			return

		reset_button_styles()
		style_input(false)


# =================================
# TAMPILAN JAWABAN BENAR
# =================================

func show_success():

	awaiting_close = true

	feedback_label.hide()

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

	# PESAN SUCCESS
	code_label.text = (
		"[center]"
		+ "[font_size=" + str(SUCCESS_CODE_FONT_SIZE) + "]"
		+ "[color=#3E2723]Mesin berhasil diaktifkan!"
		+ "[/color]"
		+ "[/font_size]"
		+ "[/center]"
	)

	code_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	# SEMBUNYIKAN JAWABAN
	answer_container.hide()
	answer_input.hide()
	true_false_container.hide()

	# BARU: pastikan tombol Tutup tampil dengan gaya emas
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

		awaiting_close = false
		answer_processing = false

		if is_instance_valid(current_machine):

			current_machine.aktifkan_mesin()

		current_machine = null

		return

	# JIKA SOAL INPUT
	if questions[current_question]["type"] == "input":

		submit_answer()


# =================================
# TOMBOL CLOSE
# =================================

func _on_close_button_pressed() -> void:

	popup_session += 1

	hide()

	awaiting_close = false
	answer_processing = false

	current_machine = null

	feedback_label.hide()
	
	
func tampilkan_feedback(pesan: String) -> void:

	# Batalkan animasi sebelumnya jika masih berjalan
	if feedback_tween and feedback_tween.is_running():
		feedback_tween.kill()

	feedback_label.text = pesan
	feedback_label.show()
	feedback_label.modulate.a = 1.0

	# Tunggu 1,5 detik
	await get_tree().create_timer(1.5).timeout

	# Fade out selama 0,5 detik
	feedback_tween = create_tween()
	feedback_tween.tween_property(
		feedback_label,
		"modulate:a",
		0.0,
		0.5
	)

	await feedback_tween.finished

	feedback_label.hide()
