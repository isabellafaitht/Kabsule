class_name quizgame extends Control

# --- 1. THE DATABASE (Empty by default) ---
var quiz_data = []
	# --- SCENE LIBRARY ---
	# Map your Room Codes (Keys) to their actual File Paths (Values)
var scene_library = {
		# 2nd Floor DIT Rooms (Example Paths - Update these to match your project!)
		"ITC201": "res://SCENES/second_floor_dit/ITC201.tscn",
		"CCL202":  "res://SCENES/second_floor_dit/CCL202.tscn",
		"ITC401":  "res://SCENES/fourth_floor_dit/ITC401.tscn" ,
		"ITC402":  "res://SCENES/fourth_floor_dit/ITC402.tscn",
		
		# 3rd Floor / Other Rooms
		"ITC_NetCom":      "res://SCENES/third_floor/NetComLab.tscn",
		"ITC_AppDev":      "res://SCENES/third_floor/MacLab.tscn",
		"ITC_Thesis":      "res://SCENES/third_floor/ThesisDefenseRoom.tscn",
		
		# General Subjects (GSOS)
		"GSOS_Self":       "res://SCENES/general_ed/GenEdRoom1.tscn",
		"GSOS_STS":        "res://SCENES/general_ed/GenEdRoom2.tscn",
		"GSOS_Gender":     "res://SCENES/general_ed/GenEdRoom3.tscn",
		"GSOS_ContemWorld":"res://SCENES/general_ed/GenEdRoom4.tscn",

		# Add the rest of your subjects here...
		"ITC_Calc":        "res://SCENES/second_floor_dit/ITC205.tscn",
		"ITC_Discrete":    "res://SCENES/second_floor_dit/ITC206.tscn"
	}

var target_room_code = GameManager.current_lecture_room
var path_to_load = "res://SCENES/second_floor_dit/Hallway.tscn" # Default / Fallback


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
	if GameManager.is_burned_out():
		show_stress_warning()
		return 

	# --- NEW: Load the specific quiz based on Day and Room ---
	quiz_data = get_quiz_for_session(GameManager.current_lecture_room, GameManager.current_day)
	
	if quiz_data.is_empty():
		print("Error: No quiz found for Room: " + str(GameManager.current_lecture_room) + " Day: " + str(GameManager.current_day))
		# Fallback to a default quiz or handle error
		result.text = "No Quiz Data Found!"
		gameover.visible = true
		$answersholder.visible = false
		return

	btn_a.pressed.connect( func(): check_answer(0) )
	btn_b.pressed.connect( func(): check_answer(1) )
	btn_c.pressed.connect( func(): check_answer(2) )
	btn_d.pressed.connect( func(): check_answer(3) )
	
	tryagain.pressed.connect(restart_game)
	quit.pressed.connect(quit_game)
	
	start_game()

