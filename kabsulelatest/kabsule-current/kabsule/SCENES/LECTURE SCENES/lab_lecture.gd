extends Node2D

# --- Configuration ---
@export var pan_duration: float = 20.0    # Duration in seconds
@export var dialogue_speed: float = 0.05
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

var room_scene_map = {
	"CCL302": "res://SCENES/third_floor_dit/CCL302.tscn",
	"CCL304": "res://SCENES/third_floor_dit/CCL304.tscn",
	"CCL202": "res://SCENES/second_floor_dit/CCL202.tscn",
	"DEFAULT": "res://SCENES/ground_floor_dit/Ground_Floor_DIT.tscn" 
}

var prof_scene_map = {
	"CCL302": "res://CHARACTERS/PROF/TEACHER-ITC401.tscn",
	"CCL304": "res://CHARACTERS/PROF/TEACHER-ITC402.tscn",
	"CCL202": "res://CHARACTERS/PROF/TEACHER-ITC403.tscn",
	"DEFAULT": "res://SCENES/ground_floor_dit/Ground_Floor_DIT.tscn" 
}

@onready var prof_spawn_point = $ProfessorSpawnPoint

# --- DATA: The "Active" Dialogue (starts empty) ---
var dialogue_data = []

# --- LIBRARY: All dialogues for all rooms/days go here ---
var dialogue_library = {
	# --- ITC 201 SCENES ---
	"CCL302_Day1": [
	{ "text": "Prof: Alright, settle down everyone. Please take your seats." },
	{ "text": "Prof: Good morning, class. Welcome to CEIT Department." },
	{ "text": "Prof: This will be your schedule for your Laboratory for Com Prog 1." },
	{ "text": "Prof: I will be your instructor for this semester. My name is Professor Miguel." },
	{ "text": "Prof: Make sure to participate in activities and be attentive. You can't learn coding just by watching me." },
	{ "text": "Prof: The syllabus is on the board. Copy it now." },
	{ 
		"text": "Prof: Do you have any questions?", 
		"options": [
			{ 
				"label": "No, Sir.", 
				"response_text": "Prof: Good. I like a quiet class." 
			},
			{ 
				"label": "Is attendance required?", 
				"response_text": "Prof: It's 10% of your grade. You decide if that matters." 
			}
		]
	},
	{ "text": "Prof: Okay, class dismissed. See you next week." }
],

	"CCL304_Day2": [
		{"text": "No one seems to be here, I guess there is no class."}
	],
	
	"CCL202_Day2": [
		{ "text": "Prof: Good day, everyone! Welcome to Introduction to Computing." },
		{ "text": "Prof: I'll be your instructor for this semester." },
		{ "text": "Prof: We’ll be jumping straight into our first Laboratory activity next week, so please come prepared." },
		{ "text": "Prof: I know you're probably tired of the 'introduce yourself' game by now, so we'll skip that." },
		{ 
			"text": "Prof: Instead, we'll start next week with a quick briefing.",
			"options": [
				{ 
					"label": "Sounds good!", 
					"response_text": "Prof: Glad you think so." 
				},
				{ 
					"label": "Do we need to install anything?", 
					"response_text": "Prof: No need. The lab computers have everything you need installed." 
				}
			]
		},
		{ "text": "Prof: That’s all for today. Enjoy your lunch. Class dismissed." }
	],
	
"CCL302_Day8": [
	{ "text": "Prof: Welcome to your first lab session for Computer Programming. Today, we're looking at the only language a CPU actually understands." },
	{ "text": "Prof: Binary. Everything you see on your screen—your games, your photos, even this text—is just a series of 1s and 0s." },
	{ "text": "Prof: For today's activity, I want to test your knowledge with binaries, and scavenger hunting." },
	{ "text": "Prof: You need to find the 8 notes scattered around the room, and interact with the table."},
	{ "text": "Prof: Then for the main task, convert the decimal into binary. It's that easy!" },
	{ "text": "Prof: Remember the pattern: 128, 64, 32, 16, 8, 4, 2, 1. If the bit is 1, you add that number. If it's 0, you skip it." },
	{ 
		"text": "Prof: If you finish early, then I'll might giving away additional points.",
		"options": [
			{ 
				"label": "Let's get to work!", 
				"response_text": "Prof: That's the spirit. Open your terminals and begin." 
			},
			{ 
				"label": "This looks complicated...", 
				"response_text": "Prof: Don't worry. Start from the right side and move left. You'll see the pattern quickly." 
			}
		]
	},
	{ "text": "Prof: I'll be walking around to check your progress. You have until the end of the hour." },
	{ "text": "Prof: Good luck, class. Start computing." }
],
"CCL202_Day9": [
	{ "text": "Prof: Good morning. Today we are stripping away the complexity and asking: What is a computer?" },
	{ "text": "Prof: At its core, every computer—from a calculator to a supercomputer—follows the same four-step cycle." },
	{ "text": "Prof: Input. Process. Output. Storage." },
	{ "text": "Prof: You give it data (Input), the CPU works on it (Process), and it shows you the result (Output)." },
	{ 
		"text": "Prof: When you click a mouse button, what part of the cycle is that?",
		"options": [
			{ 
				"label": "That is Input.", 
				"response_text": "Prof: Correct. You are sending a signal into the machine." 
			},
			{ 
				"label": "That is Output.", 
				"response_text": "Prof: Incorrect. The click is the command you give. The action on screen is the Output." 
			}
		]
	},
	{ "text": "Prof: It sounds simple, but billions of these cycles happen every second." },
	{ "text": "Prof: Without Input, the computer doesn't know what to do. Without Output, you don't know what it did." },
	{ "text": "Prof: That's it for today, kindly prepare a for a quiz." },
	{ "text": "Prof: Class dismissed." }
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
		
		# FIX: We use .bind(opt) to pass the WHOLE dictionary to the function.
		# This allows the next function to check if it has "response_text" or "follow_up"
		btn.pressed.connect(on_option_clicked.bind(opt))
		
		option_list.add_child(btn)
		
func on_option_clicked(opt_data):
	# 1. Clear buttons
	for child in option_list.get_children():
		child.queue_free()
	
	is_waiting_for_choice = false
	
	# 2. HANDLE DATA INSERTION
	
	# CASE A: Simple "response_text" (Single String) - This matches your current data
	if opt_data.has("response_text"):
		var new_line = { "text": opt_data["response_text"] }
		dialogue_data.insert(current_line_index + 1, new_line)
		
	# CASE B: Complex "follow_up" (Array of Strings) - For future use
	elif opt_data.has("follow_up"):
		var follow_up_lines = opt_data["follow_up"]
		# Loop in reverse to insert them in correct order at the same index
		for i in range(follow_up_lines.size() - 1, -1, -1):
			var new_line = { "text": follow_up_lines[i] }
			dialogue_data.insert(current_line_index + 1, new_line)
	
	# 3. Advance to the newly inserted line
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
