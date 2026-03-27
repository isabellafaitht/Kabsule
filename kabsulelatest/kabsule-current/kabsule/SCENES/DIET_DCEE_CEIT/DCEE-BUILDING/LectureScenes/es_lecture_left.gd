extends Node2D
# --- Configuration ---
@export var pan_duration: float = 40.0    # Duration in seconds
@export var dialogue_speed: float = 0.03
var active_queue: Array = []
signal lecture_started
signal lecture_finished

var type_tween: Tween

# --- Nodes ---
@onready var camera = $Camera2D
@onready var cam_start = $CamStart
@onready var cam_end = $CamEnd
@onready var dialogue_box = $CanvasLayer/DialogueBox
@onready var text_label = $CanvasLayer/DialogueBox/RichTextLabel
@onready var background_sprite = $Sprite2D 
@onready var option_list = $CanvasLayer/DialogueBox/OptionList

# --- State ---
var is_waiting_for_choice: bool = false
var current_line_index: int = 0
var is_dialogue_active: bool = false
var is_typing: bool = false

# --- SCENE MAPPING ---
# MAP THE ROOM CODE -> TO THE ACTUAL .TSCN FILE
var room_scene_map = {
	"ES201": "res://SCENES/DIET_DCEE_CEIT/DCEE-BUILDING/second_floor_dcee/ES201.tscn",
	"ES103": "res://SCENES/DIET_DCEE_CEIT/DCEE-BUILDING/ground_floor_dcee/ES103.tscn",
	"ES101": "res://SCENES/DIET_DCEE_CEIT/DCEE-BUILDING/ground_floor_dcee/ES101.tscn",
	"DEFAULT": "res://SCENES/DIET_DCEE_CEIT/DIET-BUILDING/ground_floor_diet/diet_groundfloor.tscn"
}

var prof_scene_map = {
	"ES201": "res://CHARACTERS/PROF/TEACHER-ITC201.tscn",
	"ES103": "res://CHARACTERS/PROF/TEACHER-ITC402.tscn",
	"ES101": "res://CHARACTERS/PROF/TEACHER-ITC403.tscn",
	"DEFAULT": "res://SCENES/DIET_DCEE_CEIT/DIET-BUILDING/ground_floor_diet/diet_groundfloor.tscn"
}

@onready var prof_spawn_point = $ProfessorSpawnPoint

