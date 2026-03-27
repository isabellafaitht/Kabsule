class_name quizgame extends Control

# --- 1. THE DATABASE ---
var quiz_data = [
	{ "question": "Which programming language is widely used for web development?", 
	  "options": ["Python", "JavaScript", "C", "Java"], "correct_index": 1 },
	{ "question": "Which device connects multiple computers in a network?", 
	  "options": ["Router", "Monitor", "Speaker", "Projector"], "correct_index": 0 },
	{ "question": "Which of the following is an example of an algorithm?", 
	  "options": ["A computer virus", "A physical machine", "A list of steps to \nsolve a problem", "A type of cable"], "correct_index": 2 },
	{ "question": "What type of loop continues until a condition becomes false?", 
	  "options": ["If statement", "While loop", "Function", "Switch"], "correct_index": 1 },
	{ "question": "What do you call a copy of data stored for safety?", 
	  "options": ["Reboot", "Backup", "Upload", "Patch"], "correct_index": 1 }
]

@onready var questionholder: Label = $question/questionholder
@onready var btn_a = $answersholder/a
@onready var btn_b = $answersholder/b
@onready var btn_c = $answersholder/c
@onready var btn_d = $answersholder/d

@onready var gameover: Panel = $gameover
@onready var quit: Button = $gameover/GridContainer/quit
@onready var tryagain: Button = $gameover/GridContainer/tryagain
@onready var result: Label = $gameover/result

var current_question = 0
var score = 0
var mistakes = 0          # Track wrong answers
const MAX_MISTAKES = 3    # The limit before failing

func _ready():
	btn_a.pressed.connect( func(): check_answer(0) )
	btn_b.pressed.connect( func(): check_answer(1) )
	btn_c.pressed.connect( func(): check_answer(2) )
	btn_d.pressed.connect( func(): check_answer(3) )
	
	tryagain.pressed.connect(restart_game)
	quit.pressed.connect(quit_game)
	
	start_game()

func start_game():
	current_question = 0
	score = 0
	mistakes = 0
	gameover.visible = false # Hide the panel
	$answersholder.visible = true   # Show the answers
	load_question()

func load_question():
	if current_question >= quiz_data.size():
		mission_complete() # Player finished all questions
		return
		
	var data = quiz_data[current_question]
	questionholder.text = data["question"] + "\n\nMistakes: " + str(mistakes) + "/3"
	
	btn_a.text = data["options"][0]
	btn_b.text = data["options"][1]
	btn_c.text = data["options"][2]
	btn_d.text = data["options"][3]

func check_answer(btn_index):
	var correct = quiz_data[current_question]["correct_index"]
	
	if btn_index == correct:
		
		print("Correct!")
		score += 1
		current_question += 1
		load_question()
	else:
		print("Wrong!")
		mistakes += 1
		
		if mistakes >= MAX_MISTAKES:
			mission_failed()
		else:
			current_question += 1 
			load_question()

# --- GAMEOVER PANEL ---

func mission_failed():
	$answersholder.visible = false
	gameover.visible = true
	$gameover/GridContainer.columns = 2
	result.text = "MISSION FAILED\nYou made 3 mistakes."
	result.modulate = Color.RED # Make text red

func mission_complete():
	$answersholder.visible = false
	gameover.visible = true
	tryagain.visible = false # hides try again button 
	$gameover/GridContainer.columns = 1 # para isa nalang yung button pag nacomplete mission and di na need mag retry
	result.text = "MISSION COMPLETE\nScore: " + str(score) + " / " + str(quiz_data.size())
	result.modulate = Color.GREEN # Make text green

# --- BUTTON FUNCTIONS ---

func restart_game(): 
	start_game()# Closes the game window
func quit_game():
	get_tree().quit()# Resets variables and UI