# --- NEW FUNCTION: DATABASE OF QUESTIONS ---
func get_quiz_for_session(room_id: String, day_id: int) -> Array:
	# This function matches the Room Code first, then the Day Number
	match room_id:
		"ITC201":
			match day_id:
				8: # Topic: Distance Formula
					return [
						{ "question": "Who is considered the first computer programmer in history?", 
						  "options": ["Charles Babbage", "Ada Lovelace", "Alan Turing", "Bill Gates"], "correct_index": 1 },
						{ "question": "Ada Lovelace wrote an algorithm for which theoretical machine?", 
						  "options": ["The Analytical Engine", "The Enigma Machine", "The Difference Engine", "The Macintosh"], "correct_index": 0 },
						{ "question": "How were early computers in the 1940s programmed?", 
						  "options": ["Typing commands", "Voice recognition", "Flipping switches and \nplugging cables", "Touch screens"], "correct_index": 2 },
						{ "question": "What language created in the 1970s at Bell Labs defined modern programming?", 
						  "options": ["Java", "Python", "C", "Pascal"], "correct_index": 2 },
						{ "question": "According to the lesson, Charles Babbage focused primarily on the...", 
						  "options": ["Software", "Hardware", "Instructions", "Algorithm"], "correct_index": 1 }
					]
		"CCL202":
			match day_id:
				9: # Topic: Golden Triangle (PPT)
					return [
						{ "question": "What are the four steps of the cycle that every computer follows?", 
						  "options": ["Input, Process, \nOutput, Storage", "Read, Write, \nExecute, Delete", "Power, Boot, \nLoad, Save", "Click, Type, \nView, Print"], "correct_index": 0 },
						{ "question": "According to the lesson, what happens during the 'Process' stage?", 
						  "options": ["You give the computer data", "The result is shown on screen", "The CPU works on the data", "The data is permanently saved"], "correct_index": 2 },
						{ "question": "Clicking a mouse button is an example of which part of the cycle?", 
						  "options": ["Output", "Storage", "Input", "Processing"], "correct_index": 2 },
						{ "question": "Why is 'Output' essential in the computer cycle?", 
						  "options": ["It tells the CPU what to do", "Without it, you don't know what the computer did", "It provides power to the machine", "It stores the data for later use"], "correct_index": 1 },
						{ "question": "How often do these computer cycles occur?", 
						  "options": ["Once per mouse click", "Billions of times every second", "Only when you save a file", "Millions of times per day"], "correct_index": 1 }
					]
		"ITC401":
			match day_id:
				11: # Topic: The Update Function
					return [
						{ "question": "Based on its Greek roots 'Philos' and 'Sophia', what does the word 'Philosophy' mean?", 
						  "options": ["Study of Life", "Lover of Wisdom", "Keeper of Knowledge", "Master of Logic"], "correct_index": 1 },
						{ "question": "What is the distinction between Knowledge and Wisdom?", 
						  "options": ["Knowledge is having data; \nWisdom is knowing how and why to use it", "Knowledge is for the young; \nWisdom is for the old", "Knowledge is practical; \nWisdom is theoretical", "They are exactly the same thing"], "correct_index": 0 },
						{ "question": "In ethics, it is preferred for individuals like us to...", 
						  "options": ["Recite facts", "Write poems", "Think", "Argue"], "correct_index": 2 },
						{ "question": "Philosophy begins with?", 
						  "options": ["Hard work", "Answers", "Reading", "Wonder"], "correct_index": 3 },
						{ "question": "A philosopher is NOT defined as a...", 
						  "options": ["Student of life", "Lover of Wisdom", "Wise person", "Human being"], "correct_index": 2 }
					]
		"ITC402":
			match day_id:
				12:
					return [
					{ "question": "The word 'Communication' comes from the Latin word 'Communicare', which means...", 
					  "options": ["To speak clearly", "To share or make common", "To argue effectively", "To listen silently"], "correct_index": 1 },
					{ "question": "According to the lesson, the communication cycle includes the Sender, Message, Channel, Receiver, and...", 
					  "options": ["Internet", "Feedback", "Language", "Context"], "correct_index": 1 },
					{ "question": "If you send a message but the receiver never gets it, the professor calls this act...", 
					  "options": ["Communication", "Expression", "Interaction", "Dialogue"], "correct_index": 1 },
					{ "question": "Why is 'Feedback' considered the most important part of the communication loop?", 
					  "options": ["It confirms understanding", "It ends the conversation", "It creates the message", "It is the hardest part"], "correct_index": 0 },
					{ "question": "Communication is NOT a one-way street, but rather a...", 
					  "options": ["Pyramid", "Straight line", "Cycle", "Maze"], "correct_index": 2 }
				]
		"DIET202":
			match day_id:
				29:
					return [
				{ "question": "There are two specific ways to store a list of numbers: The Linked List and the...", 
	 			 "options": ["Database", "Array", "Stack", "Hard Drive"], "correct_index": 1 },
				{ "question": "Why is an Array able to access any item instantly?", 
				  "options": ["It uses a pointer map", "The data is small", "Items are in a perfect row, \nallowing simple math", "It has more memory"], "correct_index": 2 },
				{ "question": "What is the main 'flaw' or inefficiency of an Array mentioned in the lesson?", 
				  "options": ["Hard to insert new items \nbecause existing items must shift", "It takes up too \nmuch space in memory", "It cannot store \nlarge numbers", "It is difficult \nto read data from it"], "correct_index": 0 },
				{ "question": "How does a Linked List connect its items?", 
				  "options": ["They sit next to each other", "Each item holds a \n'map' or pointer to the next one", "They are numbered \nsequentially by the CPU", "They are all stored \nin one large box"], "correct_index": 1 },
				{ "question": "Which summary accurately reflects the trade-off described between the two structures?", 
				  "options": ["Arrays: slow to read;\nLinked Lists: slow to change", "Arrays: fast to read but slow to change; \nLinked Lists: the opposite", "Both are equally \nfast at everything", "Linked Lists use less \nmemory but are slower"], "correct_index": 1 }
			]
		"ES302":
			match day_id:
				50:
					return [
				{ "question": "What two properties define a Vector?", 
				  "options": ["Size and Weight", "Magnitude and Direction", "Length and Width", "Speed and Time"], "correct_index": 1 },
				{ "question": "According to the lesson, what is the result of adding a Vector pointing North and a Vector pointing East?", 
				  "options": ["They cancel out", "A vector pointing West", "A vector pointing Northeast", "A vector pointing South"], "correct_index": 2 },
				{ "question": "The visual method for adding vectors described in the lesson is called the...", 
				  "options": ["Pythagorean Theorem", "Head-to-Tail rule", "North-South rule", "Parallel postulate"], "correct_index": 1 },
				{ "question": "In a game engine, what happens when you press 'Forward' and 'Right' simultaneously?", 
				  "options": ["The game pauses", "The character moves Diagonally", "The character stops moving", "The character jumps"], "correct_index": 1 },
				{ "question": "According to the professor, when would adding two vectors cause them to 'cancel out'?", 
				  "options": ["If they point in opposite directions", "If they are both pointing North", "If they have different magnitudes", "If they are at a 90-degree angle"], "correct_index": 0 }
			]
		"ES103":
			match day_id:
				50:
					return [
				{ "question": "How do Hubs and Switches compare physically?", 
				  "options": ["Hubs are much larger", "Switches have antennas", "They look identical", "Hubs are always blue"], "correct_index": 2 },
				{ "question": "If you send a message to a specific computer through a **Hub**, who receives it?", 
				  "options": ["Only the specific computer", "All connected computers", "No one", "Only the server"], "correct_index": 1 },
				{ "question": "Why is a Hub considered inefficient?", 
				  "options": ["It uses too much electricity", "It copies the signal to every port, causing traffic", "It cannot connect to the internet", "It requires constant rebooting"], "correct_index": 1 },
				{ "question": "A Switch is described as 'smart' because it...", 
				  "options": ["Costs more money", "Has a touchscreen", "Sends data only to the intended recipient", "Works faster than light"], "correct_index": 2 },
				{ "question": "In modern networks, Switches are used primarily to...", 
				  "options": ["Reduce collision domains", "Increase network noise", "Look more professional", "Connect only two computers"], "correct_index": 0 }
			]
		"ES303":
			match day_id:
				52:
					return [
				{ "question": "What does the acronym SDLC stand for?", 
				  "options": ["System Data Logic Control", "Software Development Life Cycle", "Standard Design Level Code", "Server Distribution List Command"], "correct_index": 1 },
				{ "question": "Which of the following represents the correct standard phases of the SDLC?", 
				  "options": ["Planning, Analysis, Design, \nImplementation, Testing, Maintenance", "Coding, Debugging, Saving, Deleting", "Input, Process, Output, Storage", "Start, Middle, End"], "correct_index": 0 },
				{ "question": "According to the lesson, in which phase is it the most expensive to fix a software defect?", 
				  "options": ["Planning", "Design", "Implementation", "Maintenance"], "correct_index": 3 },
				{ "question": "Why is fixing a bug in the Planning phase considered 'cheap'?", 
				  "options": ["The programmers are paid less", "It involves just erasing text on a whiteboard", "Computers are not used yet", "The project hasn't started"], "correct_index": 1 },
				{ "question": "The professor warns that a mistake in the Requirements phase can 'ripple down' and become a...", 
				  "options": ["Minor annoyance", "Disaster in the Maintenance phase", "Compile error", "Hardware failure"], "correct_index": 1 }
]
		"DIET302":
			match day_id:
				71:
					return [
				{ "question": "According to the lesson, 'Confidentiality' means that...", 
				  "options": ["The data is accurate", "The data is accessible when needed", "Only authorized people can read the data", "The system is offline"], "correct_index": 2 },
				{ "question": "Which principle is violated if a hacker intercepts an email and changes the content from 'Yes' to 'No'?", 
				  "options": ["Availability", "Integrity", "Confidentiality", "Authentication"], "correct_index": 1 },
				{ "question": "'Availability' means the data is...", 
				  "options": ["Encrypted", "``	Accessible when needed", "Hidden from hackers", "Never changed"], "correct_index": 1 },
				{ "question": "A system that is so secure that nobody can even log into it has...", 
				  "options": ["High Availability", "Zero Integrity", "Zero Availability", "Low Confidentiality"], "correct_index": 2 },
				{ "question": "Integrity ensures that data has NOT been...", 
				  "options": ["Read by anyone", "Stored in the cloud", "Altered or tampered with", "Password protected"], "correct_index": 2 }
]
		_:
			return [
				{ "question": "No specific quiz data for " + str(room_id) + " Day " + str(day_id), 
				  "options": ["Error", "Error", "Error", "Error"], "correct_index": 0 }
			]
	
	return [] # Return empty if nothing matches