# --- DATA: The "Active" Dialogue (starts empty) ---
var dialogue_data = []
var dialogue_library = {
"ES201_Day36": [
	{"text": "Prof: Good Day class, and welcome to you Third Year!"},
	{"text": "Prof: What a way to start your journey by introducing you to your new subject course, Methods of Research."},
	{ "text": "Prof: Some of you think this class is just about writing a long paper to graduate." },
	{ "text": "Prof: You are wrong. This class is about the difference between 'Opinion' and 'Fact'." },
	{ "text": "Prof: In the age of the internet, anyone can say anything." },
	{ "text": "Prof: A researcher does not accept these statements. A researcher asks: 'What is the evidence?' 'How was it measured?' 'Can it be repeated?'" },
	{ "text": "Prof: Over the next semester, you will stop being consumers of information and start being producers of knowledge." },
	{ "text": "Prof: It will be tedious. It will be frustrating. But it's a part of your journey." },
	{"text": "Prof: We'll start with our new lesson next week, Class Dismissed."}
],
"ES201_Day43": [
	{ "text": "Prof: Today, we choose your weapon. There are two main ways to study reality: Quantitative and Qualitative." },
	{ "text": "Prof: Quantitative is about numbers, statistics, and 'How Many'. Qualitative is about words, meanings, and 'Why'." },
	{ "text": "Prof: Let's test your intuition. If I want to know exactly what percentage of students in this room are asleep right now," },
	{ 
		"text": "Prof: Which method do I use?",
		"options": [
			{ 
				"label": "Quantitative.", 
				"response_text": "Prof: Correct. You can count sleeping students. It is objective. It is a statistic." 
			},
			{ 
				"label": "Qualitative.", 
				"response_text": "Prof: No. Asking them 'how it feels to sleep' would be qualitative. Counting them is purely quantitative." 
			}
		]
	},
	{ "text": "Prof: Now, if I want to know *why* they are sleeping—is it boredom? Exhaustion?—I need to ask them." },
	{ "text": "Prof: That is Qualitative. It gives you depth, while Quantitative gives you breadth. Your thesis will likely need one, or perhaps both." },
	{ "text": "Prof: For next week, ponder and think which method suits your specific project idea." }
],
"ES201_Day50": [
	{ "text": "Prof: We have reached the end. You know how to gather data and how to analyze it." },
	{ "text": "Prof: But before I release you, we must talk about the Do's and Dont's." },
	{ "text": "Prof: Research Ethics. Plagiarism, Fabrication, and Falsification." },
	{ "text": "Prof: Imagine you spent six months on your experiment, but the data proves your hypothesis is wrong: It ruins your paper. " },
	{ 
		"text": "Prof: What do you do?",
		"options": [
			{ 
				"label": "Tweak the numbers slightly.", 
				"response_text": "Prof: That is 'Falsification'. In the real world, that gets your degree revoked and your career destroyed. Never do it." 
			},
			{ 
				"label": "Report the failure.", 
				"response_text": "Prof: Yes. Negative results are still results! Knowing what *doesn't* work is valuable scientific knowledge." 
			}
		]
	},
	{ "text": "Prof: Science relies on trust. If we cannot trust your data, your research is worthless, no matter how well-written it is." },
	{ "text": "Prof: Be honest. Be rigorous. And good luck with your Thesis. You will need it." },
	{ "text": "Prof: See you around class. Class dismissed." }
],
"ES103_Day36": [
	{"text": "Prof: Good day, and welcome to your third year class. I will be you professor."},
	{ "text": "Prof: Welcome to Networks and Communications. In this course, we study how data moves between devices." },
	{ "text": "Prof: We will cover the hardware, such as routers and switches, and the software rules, known as protocols." },
	{ "text": "Prof: Our main framework will be the OSI Model. You will learn how a click on a website is converted into electrical signals, transmitted across cables, and reassembled on a server." },
	{ "text": "Prof: This subject requires memorization of standards and protocols. Pay attention to the details." },
	{"text": "Prof: But before everything, this will be our classroom for this subjects and this is our house rules:"},
	{"text": "(explains the house rules and grading system to the whole class)"},
	{ "text": "Prof: Make sure you listed your name inside our attendance sheet. Class Dismissed." }
],
"ES103_Day43": [
	{ "text": "Prof: Today, we look at the physical layer and data link layer devices. Specifically, how we connect multiple computers." },
	{ "text": "Prof: Two common devices are the **Hub** and the **Switch**. They look identical physically, but they function differently." },
	{ 
		"text": "Prof: If Computer A sends a message to Computer B through a Hub, who actually receives that message?",
		"options": [
			{ 
				"label": "Only Computer B.", 
				"response_text": "Prof: Incorrect. That describes a Switch. A Hub does not know who is who." 
			},
			{ 
				"label": "All connected computers.", 
				"response_text": "Prof: Correct. A Hub simply copies the signal to every port. It is inefficient and causes traffic." 
			}
		]
	},
	{ "text": "Prof: A Switch is 'smart'. It learns the addresses of connected devices and sends data only to the intended recipient." },
	{ "text": "Prof: In modern networks, we almost always use Switches to reduce collision domains." },
	{ "text": "Prof: Class dismissed. Hope you learned something today. Prepare for a quiz next week." }
],
"ES103_Day50" : [
	{"text" : "Prof: Good day class."},
	{"text" : "Prof: Did you prepare for our quiz today?"},
	{"text" : "Prof: Prepare your ballpens and your stock knowledges. The quiz for today is 5 items."},
	{"text" : "Prof: Goodluck class."}
],
"ES101_Day39": [
	{"text": "Prof: Good afternon, third years. Please settle down."},
	{ "text": "Prof: This is Discrete Structures. I'm looking forward to this semester." },
	{ "text": "Prof: First, the house rules: Please silence your phones, and don't hesitate to ask questions. I want this to be interactive." },
	{ "text": "Prof: Now, why study this? In Calculus, you study continuous lines—things that flow smoothly. But computers don't flow. They switch." },
	{ "text": "Prof: A computer is either On or Off. 0 or 1. True or False. There is no 'in-between'." },
	{ "text": "Prof: This course teaches you the math of the digital world: Logic, Sets, and Algorithms. It’s the language your code actually speaks." },
	{"text": "Prof: Hope you got the gist of the course. See you next week class. Class dismissed."}
],
"ES101_Day46": [
	{ "text": "Prof: Good morning! Today we start with the building blocks of logic: The **Proposition**." },
	{ "text": "Prof: A proposition is simply a declarative statement that is either True or False, but never both." },
	{ "text": "Prof: For example, 'The Philippines is in Asia' is a proposition. It is True. '2 + 2 = 5' is also a proposition. It is False." },
	{ "text": "Prof: However, 'What time is it?' is *not* a proposition. It's a question. 'Run faster!' is not a proposition. It's a command." },
	{ "text": "Prof: In programming, think of this as a Boolean. If you can't assign it a `true` or `false` value, it's not a proposition." },
	{"text": "Prof: Remember what proposition is, because you'll encounter the term more frequently as we divulge deeper."},
	{"text": "Prof: Class Dismissed, see you next week."}
],
"ES101_Day53": [
	{"text": "Prof: Good day class. Did anyone remember what our last topic was?"},
	{ "text": "Prof: Last time we defined Propositions. Today, we combine them using **Logical Operators**." },
	{ "text": "Prof: You already use these in your `if` statements. We have Conjunction (AND), Disjunction (OR), and Negation (NOT)." },
	{ "text": "Prof: Let's look at the 'AND' operator. For an AND statement to be true, *both* parts must be true. If even one is false, the whole thing fails." },
	{ "text": "Prof: Contrast that with 'OR'. For an OR statement, you only need *one* part to be true." },
	{ "text": "Prof: We use **Truth Tables** to map out every possible outcome." },
	{"text": "Prof: I want everyone to self study more about truth tables, and how to draft them."},
	{"text": "Prof: Class Dismissed, everyone. See you around class!"}
],
"ES201_Day58": [
	{ "text": "Prof: Welcome to the Programming Languages course. I am glad to see you all, seniors." },
	{ "text": "Prof: House rules: Late submissions are not accepted, and Attendance is a must." },
	{ "text": "Prof: In this class, we do not learn 'how to code' in Python or C++. We analyze how Python and C++ work." },
	{ "text": "Prof: We will study Syntax, Semantics, Data Types, and the differences between Paradigms like Object-Oriented and Functional programming." },
	{ "text": "Prof: By the end of this term, you should be able to look at any new language and understand its structure immediately." },
	{"text": "Prof: See you next week, dismissed."}
],
"ES201_Day65": [
	{ "text": "Prof: Good morning. Today, we define the two most critical terms in language design: **Syntax** and **Semantics**." },
	{ "text": "Prof: **Syntax** refers to the structure or grammar of the code. **Semantics** refers to the meaning or logic behind that code." },
	{ "text": "Prof: Consider the statement: `int x = \"hello\";` in C++. The syntax is technically valid (Type Variable = Value)." },
	{ 
		"text": "Prof: However, the compiler rejects it. Why?",
		"options": [
			{ 
				"label": "It is a Syntax Error.", 
				"response_text": "Prof: Incorrect. The structure is fine. The placement of the equals sign and semicolon is correct." 
			},
			{ 
				"label": "It is a Semantic Error.", 
				"response_text": "Prof: Correct. The meaningful logic is flawed because you cannot assign a String value to an Integer variable." 
			}
		]
	},
	{ "text": "Prof: A program can have perfect grammar (Syntax) but do the wrong thing (Semantics). Logic bugs are usually semantic errors." },
	{ "text": "Prof: Hope you learned something. Class Dismissed." }
],
"ES201_65": [
	{ "text": "Prof: Hello class. Last time we discussed language design. Today, we discuss implementation." },
	{ "text": "Prof: There are two main ways to execute code: **Compilation** and **Interpretation**." },
	{ "text": "Prof: A **Compiler** (like C++) translates the entire source code into machine code *before* execution. An **Interpreter** (like Python) translates and executes it line-by-line." },
	{ 
		"text": "If you are building a high-performance video game engine, which method do you choose?",
		"options": [
			{ 
				"label": "Interpretation.", 
				"response_text": "Prof: No. Interpreters have overhead because they translate while the program is running. It is too slow for real-time graphics." 
			},
			{ 
				"label": "Compilation.", 
				"response_text": "Prof: Exactly. Compilers do the heavy lifting beforehand, creating a highly optimized binary file that runs very fast." 
			}
		]
	},
	{ "text": "Prof: Note that modern languages like Java use a hybrid approach (Bytecode)." },
	{ "text": "Prof: Goodluck to your defense this week, class. See you around and class dismissed." }
],
"ES103_Day60": [
	{ "text" : "Prof: Welcome Class. and welcome to your Contemporary World course. I'm expecting full participation from all of you."},
	{ "text": "Prof: This course is about **Globalization**. It is about how a virus in one country can shut down the entire world in weeks." },
	{ "text": "Prof: It is about how your shoes were designed in the US, made in Vietnam, and sold in the Philippines." },
	{ "text": "Prof: We will study the structures that bind us together. Check the syllabus for our reading list, and Class Dismissed." }
],
"ES103_Day67": [
	{ "text": "Prof: Good morning. Today, we define our main topic: **Globalization**." },
	{ "text": "Prof: Many people think globalization is just about trading goods or using the internet. But it is much broader than that." },
	{ "text": "Prof: Manfred Steger defines it as the 'expansion and intensification of social relations and consciousness across world-time and world-space.'" },
	{ 
		"text": "If I buy a product from US and it arrives tomorrow, what does that represent?",
		"options": [
			{ 
				"label": "Expansion of relations.", 
				"response_text": "Prof: Yes. You are connecting with a seller thousands of miles away as if they were your neighbor." 
			},
			{ 
				"label": "Intensification of relations.", 
				"response_text": "Prof: Also yes. The speed and volume of these interactions are increasing every day." 
			}
		]
	},
	{ "text": "Prof: It means our local lives are shaped by global events. A war in Europe affects the gas price in your local station. That is globalization." },
	{"text": "Prof: Dismissed, see you next week class."}
],
"ES103_Day74": [
	{ "text": "Prof: Welcome back. Last time we defined Globalization. Today, we ask: When did it start?" },
	{ "text": "Prof: It didn't start with the Internet. It started thousands of years ago with the **Silk Road** connecting China to Europe." },
	{"text": "Prof: However, the first 'modern' global trade network that connected the Americas, Asia, and Europe was established in 1565."},
	{ 
		"text": "Prof: Do you know what it was called?",
		"options": [
			{ 
				"label": "The Galleon Trade.", 
				"response_text": "Prof: Correct! The Manila-Acapulco Galleon Trade connected Asia to the Americas. It was the birth of the global economy." 
			},
			{ 
				"label": "The Industrial Revolution.", 
				"response_text": "Prof: Not quite. The Industrial Revolution came later. The Galleon Trade was the first time all major continents were linked by trade routes." 
			}
		]
	},
	{ "text": "Prof: The Philippines played a huge role in the history of globalization. We were the hub that connected East and West." },
	{ "text": "Prof: That will be all for this semester, goodluck on your defense. Class dismissed." }
],
	"DEFAULT": [
		{"text": "The room is quiet. No class is currently in session."},
		{"text": "I guess today's class is vacant."}
	]
}

