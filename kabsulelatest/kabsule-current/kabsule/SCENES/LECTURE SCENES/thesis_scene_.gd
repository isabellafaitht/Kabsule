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
@onready var dialogue_box = $CanvasLayer/DialogueBox
@onready var text_label = $CanvasLayer/DialogueBox/RichTextLabel
@onready var background_sprite = $Lecture  
@onready var option_list = $CanvasLayer/DialogueBox/OptionList

# --- State ---
var is_waiting_for_choice: bool = false
var current_line_index: int = 0
var is_dialogue_active: bool = false
var is_typing: bool = false
@onready var cam_start = $CamStart
@onready var cam_end = $CamEnd

# --- SCENE MAPPING ---
# MAP THE ROOM CODE -> TO THE ACTUAL .TSCN FILE
var room_scene_map = {
	"DEFAULT": "res://SCENES/ground_floor_dit/classroom.tscn"
}

@onready var prof_spawn_point = $ProfessorSpawnPoint

# --- DATA: The "Active" Dialogue (starts empty) ---
var dialogue_data = []
var dialogue_library = {
	"Day57": [
	{ "text": "Leader: Okay, we're officially a group. We need a topic for next week or Sir will grill us." },
	{ "text": "Member_1: Why don't we do a game? I know we're good at that." },
	{ "text": "Leader: We can't just do a 'game'. It needs to be educational or solve a problem. How about a Gamified Campus Orientation System?" },
	{ "text": "Member_2: That works! We can recreate the CEIT building in 2D pixel art. New students play it to learn where the labs and offices are." },
	{ "text": "Member_3: I can handle the pixel art assets. I'll make the tilesets for the hallways." },
	{ "text": "Leader: Perfect. I'll handle the Engine coding. Member 2, you handle the documentation and Chapter 1." },
	{ "text": "Member_1: I'll research the 'Gamification' theories so we have a valid Research Gap. Let's meet at the library tomorrow." }
],
"Day64": [
	{"text": ""+GameData.player_name+": Are you sure that they will accept our idea?"},
	{"text" :"Member_1: I'm very sure of it! It's a unique idea too, most of them chose to opt to do websites and applications."},
	{"text": "Leader: Yeah, wish us luck."}
],
"Day71": [
	{"text" : "Leader: Everyone, let's have our final review on Friday. Whose house or dorm is available?"},
	{"text": GameData.player_name + ": We can use my room on my dorm. I'm living by myself only, we can use that."},
	{"text": "Leader: Okay everyone, let's meet at " + GameData.player_name +"'s dorm at Friday, 9am sharp."}
]
}

func _ready():
	# 1. Decide WHICH dialogue to play based on Global conditions
	load_correct_dialogue()
	camera.position = cam_start.position
	# 3. Begin the scene
	start_lecture()

func load_correct_dialogue():
	# Construct the unique key based on Global variables
	# Example Result: "ITC201_Day1"
	# Make sure your Global.gd has these variables!
	var room_name = GameManager.current_lecture_room if "current_lecture_room" in GameManager else "ITC201"
	var day_num = GameManager.current_day if "current_day" in GameManager else 1
	
	var dynamic_key = "Day" + str(day_num)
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
