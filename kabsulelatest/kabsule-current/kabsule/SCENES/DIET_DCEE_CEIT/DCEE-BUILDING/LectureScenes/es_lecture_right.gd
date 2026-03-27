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
	"ES302": "res://SCENES/DIET_DCEE_CEIT/DCEE-BUILDING/third_floor_dcee/ES302.tscn",
	"ES303": "res://SCENES/DIET_DCEE_CEIT/DCEE-BUILDING/third_floor_dcee/ES303.tscn",
	"ES401": "res://SCENES/DIET_DCEE_CEIT/DCEE-BUILDING/fourth_floor_dcee/ES401.tscn",
	"ES301": "res://SCENES/DIET_DCEE_CEIT/DCEE-BUILDING/third_floor_dcee/ES301.tscn",
	"ES403": "res://SCENES/DIET_DCEE_CEIT/DCEE-BUILDING/fourth_floor_dcee/ES403.tscn",
	"DEFAULT": "res://SCENES/DIET_DCEE_CEIT/DCEE-BUILDING/ground_floor_dcee/ground_floor_dcee.tscn"
}

var prof_scene_map = {
	"ES302": "res://CHARACTERS/PROF/TEACHER-ITC201.tscn",
	"ES303": "res://CHARACTERS/PROF/TEACHER-ITC401.tscn",
	"ES401": "res://CHARACTERS/PROF/TEACHER-ITC402.tscn",
	"ES301": "res://CHARACTERS/PROF/TEACHER-ITC403.tscn",
	"ES403": "res://CHARACTERS/PROF/TEACHER-ITC404.tscn",
	"DEFAULT": "res://CHARACTERS/PROF/TEACHER-ITC201.tscn"
}

@onready var prof_spawn_point = $ProfessorSpawnPoint