func _ready():
	spawn_professor()
	# 1. Decide WHICH dialogue to play based on Global conditions
	load_correct_dialogue()

	# 2. INSTANTLY snap camera to the start position
	camera.position = cam_start.position
	
	# 3. Begin the scene
	start_lecture()

func load_correct_dialogue():
	# Construct the unique key based on Global variables
	# Example Result: "ITC201_Day1"
	# Make sure your Global.gd has these variables!
	var room_name = GameManager.current_lecture_room if "current_lecture_room" in GameManager else "ITC201"
	var day_num = GameManager.current_day if "current_day" in GameManager else 1
	
	var dynamic_key = room_name + "_Day" + str(day_num)
	print("LectureScene: Attempting to load key: ", dynamic_key)
	
	# Check the library
	if dialogue_library.has(dynamic_key):
		dialogue_data = dialogue_library[dynamic_key]
	else:
		print("LectureScene: Key not found. Loading DEFAULT.")
		dialogue_data = dialogue_library["DEFAULT"]

func start_lecture():
	# Emit signal so mobile UI knows to hide
	lecture_started.emit() 
	
	start_camera_pan()
	is_dialogue_active = true
	dialogue_box.visible = true
	show_current_line()

func start_camera_pan():
	var tween = create_tween()
	# Move from CURRENT position (Start) to the END marker position
	tween.tween_property(camera, "position", cam_end.position, pan_duration).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func show_current_line():
	if current_line_index < dialogue_data.size():
		var line_data = dialogue_data[current_line_index]
		
		text_label.text = line_data["text"]
		text_label.visible_characters = 0
		is_typing = true
		
		if type_tween: type_tween.kill()
		type_tween = create_tween()
		
		var time = text_label.text.length() * dialogue_speed
		
		type_tween.tween_property(text_label, "visible_characters", text_label.text.length(), time)
		
		# Connect finished signal to our logic checker
		type_tween.finished.connect(on_typing_finished.bind(line_data))
		
	else:
		end_dialogue()

