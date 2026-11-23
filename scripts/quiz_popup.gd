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

var player: CharacterBody2D = null


# =================================
# UKURAN FONT
# =================================

const TITLE_FONT_SIZE = 22
const QUESTION_FONT_SIZE = 19
const CODE_FONT_SIZE = 17

const SUCCESS_TITLE_FONT_SIZE = 24
const SUCCESS_CODE_FONT_SIZE = 20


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
		"question": "Tuliskan hasil output progrfam tersebut!",
		"type": "input",
		"correct": "1"
	},

	{
		"title": "Benar atau Salah?",
		"code": "int x = 20;\nint y = 15;\ncout << (x < y);",
		"question": "\"Output dari program tersebut adalah 1.\"\nApakah pernyataan tersebut benar atau salah?",
		"type": "true_false",
		"correct": "Salah"
	}

	# ===== LEVEL 3: THE CORE SYSTEM CHAMBER =====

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

	print("QUIZ POPUP SIAP!")
	
	player = get_tree().current_scene.get_node_or_null("Player")

	if player == null:
		print("ERROR: NODE PLAYER TIDAK DITEMUKAN!")


# =================================
# RESET UKURAN FONT
# =================================

func reset_font_size():

	question_label.add_theme_font_size_override(
		"normal_font_size",
		QUESTION_FONT_SIZE
	)

	code_label.add_theme_font_size_override(
		"normal_font_size",
		CODE_FONT_SIZE
	)


# =================================
# MEMBUKA SOAL
# =================================

func show_question(question_index: int, machine: Area2D):

	if question_index < 0 or question_index >= questions.size():

		print("ERROR: Nomor soal tidak tersedia: ", question_index)

		return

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

		# JAWABAN BENAR
		feedback_label.text = "JAWABAN BENAR!"

		feedback_label.add_theme_color_override(
			"font_color",
			Color("#4CAF50")
		)

		feedback_label.show()

		print("JAWABAN BENAR!")

		await get_tree().create_timer(1.0).timeout

		# PASTIKAN POPUP MASIH ADA
		if not is_inside_tree():
			return

		show_success()

	else:

		# JAWABAN SALAH
		feedback_label.text = "JAWABAN SALAH! -1 LIFE"

		feedback_label.add_theme_color_override(
			"font_color",
			Color("#FF5252")
		)

		feedback_label.show()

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

# =================================
# TAMPILAN JAWABAN BENAR
# =================================

func show_success():

	awaiting_close = true

	feedback_label.hide()

	# ATUR UKURAN FONT SUKSES
	question_label.add_theme_font_size_override(
		"normal_font_size",
		SUCCESS_TITLE_FONT_SIZE
	)

	code_label.add_theme_font_size_override(
		"normal_font_size",
		SUCCESS_CODE_FONT_SIZE
	)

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

	# SEMBUNYIKAN JAWABAN
	answer_container.hide()
	answer_input.hide()
	true_false_container.hide()

	# TOMBOL TUTUP
	next_button.show()
	next_button.text = "Tutup"


# =================================
# TOMBOL JAWAB / TUTUP
# =================================

func _on_next_button_pressed():

	# JIKA TOMBOL TUTUP
	if awaiting_close:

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
	
	hide()

	awaiting_close = false
	answer_processing = false

	current_machine = null

	feedback_label.hide()
	pass # Replace with function body.
