extends Node2D

# --- Configuration ---
@export var pan_duration: float = 20.0    # Duration in seconds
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
@onready var background_sprite = $Lecture  
@onready var option_list = $CanvasLayer/DialogueBox/OptionList

# --- State ---
var is_waiting_for_choice: bool = false
var current_line_index: int = 0
var is_dialogue_active: bool = false
var is_typing: bool = false

# --- SCENE MAPPING ---
# MAP THE ROOM CODE -> TO THE ACTUAL .TSCN FILE
var room_scene_map = {
	"ITC201": "res://SCENES/second_floor_dit/ITC201.tscn",
	"ITC404": "res://SCENES/fourth_floor_dit/ITC404.tscn",
	"ITC403": "res://SCENES/fourth_floor_dit/ITC403.tscn",
	"ITC401": "res://SCENES/fourth_floor_dit/ITC401.tscn",
	"ITC402": "res://SCENES/fourth_floor_dit/ITC402.tscn",
	"thesis_scene": "res://SCENES/LECTURE SCENES/thesis_scene_.tscn",
	"DEFAULT": "res://SCENES/ground_floor_dit/Ground_Floor_DIT.tscn" 
}

var prof_scene_map = {
	"ITC201": "res://CHARACTERS/PROF/TEACHER-ITC201.tscn",
	"ITC404": "res://CHARACTERS/PROF/TEACHER-ITC404.tscn",
	"ITC403": "res://CHARACTERS/PROF/TEACHER-ITC403.tscn",
	"ITC401": "res://CHARACTERS/PROF/TEACHER-ITC401.tscn",
	"ITC402": "res://CHARACTERS/PROF/TEACHER-ITC402.tscn",
	
	"DEFAULT": "res://SCENES/Characters/Professors/Prof_Generic.tscn"
}

@onready var prof_spawn_point = $ProfessorSpawnPoint

