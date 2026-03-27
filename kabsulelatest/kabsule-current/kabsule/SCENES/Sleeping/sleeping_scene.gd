extends Control

# --- Variables ---
# We calculate the UPCOMING day (Current + 1)
# We move this logic to _ready() to be safe, but we declare the variable here.
var target_day: int = 1 

@export var next_scene_path: String = "res://SCENES/DORM/dorm_kwarto.tscn"
@export var typing_speed: float = 0.03

# --- NARRATIVE DATA (The "Brain") ---
# Format: DayNumber : [Array of Strings]
var daily_narrative_data = {
	# Specific Day Examples
	2: [
		"The first night was exciting...",
		"But you managed to sleep.",
		"Day 2"
	],
	3: [
		"You feel a bit more confident.",
		"Time to learn some code.",
		"Day 3"
	],
	8: [
		"The Final Examination is near approaching.",
		"Sleeping for today...",
		"Day 8, 5 Days before Finals."
	],
	9: [
		"You're tired from studying.",
		"Time to rest your mind.",
		"Day 9, 4 days before Finals."
	],
	10: [
		"You slept with you notebooks unorganized.",
		"Day 10, 3 days before Finals."
	],
	11: [
		"You feel uneasy.",
		"Time to re-learn.",
		"Day 11, 2 days before Finals."
	],
	12: [
		"The exam is approaching...",
		"You feel a knot in your stomach.",
		"Day 12, 1 day before Finals"
	],
	13: [
		"You woke up early.", 
		"Day 13 - FINAL EXAMINATION for FIRST YEAR."
	],
	15: [
		"Welcome to Second Year, " + GameData.player_name + ".",
		"Day 15"
	],
	29: [
		"The Final Examination is near approaching.",
		"Sleeping for today...",
		"Day 29, 5 Days before Finals."
	],
	30: [
		"You're tired from studying.",
		"Time to rest your mind.",
		"Day 30, 4 days before Finals."
	],
	31: [
		"You slept with you notebooks unorganized.",
		"Day 31, 3 days before Finals."
	],
	32: [
		"You feel uneasy.",
		"Time to re-learn.",
		"Day 32, 2 days before Finals."
	],
	33: [
		"The exam is approaching...",
		"You feel a knot in your stomach.",
		"Day 12, 1 day before Finals"
	],
	34: [
		"You woke up early.", 
		"Day 13 - FINAL EXAMINATION for SECOND YEAR."
	],
	36: [
		"Welcome to Third Year, " + GameData.player_name + ".",
		"Day 36."
	],
	50: [
		"The Final Examination is near approaching.",
		"Sleeping for today...",
		"Day 50, 5 Days before Finals."
	],
	51: [
		"You're tired from studying.",
		"Time to rest your mind.",
		"Day 51, 4 days before Finals."
	],
	52: [
		"You slept with you notebooks unorganized.",
		"Day 52, 3 days before Finals."
	],
	53: [
		"You feel uneasy.",
		"Time to re-learn.",
		"Day 53, 2 days before Finals."
	],
	54: [
		"The exam is approaching...",
		"You feel a knot in your stomach.",
		"Day 54, 1 day before Finals"
	],
	55: [
		"You woke up early.", 
		"Day 55 - FINAL EXAMINATION for THIRD YEAR."
	],
	57: [
		"Welcome to FOurth Year, " + GameData.player_name + ".",
		"Day 57."
	],
}

# This will hold the final lines we decide to show
var dialogue_lines: Array[String] = []

# --- Nodes ---
@onready var dialogue_label: Label = $DialogueLabel
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var fade_overlay: ColorRect = $FadeOverlay
@onready var typewriter_timer: Timer = $TypewriterTimer

# --- State ---
var _current_line_index: int = 0
var _is_typing: bool = false
var _target_text: String = ""
var _current_char_index: int = 0


# --- Godot Functions ---

func _ready() -> void:
	# 1. SETUP DATA (NEW LOGIC)
	# Determine what day we are transitioning TO
	if "current_day" in GameManager:
		target_day = GameManager.current_day + 1
	
	# Check if we have specific lines for this target day
	if daily_narrative_data.has(target_day):
		dialogue_lines.assign(daily_narrative_data[target_day])
	else:
		# FALLBACK: If no specific writing exists for this day, use generic text
		dialogue_lines = [
			"Sleeping Through the Day..",
			"",
			"Day " + str(target_day)
		]

	# 2. Disable input while fading in.
	set_process_input(false)
	
	# 3. Setup visual state
	fade_overlay.modulate.a = 1.0
	typewriter_timer.timeout.connect(_on_typewriter_timer_timeout)
	typewriter_timer.wait_time = typing_speed
	
	# 4. Play animations
	animation_player.play("fade_in")
	await animation_player.animation_finished
	
	set_process_input(true)
	animation_player.play("loading_icon")
	
	# 5. Start the dialogue
	_show_current_dialogue_line()
	
	# 6. Actually increment the day in the Global manager
	if GameManager.has_method("start_next_day"):
		GameManager.start_next_day()

# --- INPUT HANDLING (Same as before) ---
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"):
		if _is_typing:
			_finish_typing()
		else:
			_advance_dialogue()

# --- TYPEWRITER & LOGIC FUNCTIONS ---

func _show_current_dialogue_line() -> void:
	if _current_line_index < dialogue_lines.size():
		_target_text = dialogue_lines[_current_line_index]
		_current_char_index = 0
		dialogue_label.text = "" 
		_is_typing = true
		typewriter_timer.start()
	else:
		_load_next_scene()

func _advance_dialogue() -> void:
	_current_line_index += 1
	_show_current_dialogue_line()

func _load_next_scene() -> void:
	_is_typing = false
	typewriter_timer.stop()
	set_process_input(false)
	
	animation_player.play("fade_out")
	await animation_player.animation_finished
	await get_tree().process_frame
	
	if next_scene_path.is_empty():
		print("ERROR: Next scene path missing.")
	else:
		SceneChanger.change_scene_to_file(next_scene_path, "SPAWN")

func _on_typewriter_timer_timeout() -> void:
	if _current_char_index < _target_text.length():
		dialogue_label.text += _target_text[_current_char_index]
		_current_char_index += 1
		# The timer will restart automatically if "One Shot" is off, 
		# otherwise use typewriter_timer.start()
	else:
		_is_typing = false
		typewriter_timer.stop()

func _finish_typing() -> void:
	typewriter_timer.stop()
	dialogue_label.text = _target_text
	_is_typing = false