# --- DATA: The "Active" Dialogue (starts empty) ---
var dialogue_data = []
var dialogue_library = {
"ES302_Day36": [
	{"text": "Prof: Welcome students, and I hope you're having a great time being in your third year."},
	{ "text": "Prof: This is Linear Algebra. This course deals with the study of vectors, vector spaces, and linear mappings." },
	{ "text": "Prof: In your previous algebra classes, you primarily solved for single variables. In this course, we solve systems of linear equations." },
	{ "text": "Prof: We will move beyond single numbers (scalars) and start working with lists of numbers (vectors) and rectangular arrays of numbers (matrices)." },
	{ "text": "Prof: The goal is to understand how to manipulate these structures to find solutions for problems involving multiple variables at once." },
	{ "text": "Prof: With this being said, start advance studying and see you next week." }
],
"ES302_Day43": [
	{ "text": "Prof: Today, we start with the atom of Linear Algebra: The Vector." },
	{ "text": "Prof: In high school, you dealt with 'Scalars'—single numbers like 5 or 10. They have magnitude (size) but no direction." },
	{ "text": "Prof: A Vector has both **Magnitude** AND **Direction**. It is an arrow in space." },
	{ "text": "Prof: Let's try a visual test. If I have Vector A pointing strictly North, and Vector B pointing strictly East... " },
	{ 
		"text": "Prof: What happens if I add them together (A + B)?",
		"options": [
			{ 
				"label": "They cancel out.", 
				"response_text": "Prof: Incorrect. That would only happen if they pointed in opposite directions (North and South). Try again." 
			},
			{ 
				"label": "A new vector pointing Northeast.", 
				"response_text": "Prof: Correct. This is the 'Head-to-Tail' rule. The combined force pushes you diagonally." 
			}
		]
	},
	{ "text": "Prof: This is how character movement works in your games. If you press 'Forward' (Vector A) and 'Right' (Vector B) at the same time, the engine adds them to move you diagonally." },
	{ "text": "Prof: Hope everyone learned soemthing. Prepare for a Quiz next meeting. Class dismissed." }
],
"ES302_Day50" :[
	{"text": "Prof: Good morning, everyone. Did you prepare for the quiz?"},
	{"text": "Prof: I'll give you time to review, and the scope of the quiz is the one we discussed last time."},
	{"text": "Prof: Get you papers ready. We'll start in a bit."}
],
"ES303_Day38": [
	{"text" : "Prof: Good morning class, please be settled."},
	{ "text": "Prof: Welcome to Software Engineering 1. This course differentiates 'programming' from 'engineering'." },
	{ "text": "Prof: Programming is primarily about writing code to solve a specific problem. Software Engineering is about the entire lifecycle of a system." },
	{ "text": "Prof: We will not focus on syntax here. We will focus on Requirements Gathering, System Design, Testing protocols, and Maintenance." },
	{ "text": "Prof: The goal is to learn how to build software that is reliable, scalable, and maintainable by a team." },
	{ "text": "Prof: We will begin with the standard processes next meeting." },
	{"text": "Prof: Are there any questions? If none, class dismissed."}
],
"ES303_Day45": [
	{"text" :"Prof: Good morning class, let's start with our first lecture."},
	{ "text": "Prof: Today, we discuss the Software Development Life Cycle, or SDLC. This is the framework we use to structure projects." },
	{ "text": "Prof: The standard phases are: Planning, Analysis, Design, Implementation, Testing, and Maintenance." },
	{ 
		"text": "Prof: Consider a software bug or a defect. In which phase is it the most expensive to fix this error?",
		"options": [
			{ 
				"label": "The Planning Phase.", 
				"response_text": "Prof: Incorrect. Changing a plan is cheap. It is just erasing text on a whiteboard." 
			},
			{ 
				"label": "The Maintenance Phase.", 
				"response_text": "Prof: Correct. If a bug reaches the user, you have to patch the live system, migrate data, and issue apologies. It is very costly." 
			}
		]
	},
	{ "text": "Prof: This is why we emphasize the early phases. A mistake in the Requirements phase ripples down and becomes a disaster in the Maintenance phase." },
	{ "text": "Prof: Class dismissed. Prepare for a quiz next meeting." }
],
"ES303_Day52": [
	{"text" : "Prof: Good morning, and I'm hoping you have prepared for our quiz for today."},
	{"text": "Prof: DOn't worry, because it'll be only a 5 item multiple choice quiz."},
	{"text": "Prof: You know the rules, I don't want to repeat myself. Strictly no cheating."},
	{"text": "Prof: Let us start."}
],
"ES401_Day38": [
	{ "text": "Prof: Hey everyone! Welcome to Application Development. I'm excited to get started." },
	{ "text": "Prof: In your other classes, you write code for computers that stay plugged in. Here, we build for devices that move around, lose signal, and run out of battery." },
	{ "text": "Prof: We will focus on Mobile Development. It's not just about shrinking a website to fit a small screen." },
	{ "text": "Prof: It's about 'Touch' interfaces, managing limited memory, and handling sensors like GPS and Cameras." },
	{ "text": "Prof: By the end of this term, you'll be informed about the fundamentals about an working app. It's going to be fun!" },
	{"text": "Prof: We'll start our first lecture next meeting. Please be guided. Class Dismissed."}
],
"ES401_Day45": [
	{ "text": "Prof: Good morning! Today, we have to make our first big technical decision." },
	{ "text": "Prof: When building an app, you can go 'Native' (using languages specific to the device, like Kotlin for Android)," },
	{"text": "Prof: or 'Cross-Platform' (using one language for everything, like Flutter or React Native)."},
	{ 
		"text": "Prof: Imagine a client wants a high-performance 3D game that needs to access the hardware directly. Which approach would you suggest?",
		"options": [
			{ 
				"label": "Cross-Platform.", 
				"response_text": "Prof: That might be risky. Cross-platform tools add a layer of translation that can slow down heavy graphics. It's usually better for simple business apps." 
			},
			{ 
				"label": "Native.", 
				"response_text": "Prof: Spot on! Native code talks directly to the hardware without a middleman. It is faster, even if it takes more work to write." 
			}
		]
	},
	{ "text": "Prof: However, if you are just making a simple To-Do list, Cross-Platform saves you time and money since you only write the code once." },
	{ "text": "Prof: It's all about choosing the right tool for the job!" },
	{"text": "That will be all for this week, see you next week, everyone!"}
],
"ES401_Day52": [
	{ "text": "Prof: Hi class. Last time we picked our tools. Today, we need to understand the 'Lifecycle'." },
	{ "text": "Prof: On a PC, if you open a program, it stays open. On a phone, the Operating System is ruthless. It kills apps constantly to save battery." },
	{ 
		"text": "Prof: Imagine you are typing a long form in your app, and suddenly a phone call comes in. What happens to your app?",
		"options": [
			{ 
				"label": "It keeps running in the background.", 
				"response_text": "Prof: Not necessarily. The OS usually pauses it (`onPause`), and if memory is low, it might completely destroy it!" 
			},
			{ 
				"label": "It gets interrupted/paused.", 
				"response_text": "Prof: Exactly. The system triggers `onPause`. If you didn't write code to save the user's data right then, they lose everything." 
			}
		]
	},
	{ "text": "Prof: This is why mobile dev is tricky. You have to save data constantly because you never know when the user will switch apps." },
	{ "text": "Prof: And that concludes the lesssons we have for this semester, see you around!" }
],
"ES301_Day39": [
	{"text": "Prof: Good Day, third years!"},
	{ "text": "Prof: Welcome to Calculus 1. I know this subject has a scary reputation, but don't worry, we'll get through it together." },
	{ "text": "Prof: First, the house rules. Attendance is checked every session. Late problem sets get a 20% deduction. And please, bring a scientific calculator—no phones during exams." },
	{ "text": "Prof: Now, why are we here? Algebra is the math of static things. It calculates the slope of a straight line." },
	{ "text": "Prof: Calculus is the math of **change**. It calculates the slope of a curve." },
	{ "text": "Prof: Whether you are coding a physics engine for a game or training an AI model, you are dealing with changing values. That is what we study here." },
	{ "text": "Prof: Please advance study about the basic concepts and theories. We start the real work next meeting." },
	{"text": "Prof: Class Dismissed."}
],
"ES301_Day46": [
	{"text": "Prof: Hello everyone, hope everyone's having a great day today."},
	{ "text": "Prof: Today we start with the foundation of Calculus: **The Limit**." },
	{ "text": "Prof: In Algebra, we ask 'What is the value of the function *at* $x = 2$?'. In Calculus, we ask 'What is the value approaching as we get *closer* to $x = 2$?'." },
	{ 
		"text": "Prof: Imagine a function that results in 0/0 at a specific point. In Calculus, what do we call this?",
		"options": [
			{ 
				"label": "Zero.", 
				"response_text": "Prof: No, it's not zero. $0/0$ doesn't equal zero. It's much more interesting than that." 
			},
			{ 
				"label": "Indeterminate.", 
				"response_text": "Prof: Correct! It is 'Indeterminate'. It means there is a hole in the graph, but we can use Limits to see where the hole is located." 
			}
		]
	},
	{ "text": "Prof: Limits allow us to handle these 'impossible' situations. They let us get infinitely close to a problem without crashing the system." },
	{ "text": "Prof: For your homework, try some practice problems on evaluating limits. See you next time!" }
],
"ES301_Day53": [
	{ "text": "Prof: Welcome back. Last time, we learned how to get infinitely close to a point using Limits." },
	{ "text": "Prof: Today, we use that tool to find the **Derivative**. The Derivative is just a fancy word for 'Slope' or 'Rate of Change'." },
	{"text": "Prof:  Think about driving a car. If you measure how far you went over one hour, that is Average Velocity. "},
	{ 
		"text": "Prof: But if you look at your speedometer right *now*, what are you seeing?",
		"options": [
			{ 
				"label": "Average Velocity.", 
				"response_text": "Prof: No. Average is over a long period of time. Your speedometer changes every second." 
			},
			{ 
				"label": "Instantaneous Velocity.", 
				"response_text": "Prof: Exactly! The Derivative measures the rate of change at a single instant in time." 
			}
		]
	},
	{ "text": "Prof: In Game Development, the derivative of position is velocity. The derivative of velocity is acceleration. You use this every time you move a character." },
	{ "text": "Prof: Thamk you for listening everyone. That will be it for our class. Class dismissed." }
],
"ES403_Day40": [
	{ "text": "Prof: Hello class! Welcome to Object Oriented Programming. I'm excited to guide you through this." },
	{ "text": "Prof: Quick house rules: Assignments are due Fridays. Collaboration is encouraged" },
	{ "text": "Prof: So far, you've learned Procedural Programming—writing lists of instructions from top to bottom." },
	{ "text": "Prof: That works for small scripts, but it becomes a mess for big projects like games or operating systems." },
	{ "text": "Prof: OOP is about organizing code into 'Objects' that interact with each other. It helps us build complex software without losing our minds." },
	{"text": "Prof: Okay class, see you next week."}
],
"ES403_Day47": [
	{ "text": "Prof: Hi everyone! Today, we tackle the core concept of OOP: The Class and The Object." },
	{ "text": "Prof: Think of a Class as a blueprint. It defines what something looks like, but it isn't the thing itself." },
	{ "text": "Prof: An Object is the actual house built from that blueprint." },
	{ "text": "Prof: For example, in a game, you write the code for 'Enemy' only once. That is the Class." },
	{ "text": "Prof: When the game starts, you spawn 50 bad guys. Those are 50 unique Objects created from that one Class." },
	{"text": "Prof: Hope everyone got the concept of Classes and Objects on that analogy. See you next week everyone."}
],
"ES403_Day54": [
	{ "text": "Prof: Welcome back. Last time, we talked about blueprints. Today, we look at what goes inside them." },
	{ "text": "Prof: A Class is made of two main things: What it knows and what it does." },
	{ "text": "Prof: What it knows are called Attributes (or Properties). For a 'Dog' class, this would be `breed`, `color`, or `age`." },
	{ "text": "Prof: What it does are called Methods*(or Functions). For a 'Dog', this would be `bark()`, `eat()`, or `run()`." },
	{ "text": "Prof: So remember: Attributes are variables inside a class. Methods are functions inside a class. That's the structure." },
	{"text": "Prof: That will be it for our subject. See you around and class dismissed."}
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
