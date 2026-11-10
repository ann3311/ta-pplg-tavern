
extends Control

@onready var question_label = $MarginContainer/VBoxContainer/QuestionLabel
@onready var code_label = $MarginContainer/VBoxContainer/CodeLabel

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

var current_question = 0
var selected_answer = ""
var score = 0

var current_machine: Area2D = null
var awaiting_close = false

var questions = [
	{
		"title": "1. Tebak Output (Pilihan Ganda)",
		"code": "int a = 10;\nint b = 3;\ncout << a % b + 5;",
		"question": "Berapakah output program tersebut?",
		"type": "multiple",
		"answers": ["A. 6", "B. 7", "C. 8", "D. 9"],
		"correct": "A. 6"
	},
	{
		"title": "2. Lengkapi Operator (Isian)",
		"code": "int a = 15;\nint b = 5;\n\ncout << a ___ b;",
		"question": "Output yang diinginkan adalah 3.\nTuliskan operator yang tepat!",
		"type": "input",
		"correct": "/"
	},
	{
		"title": "3. Isi Output (Jawaban Angka)",
		"code": "int x = 6;\nint y = 4;\nint z = 2;\n\ncout << x * y - z;",
		"question": "Tuliskan hasil output program tersebut!",
		"type": "input",
		"correct": "22"
	},
	{
		"title": "4. Benar atau Salah?",
		"code": "int a = 8;\nint b = 2;\n\ncout << a / b + 3;",
		"question": "\"Output dari program tersebut adalah 7.\"\nApakah pernyataan tersebut benar atau salah?",
		"type": "true_false",
		"correct": "Benar"
	}
]


func _ready():
	hide()

	next_button.pressed.connect(_on_next_button_pressed)

	answer_a.pressed.connect(func(): check_answer("A. 6"))
	answer_b.pressed.connect(func(): check_answer("B. 7"))
	answer_c.pressed.connect(func(): check_answer("C. 8"))
	answer_d.pressed.connect(func(): check_answer("D. 9"))

	button_true.pressed.connect(func(): check_answer("Benar"))
	button_false.pressed.connect(func(): check_answer("Salah"))


# DIPANGGIL OLEH MESIN
func show_question(question_index: int, machine: Area2D):
	current_question = question_index
	current_machine = machine
	score = 0
	awaiting_close = false

	show_current_question()
	show()


func show_current_question():
	var q = questions[current_question]

	question_label.text = q["title"] + "\n" + q["question"]
	code_label.text = q["code"]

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
	if awaiting_close:
		return

	selected_answer = answer
	submit_answer()


func submit_answer():
	var q = questions[current_question]

	if q["type"] == "input":
		selected_answer = answer_input.text.strip_edges()

	if selected_answer.to_lower() == str(q["correct"]).to_lower():
		score += 1
		print("JAWABAN BENAR!")
		show_success()
	else:
		print("JAWABAN SALAH!")
		question_label.text = q["title"] + "\n\n" + q["question"] + "\n\nJawaban belum tepat, coba lagi!"


# TAMPILAN JIKA JAWABAN BENAR
func show_success():
	awaiting_close = true

	question_label.text = "YAY! JAWABAN KAMU BENAR!"
	code_label.text = "Mesin berhasil diaktifkan!"

	answer_container.hide()
	answer_input.hide()
	true_false_container.hide()

	next_button.show()
	next_button.text = "Tutup"


# TOMBOL TUTUP / JAWAB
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