func on_typing_finished(line_data):
	# 1. Ensure typing status is off
	is_typing = false
	
	# 2. Check for options
	if line_data.has("options"):
		# Show the buttons AND lock the player input
		show_options(line_data["options"])
	else:
		# Do nothing. The player is free to press Space to go to the next line.
		pass

func show_options(options):
	is_waiting_for_choice = true
	
	for opt in options:
		var btn = Button.new()
		btn.text = opt["label"]
		btn.focus_mode = Control.FOCUS_NONE
		
		# FIXED: Pass the WHOLE dictionary using .bind()
		# This sends {label: "Yes", response_text: "..."} to the next function
		btn.pressed.connect(on_option_clicked.bind(opt))
		
		option_list.add_child(btn)

func on_option_clicked(opt_data):
	# 1. Clear buttons
	for child in option_list.get_children():
		child.queue_free()
	
	is_waiting_for_choice = false
	
	# 2. HANDLE DATA (Check for both types)
	
	# Case A: It has a simple one-line response
	if opt_data.has("response_text"):
		var new_line = { "text": opt_data["response_text"] }
		dialogue_data.insert(current_line_index + 1, new_line)

	# Case B: It has a multi-line follow up (Array)
	elif opt_data.has("follow_up"):
		var lines = opt_data["follow_up"]
		# Loop backwards to insert them in the correct order
		for i in range(lines.size() - 1, -1, -1):
			var new_line = { "text": lines[i] }
			dialogue_data.insert(current_line_index + 1, new_line)

	# 3. Advance dialogue
	current_line_index += 1
	show_current_line()

