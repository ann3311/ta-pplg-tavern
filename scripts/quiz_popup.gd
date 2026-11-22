extends Control

@onready var question_label = $MarginContainer/VBoxContainer/QuestionLabel
@onready var code_label = $MarginContainer/VBoxContainer/CodeLabel # Pastikan ini RichTextLabel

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

var current_question = 0
var selected_answer = ""
var score = 0
var current_machine: Area2D = null
var awaiting_close = false

var questions = [
	# ===== LEVEL 1: THE BROKEN POTION MACHINE (EASY) =====
	{
		"title": "Tebak Output",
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
	
	# ===== LEVEL 2: THE MERCHANT'S LOCKED VAULT (MEDIUM) =====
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

	# ===== LEVEL 3: THE CORE SYSTEM CHAMBER (HARD) =====
	# (Nanti kamu tinggal tambahin di sini sesuai GDD halaman 12)
]

func _ready():
	hide()
	feedback_label.hide()
	next_button.pressed.connect(_on_next_button_pressed)
	
	# HUBUNGKAN TOMBOL SECARA DINAMIS (Gak peduli soalnya apa)
	answer_a.pressed.connect(func(): check_answer(answer_a.text))
	answer_b.pressed.connect(func(): check_answer(answer_b.text))
	answer_c.pressed.connect(func(): check_answer(answer_c.text))
	answer_d.pressed.connect(func(): check_answer(answer_d.text))
	
	button_true.pressed.connect(func(): check_answer("Benar"))
	button_false.pressed.connect(func(): check_answer("Salah"))
	#$CloseButton.pressed.connect(_on_close_button_pressed)oseButton.pressed.connect(_on_close_button_pressed)

func show_question(question_index: int, machine: Area2D):
	current_question = question_index
	current_machine = machine
	score = 0
	awaiting_close = false
	show_current_question()
	show()

func show_current_question():
	var q = questions[current_question]
	feedback_label.hide() 
	
	# Warna teks soal jadi coklat gelap (#3E2723)
	question_label.text = "[color=#3E2723][b]" + q["title"] + "[/b]\n" + q["question"] + "[/color]"
	question_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER # Biar di tengah
	
	# Warna teks kode juga coklat gelap, dibikin miring
	code_label.text = "[color=#3E2723][i]" + q["code"] + "[/i][/color]"
	code_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	question_label.add_theme_font_size_override("font_size", 26) # Ukuran pas, gak terlalu gede
	
	# --- SETUP KODE (ITALIC & UKURAN SEDANG) ---
	# Kita gunakan BBCode untuk Italic dan ganti warna biar beda
	code_label.text = "[i][color=#5D4037]" + q["code"] + "[/color][/i]"
	code_label.add_theme_font_size_override("normal_font_size", 20)
	code_label.fit_content = true

	answer_container.hide()
	answer_input.hide()
	true_false_container.hide()
	next_button.hide()

	selected_answer = ""
	answer_input.clear()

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

func check_answer(answer):
	if awaiting_close: return
	selected_answer = answer
	submit_answer()

func submit_answer():
	var q = questions[current_question]
	if q["type"] == "input":
		selected_answer = answer_input.text.strip_edges()

	if selected_answer.to_lower() == str(q["correct"]).to_lower():
		# --- JAWABAN BENAR ---
		feedback_label.text = "JAWABAN BENAR!"
		feedback_label.add_theme_color_override("font_color", Color("#4CAF50"))
		feedback_label.show()
		print("JAWABAN BENAR!")
		
		await get_tree().create_timer(1.0).timeout
		show_success()
	else:
		# --- JAWABAN SALAH ---
		feedback_label.text = "JAWABAN SALAH! COBA LAGI."
		feedback_label.add_theme_color_override("font_color", Color("#FF5252"))
		feedback_label.show()
		print("JAWABAN SALAH!")
		
		if q["type"] == "input":
			answer_input.clear()
			answer_input.grab_focus()

func show_success():
	awaiting_close = true
	feedback_label.hide()

	# --- TAMPILAN SUKSES (DIKASIH WARNA COKLAT GELAP) ---
	question_label.text = "[color=#3E2723][b]YAY! JAWABAN KAMU BENAR![/b][/color]"
	question_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	question_label.add_theme_font_size_override("normal_font_size", 32)
	
	# Teks ini pakai font Courier (CodeLabel) dan dikasih warna gelap
	code_label.text = "[center][color=#3E2723]Mesin berhasil diaktifkan![/color][/center]"
	code_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	code_label.add_theme_font_size_override("normal_font_size", 24)

	answer_container.hide()
	answer_input.hide()
	true_false_container.hide()

	next_button.show()
	next_button.text = "Tutup"

func _on_next_button_pressed():
	if awaiting_close:
		hide()
		awaiting_close = false
		if is_instance_valid(current_machine):
			current_machine.aktifkan_mesin()
		current_machine = null
		return
	if questions[current_question]["type"] == "input":
		submit_answer()

func _on_close_button_pressed() -> void:
	hide() # Sembunyikan pop-up
	awaiting_close = false
	current_machine = null