# --- STANDARD FUNCTIONS (Unchanged logic, just cleanup) ---

func show_stress_warning():
	$answersholder.visible = false
	gameover.visible = true
	tryagain.visible = false
	$gameover/GridContainer.columns = 1
	result.text = "Too burned out to take a quiz.\n Rest first."
	result.modulate = Color.RED 
	quit.pressed.connect(quit_game)
	
func start_game():
	current_question = 0
	score = 0
	mistakes = 0
	gameover.visible = false 
	$answersholder.visible = true   
	load_question()

func load_question():
	if current_question >= quiz_data.size():
		mission_complete() 
		return
		
	var data = quiz_data[current_question]
	questionholder.text = data["question"] + "\n\nMistakes: " + str(mistakes) + "/3"
	
	btn_a.text = data["options"][0]
	btn_b.text = data["options"][1]
	btn_c.text = data["options"][2]
	btn_d.text = data["options"][3]

func check_answer(btn_index):
	if current_question >= quiz_data.size():
		return
	var correct = quiz_data[current_question]["correct_index"]
	
	if btn_index == correct:
		# print("Correct!")
		score += 1
		current_question += 1
		load_question()
	else:
		# print("Wrong!")
		mistakes += 1
		if mistakes == MAX_MISTAKES:
			mission_failed()
		else:
			current_question += 1 
			load_question()

func mission_failed():
	GameManager.increase_stress()
	$answersholder.visible = false
	gameover.visible = true
	$gameover/GridContainer.columns = 2
	result.text = "MISSION FAILED\nYou made 3 mistakes."
	result.modulate = Color.RED 
	
	if GameManager.current_stress == 5:
		show_stress_warning()
	
func mission_complete():
	$answersholder.visible = false
	gameover.visible = true
	tryagain.visible = false 
	$gameover/GridContainer.columns = 1 
	result.text = "MISSION COMPLETE\nScore: " + str(score) + " / " + str(quiz_data.size())
	result.modulate = Color.GREEN 

	Global.is_quiz_completed = true
	
func restart_game(): 
	start_game()

func quit_game():
	# Check if the room exists in the library
	if scene_library.has(target_room_code):
		path_to_load = scene_library[target_room_code]
	else:
		print("Warning: Room Code '" + str(target_room_code) + "' not found in library. Returning to Hallway.")
	# Go to the scene
	SceneChanger.change_scene_to_file(path_to_load, "Lecture_SpawnPoint")