func _input(event):
	# Only listen if dialogue is active and the key is pressed
	if is_dialogue_active and event.is_action_pressed("ui_accept"):
		
		# HARD BLOCK: If options are visible, IGNORE this key press.
		if is_waiting_for_choice:
			return

		# Logic for skipping text vs next line
		if is_typing:
			rush_text()
		else:
			current_line_index += 1
			show_current_line()

func rush_text():
	# 1. Kill the typing animation
	if type_tween:
		type_tween.kill() 
		type_tween = null
	
	# 2. Show all text immediately
	text_label.visible_characters = -1
	is_typing = false
	
	# 3. Manually trigger the finish logic
	var current_line = dialogue_data[current_line_index]
	on_typing_finished(current_line)

func end_dialogue():
	# Emit signal so mobile UI can reappear before transition (if needed)
	lecture_finished.emit() 
		
	is_dialogue_active = false
	dialogue_box.visible = false
	
	# 1. Get the current room ID (e.g., "ITC402")
	var current_room_id = "DEFAULT"
	if "current_lecture_room" in GameManager:
		current_room_id = GameManager.current_lecture_room
	
	print("Lecture Ended. Transitioning to room ID: ", current_room_id)

	# 2. Find the matching file path in our Dictionary
	var target_path = ""
	
	if room_scene_map.has(current_room_id):
		target_path = room_scene_map[current_room_id]
	else:
		print("ERROR: Room ID '" + current_room_id + "' not found in room_scene_map. Using Default.")
		target_path = room_scene_map["DEFAULT"]

	# 3. Trigger the Scene Changer
	# Optional: You can add a spawn point name if your rooms have specific spawn markers for entering from a lecture
	SceneChanger.change_scene_to_file(target_path, "Lecture_SpawnPoint")

func spawn_professor():
	# 1. Determine which room we are in
	var current_room = "DEFAULT"
	if "current_lecture_room" in GameManager:
		current_room = GameManager.current_lecture_room
	
	# 2. Get the file path
	var scene_path = prof_scene_map["DEFAULT"]
	if prof_scene_map.has(current_room):
		scene_path = prof_scene_map[current_room]
	else:
		print("No professor scene found for " + current_room + ". Loading Default.")
	
	# 3. Load and Instance the Scene
	# Check if file exists first to avoid crashes
	if ResourceLoader.exists(scene_path):
		var prof_scene = load(scene_path)
		var prof_instance = prof_scene.instantiate()
		
		# 4. Clean up any previous professor (Safety check)
		for child in prof_spawn_point.get_children():
			child.queue_free()
		
		# 5. Add the new professor to the scene
		prof_spawn_point.add_child(prof_instance)
		
		# Optional: If your tscn root is not centered, reset position
		prof_instance.position = Vector2.ZERO
	else:
		push_error("Professor scene not found at path: " + scene_path)
