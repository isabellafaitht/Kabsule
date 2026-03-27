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
	"LAB01": "res://SCENES/DIET_DCEE_CEIT/DIET-BUILDING/ground_floor_diet/LAB01.tscn",
	"LAB03": "res://SCENES/DIET_DCEE_CEIT/DIET-BUILDING/ground_floor_diet/LAB03.tscn",
	"LAB04": "res://SCENES/DIET_DCEE_CEIT/DIET-BUILDING/ground_floor_diet/LAB04.tscn",
	"DEFAULT": "res://SCENES/DIET_DCEE_CEIT/DIET-BUILDING/ground_floor_diet/diet_groundfloor.tscn"
}

var prof_scene_map = {
	"LAB01": "res://CHARACTERS/PROF/TEACHER-ITC201.tscn",
	"LAB04": "res://CHARACTERS/PROF/TEACHER-ITC404.tscn",
	"LAB03": "res://CHARACTERS/PROF/TEACHER-ITC404.tscn",
	"DEFAULT": "res://SCENES/Characters/Professors/Prof_Generic.tscn"
}

@onready var prof_spawn_point = $ProfessorSpawnPoint

# --- DATA: The "Active" Dialogue (starts empty) ---
var dialogue_data = []
var dialogue_library = {
"LAB01_Day15": [
	{ "text": "Prof: Good day. Welcome to Information Management." },
	{ "text": "Prof: We live in the 'Information Age', yet most people cannot tell the difference between Data and Information." },
	{ "text": "Prof: Data is raw. It is unorganized. It is just facts and figures without context." },
	{ "text": "Prof: If I write the number '100' on the whiteboard, " },
	{ 
		"text": "... is that Data or Information?",
		"options": [
			{ 
				"label": "It is Information.", 
				"response_text": "Prof: Incorrect. '100' what? Degrees? Miles? Apples? Without context, it tells you nothing." 
			},
			{ 
				"label": "It is Data.", 
				"response_text": "Prof: Correct. It is a raw fact. It only becomes Information when I tell you what it represents." 
			}
		]
	},
	{ "text": "Prof: Information is Data processed with Context. '100' is Data. '100% Battery Life' is Information." },
	{ "text": "Prof: In this course, we will learn how to capture Data, organize it into Databases, and turn it into useful Information." },
	{ "text": "Prof: Class dismissed." }
],
"LAB04_Day18": [
	{ "text": "Prof: Good day everyone, for this week, we will not hold any laboratories." },
	{ "text": "Prof: But before we start creating next week, we must establish our 'House Rules'. for this lab." },
	{ "text": "Prof: Rule #1: Deadlines are absolute. I am very strict when it comes to dates and time." },
	{ "text": "Prof: Rule #2: No Foods on laboratories. You can eat outside, but not inside our lab." },
	{ "text": "Prof: Rule #3: Respect. Respect the equipment, respect your peers, and respect my time." },
	{ "text": "Prof: Remember: I do not *give* grades. You *earn* them. Whether you pass or fail is entirely in your hands." },
	{ "text": "Prof: That will be all for our time, see you next week everyone." }
],
 "LAB01_Day22": [
	{ "text": "Prof: Welcome back. Last time, we learned the difference between Data and Information." },
	{ "text": "Prof: Today, we discuss where we store it. Before modern computers, we used the 'File Processing System'—essentially, independent filing cabinets." },
	{ "text": "Prof: The problem with the old way was 'Redundancy'" },
	{ "text": "Prof: If you moved to a new house, you had to update your address in three different places. If you forgot one, your records became 'Inconsistent'." },
	{ "text": "Prof: This is why we created the *DBMS* (Database Management System). It is a centralized vault." },
	{ "text": "Prof: With a DBMS, your address exists in only one place."},
	{ "text": "Prof: You change it once, and it updates everywhere. That is the power of a Database: Truth, stored in one place." },
	{ "text": "Prof: Prepare for a laboratory next week. Class Dismissed." }
],
"LAB04_Day25":[
	{"text": "Prof: Good day, everyone."},
	{"text": "Prof: For our previous lecture, we have tackled about Arrays and Linked List."},
	{"text": "Prof: Arrays are fast to read, but slow to change. Linked Lists are slow to read, but fast to change."},
	{"text": "Prof: We'll have no laboratory for today and next week."},
	{"text": "Prof: But prepare for a quiz next week on our lecture time."},
	{"text": "Prof: Class dismissed."}
],
"LAB01_Day29": [
	{"text" : "Prof: Good day, Class."},
	{"text": "Prof: As per last week, we'll hold a laboratory for this day."},
	{"text": "Prof: In line with our data and information lesson, let's hold an activity called 'Sort the Trash'"},
	{"text": "Prof: Given the different trash bins inside, I want you to think of them as our database."},
	{"text": "Prof: For this one, you need to drag the trash that will appear and sort them according to their kind."},
	{"text": "Prof: Treat the trash as our data, and we we will store it in their own databases."},
	{"text": "Prof: I'm just hoping that you still have stock knowledge about waste segregation."},
	{"text": "Prof: Goodluck, everyone. You only have 2 hours to finish the laboratory."}
],
"LAB04_Day32" :[
		{"text": "The room is quiet. No class is currently in session."},
		{"text": "I guess today's class is vacant."}
],
"LAB03_Day58": [
	{ "text": "Prof: Welcome to Game Development! It is great to see so many aspiring developer among semiors." },
	{ "text": "Prof: House rules: No playing games during lectures. We are here to analyze them, not consume them. Your final grade depends on a working prototype, not a written paper." },
	{ "text": "Prof: Let's start with the basics. Standard software (like MS Word) is 'Event-Driven'. It waits for you to click." },
	{ "text": "Prof: Games are different. They use a **Game Loop**. Input, Update, Render. This happens 60 times every second." },
	{ "text": "Prof: If this loop stops, the game freezes. We will learn how to control this chaos starting during the course of our term." },
	{"text": "Prof: See you next week class for our first lesson."}
],
"LAB03_Day65": [
	{ "text": "Prof: Good morning. Today, we look at the heart of the engine: The Update Function**." },
	{ "text": "Prof: In Godot, this is `_process()`. In Unity, it is `Update()`. This function runs once per frame." },
	{"text" :"Prof: If you tell a character to move '1 pixel' inside the Update function, and the game is running at 60 Frames Per Second (FPS),"},
	{ 
		"text": "Prof: How far do they move in one second?",
		"options": [
			{ 
				"label": "1 pixel.", 
				"response_text": "Prof: Incorrect. The function runs 60 times. So 1 pixel * 60 frames = 60 pixels." 
			},
			{ 
				"label": "60 pixels.", 
				"response_text": "Prof: Correct. The code executes every single frame. This accumulates very quickly." 
			}
		]
	},
	{ "text": "Prof: This creates a problem. If one computer runs at 60 FPS and another runs at 120 FPS, the character moves at different speeds." },
	{"text": "Prof: For our lab next week, I'll let you play an actual game. See you next week class."}
],
"LAB03_Day72": [
	{"text": "Prof: Good morning everyone, it's nice to see everyone with full attendance today."},
	{"text": "Prof: Are you all ready for our first laboratory?"},
	{"text": "Prof: The game we'll be testing today is called, 'Goblin Defender'."},
	{"text": "Prof: I want everyone to pay attention to it's details, how your character attacks, and what function seems to be running inside the console."},
	{"text": "Prof: Your goal is to not get hit by randomly spawning goblins. Once survived within the 30 seconds mark, you pass."},
	{"text" :" Prof: Goodluck class. Have fun."}
],
	# --- FALLBACK (If the specific day is missing) --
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