# --- DATA: The "Active" Dialogue (starts empty) ---
var dialogue_data = []
var dialogue_library = {
"ITC201_Day1": [
	{"text": "Prof: Good Morning Everyone, and welcome to your first day of class."},
	{"text": "Prof: My name is Sir Miguel, and I will be your instructor for Computer Programming - Lecture."},
	{"text": "Prof: But for our first day, I want to know everyone one by one."},
	{
		"text": "Prof: Did everyone prepare for their introduction?",
		"options": [
			{ 
				"label": "Yes", 
				# CHANGE: Using a list called "follow_up" for multiple lines
				"follow_up": [
					"Prof: Okay, let’s have you and introduce yourself to everybody.",
					"Student: My name is " + str(GameData.player_name) + ".",
					"Prof: Hello " + str(GameData.player_name) + ", thank you for introducing yourself. Take a seat."
				]
			},
			{ 
				"label": "No", 
				"follow_up": [
					"Prof: It’s okay class, I’m sure I’ll be familiarized with all of you as our course goes."
				]
			}
		]
	},
	{"text": "Prof: Thank you students, that will be all for today’s time."},
	{"text": "Prof: I’ll meet everyone next week, within the same schedule."},
	{"text": "Prof: Don’t be late, we’re having our first lecture for our subject."},
	{"text": "Prof: Class Dismissed."}
],
"ITC404_Day1": [
	{ "text": "Prof: Quiet. If you're still talking, get out." },
	{ "text": "Prof: This is ITC404: Mathematics in the Modern World. Sit properly." },
	{ "text": "Prof: This will be your schedule. Memorize it. I don't repeat myself." },
	{ "text": "Prof: We are skipping introductions. Let's proceed to House Rules." },
	{ "text": "Prof: Rules. Listen closely because I have zero tolerance for incompetence." },
	{ "text": "Prof: One: I hate late students. I will not recognize your presence." },
	{ "text": "Prof: Two: Participation is mandatory. If I call your name and refused to stand up, you're marked absent." },
	{ 
		"text": "Prof: Three: Do not be absent. I don't accept excuses.",
		"options": [
			{ "label": "Yes, Sir.", "response_text": "Prof: We'll see if you can keep that promise." },
			{ "label": "What if I get sick?", "response_text": "Prof: Then bring a medical certificate or fail. Simple." }
		]
	},
	{ "text": "Prof: First lesson is next week. Read Chapter 1 in advance." },
	{ "text": "Prof: Dismissed. Leave quietly." }
],
	"ITC403_Day2": [
		{ "text": "Prof: Hello everyone. Please take your seats. We'll make this meeting brief." },
		{ "text": "Prof: Here is the schedule for ITC403: Discrete Mathematics." },
		{ "text": "Prof: We won't dive into the heavy theories today. We'll start our discussion next week." },
		{ 
			"text": "Prof: Do not be late, and do not be absent.",
			"options": [
				{ "label": "Noted, Sir.", "response_text": "Prof: Good. That's nice to hear." },
				{ "label": "Is it hard?", "response_text": "Prof: Only if you miss my lectures." }
			]
		},
		{ "text": "Prof: That is all for now. Thank you, class. You are dismissed." }
	],
	
	"ITC401_Day4": [
		{ "text": "Prof: Good day class! I hope everyone is having a blast during your first week!" },
		{ "text": "Prof: I will be your instructor for Ethics. Before we start, I want to know everyone’s name." },
		{ 
			"text": "Prof: Let's start with you. What is your name, darling?",
			"options": [
				{ 
					"label": "I'm " + GameData.player_name, # Inject name into button label
					"response_text": "Prof: Hello, " + GameData.player_name + "! That is a lovely name." 
				},
				{ 
					"label": "I prefer not to say...", 
					"response_text": "Prof: I understand. We'll get to know each other better in time, don't worry." 
				}
			]
		},
		{ "text": "Prof: Thank you everyone for sharing. I hope we become closer as the semester goes by." },
		{ "text": "Prof: That will be all for today. Class dismissed!" }
	],
	"ITC402_Day5": [
		{ "text": "Prof: Good day, everyone. Welcome to Purposive Communication." },
		{ "text": "Prof: Before we begin, we must establish our Classroom Decorum." },
		{ "text": "Prof: The grading system and house rules are projected on the screen. Read them carefully." },
		{ "text": "(flashes the grading system and house rules on the screen)" },
		{ "text": "Prof: For today, I will spare you the trouble of introducing yourselves individually." },
		{ 
			"text": "Prof: However, next week, submit an Index Card with your Name, Address, and a 2x2 picture.",
			"options": [
				{ "label": "What size of index card?", "response_text": "Prof: Standard 1/8 size." },
				{ "label": "Noted, Ma'am/Sir.", "response_text": "Prof: Good. I appreciate students who follow instructions." }
			]
		},
		{ "text": "Prof: Listen closely: No index card, no attendance. I use these for recitation." },
		{ "text": "Prof: That is all. Class dismissed." }
	],
	
	"ITC201_Day8": [
	{ "text": "Prof: Good morning, class. Today we're stepping back in time to see where programming actually started." },
	{ "text": "Prof: Most people think programming started with the first computer, but it's much older than that." },
	{ "text": "Prof: Does anyone know who is considered the first computer programmer in history?" },
	{ "text": "Prof: It was a woman named Ada Lovelace. Back in the 1840s." },
	{ 
		"text": "Prof: She wrote an algorithm for a machine that didn't even exist yet!",
		"options": [
			{ 
				"label": "A machine that didn't exist?", 
				"response_text": "Prof: Exactly! She was working with Charles Babbage on his 'Analytical Engine'—the blueprint for the first computer." 
			},
			{ 
				"label": "Wait, in the 1800s?", 
				"response_text": "Prof: Yes. While Babbage focused on the hardware, Ada saw the potential for the machine to follow instructions." 
			}
		]
	},
	{ "text": "Prof: Fast forward to the 1940s. Early computers were programmed by physically flipping switches and plugging in cables." },
	{ "text": "Prof: Does anyone know what changed in the 1970s that defined modern programming?" },
	{ "text": "Prof: It was the creation of the C language at Bell Labs!" },
	{ "text": "Prof: Almost everything you use today—Windows, Linux, and even this game engine—traces back to C." },
	{ "text": "Prof: Programming history is a journey from moving physical cables to writing words that look like English." },
	{ "text": "Prof: That's all for today's lecture. Prepare for a quiz, okay?" },
	{ "text": "Prof: Class dismissed!" }
],
"ITC403_Day9": [
	{ "text": "Prof: Settle down. Today we begin with the foundation of discrete structures: Set Theory." },
	{ "text": "Prof: A 'Set' is a collection of distinct objects. The keyword here is *distinct*." },
	{ "text": "Prof: In this class, we do not care about order, and we do not care about repetition." },
	{ "text": "Prof: If I write a set as { 1, 2, 2, 3 }" },
	{ 
		"text": "Prof: How many elements are actually in that set?",
		"options": [
			{ 
				"label": "Four elements.", 
				"response_text": "Prof: Incorrect. In Set Theory, duplicates are ignored. {1, 2, 2, 3} is just {1, 2, 3}." 
			},
			{ 
				"label": "Three elements.", 
				"response_text": "Prof: Correct. The duplicate '2' is redundant. The set is simply {1, 2, 3}." 
			}
		]
	},
	{ "text": "Prof: This concept is crucial for databases and logic circuits, which we will discuss soon." },
	{ "text": "Prof: Don't come unprepared. Dismissed." }
],
"ITC401_Day11": [
	{ "text": "Prof: Ethics is a branch of Philosophy. But what does that word actually mean?" },
	{ "text": "Prof: It comes from two Greek words: 'Philos' meaning Love, and 'Sophia' meaning Wisdom." },
	{ "text": "Prof: So, strictly speaking, a philosopher is not a 'wise person'. They are a 'Lover of Wisdom'." },
	{ 
		"text": "Prof: Is there a difference between being 'Smart' and being 'Wise'?",
		"options": [
			{ 
				"label": "They are the same.", 
				"response_text": "Prof: Not quite. You can memorize a dictionary (Knowledge) but still not know how to write a poem (Wisdom)." 
			},
			{ 
				"label": "Wisdom is experience.", 
				"response_text": "Prof: Precisely! Knowledge is having data. Wisdom is knowing how and why to use that data to live a good life." 
			}
		]
	},
	{ "text": "Prof: In this class, I do not care if you memorize definitions. I care if you can *think*." },
	{ "text": "Prof: Philosophy begins with wonder. Why are we here? How should we live? What is a 'good' student?" },
	{ "text": "Prof: Class dismissed. Stay curious." }
],
"ITC402_Day12": [
	{ "text": "Prof: Good morning, Class. For today's discussion..." },
	{"text": "Prof: Today we strip language down to its mechanics."},
	{ "text": "Prof: The word 'Communication' comes from the Latin word *Communicare*, which means 'to share' or 'to make common'." },
	{ "text": "Prof: It is not a one-way street. It is a cycle involving a Sender, a Message, a Channel, a Receiver, and Feedback." },
	{ "text": "Prof: Consider this scenario: If you send a text message to a friend, but they lose their phone and never read it..."},
	{
		"text": "Prof: Did Communication actually occur?",
		
		"options": [
			{ 
				"label": "Yes, I sent it.", 
				"response_text": "Prof: Technically, no. You engaged in 'Expression', but without the Receiver decoding the message, Communication is incomplete." 
			},
			{ 
				"label": "No, they didn't get it.", 
				"response_text": "Prof: Precisely. Communication requires the message to be received and understood. Otherwise, it is just noise." 
			}
		]
	},
	{ "text": "Prof: This is why 'Feedback' is the most important part of the loop. It confirms understanding." },
	{"text": "Prof: Hope you learned and understood the discussed topic today, and prepare for a quiz class."},
	{ "text": "Prof: Class dismissed." }
],
"thesis_scene_Day57": [
	{"text" : "Prof: Good morning, my Fourth year students."},
	{ "text": "Prof: Welcome, and this is it. The final boss of your college life: The Undergraduate Thesis." },
	{ "text": "Prof: In this course, there are no quizzes and no exams. Your entire grade depends on one project and one document." },
	{ "text": "Prof: You need to build something that solves a real-world problem. It can't just be 'cool'; it has to be useful." },
	{ "text": "Prof: For this course, you need to form a group of 5 to team up and be your group for the entire semester." },
	{"text": "Prof: You can choose any of your classmates, I will not restrict you. Make sure to build you group before the day ends"},
	{ "text": "Prof: For next week, come prepared with potential topics for your thesis proposal.. Class dismissed. Start brainstorming." }
],
"thesis_scene_Day64": [
	{ "text": "Prof: Good morning. Today we discuss your Topic Proposal. Chapter 1." },
	{ "text": "Prof: The biggest reason proposals get rejected is the lack of a **Research Gap**. You cannot just build a system that already exists." },
	{ "text": "Prof: 'A Library System' is not a thesis. It's a homework assignment. Millions exist already." },
	{ 
		"text": "How would you turn a generic 'Library System' into a valid Thesis topic?",
		"options": [
			{ 
				"label": "Make it cloud-based.", 
				"response_text": "Prof: Not enough. Cloud technology is standard now. That is just a feature, not a research gap." 
			},
			{ 
				"label": "Add AI Book Recommendations.", 
				"response_text": "Prof: Yes. Integrating an algorithm to predict what students want to read adds 'Intellectual Merit'. That is a thesis." 
			}
		]
	},
	{ "text": "Prof: Your project must offer a new solution or a significant improvement. Don't just copy-paste. Innovate." },
	{"text": "Prof: I will now review your topics. Approach me for the status of your proposal. "}
],
"thesis_scene_Day71": [
	{ "text": "Prof: Alright team, listen up. Your Oral Defense is next week." },
	{ "text": "Prof: The panelists are not there to attack you. They are there to test if you actually made the system." },
	{ "text": "Prof: Two things to remember: First, know your Scope and Limitations. If they ask for a feature you didn't promise, politely point to your documentation." },
	{ "text": "Prof: Second, if your demo crashes, don't freeze. Explain why it happened and how you would fix it." },
	{"text": "Prof: Now for your schedule, for the group of " + GameData.player_name + ", you will be on Saturday, at around 12-3PM sharp"},
	{ "text": "Prof: Get some sleep. Wear your formal attire. Goodluck class and dismissed." }
],
	# --- FALLBACK (If the specific day is missing) ---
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
