extends Control

# --- Variables ---

@export var dialogue_lines: Array[String] = [
	"A dimly lit, cluttered desk in a dorm room. The ambient sound is a low, constant hum of a laptop fan and the occasional distant rumble of thunder. It's 2:00 AM.",
	"A distant murmur was heared.",
	"'Player? Are you there? Please tell me you haven’t gone full zombie on that project proposal. Deadline is in six hours!'",
	"...",
	"You woke up.",
	"Welcome to Kabsule."
]

@export var next_scene_path: String = "res://SCENES/starting_dialogue/narration_dorm.tscn"

# NEW: Export the typing speed so we can change it in the Inspector.
@export var typing_speed: float = 0.0018

# We link our nodes from the scene tree to the script.
@onready var dialogue_label: Label = $DialogueLabel
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var fade_overlay: ColorRect = $FadeOverlay
# NEW: Link the Timer node.
@onready var typewriter_timer: Timer = $TypewriterTimer

# A variable to track our place in the story.
var _current_line_index: int = 0

# --- NEW: Typewriter Effect Variables ---
var _is_typing: bool = false      # Tracks if the text is currently typing.
var _target_text: String = ""     # The full line of text we are typing.
var _current_char_index: int = 0  # Which character we are currently on.


# --- Godot Functions ---

func _ready() -> void:
	# 1. Disable input while fading in.
	set_process_input(false)
	
	# 2. Make sure the overlay is fully opaque before we start.
	fade_overlay.modulate.a = 1.0
	
	# 3. NEW: Set up the timer.
	# We connect its "timeout" signal to our new function.
	typewriter_timer.timeout.connect(_on_typewriter_timer_timeout)
	# Set the speed from our exported variable.
	typewriter_timer.wait_time = typing_speed
	
	# 4. Play the fade-in animation.
	animation_player.play("fade_in")
	
	# 5. Wait for the fade-in to finish.
	await animation_player.animation_finished
	
	# 6. Now that the fade-in is done, enable input.
	set_process_input(true)
	
	# 7. Start the "Loading..." animation and make it loop.
	animation_player.play("loading_icon")
	
	# 8. Show the very first line of dialogue.
	_show_current_dialogue_line()


# This function runs every time any input is detected.
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"):
		# --- NEW: Updated Skip Logic ---
		
		if _is_typing:
			# If we are currently typing, the first press
			# should just finish the line immediately.
			_finish_typing()
		else:
			# If we are not typing (text is fully displayed),
			# the next press should advance the dialogue.
			_advance_dialogue()


# --- Custom Functions ---

# This function now *starts* the typing effect.
func _show_current_dialogue_line() -> void:
	if _current_line_index < dialogue_lines.size():
		# --- NEW: Start Typewriter ---
		_target_text = dialogue_lines[_current_line_index]
		_current_char_index = 0
		dialogue_label.text = "" # Clear the label
		_is_typing = true
		typewriter_timer.start() # Start the timer for the first character
	else:
		# If not, we've run out of dialogue!
		_load_next_scene()


# This function handles advancing the story.
func _advance_dialogue() -> void:
	# Increment our tracker.
	_current_line_index += 1
	
	# Call the function to show the new line.
	_show_current_dialogue_line()


# This function handles fading out and changing to the next scene.
func _load_next_scene() -> void:
	# Failsafe in case we're still typing
	_is_typing = false
	typewriter_timer.stop()
	
	# 1. Disable input so the user can't interact during the fade.
	set_process_input(false)
	
	# 2. Play the fade-out animation.
	animation_player.play("fade_out")
	
	# 3. Wait for the fade-out to finish.
	await animation_player.animation_finished
	
	# 4. NEW: Wait for one processing frame.
	# This ensures the black screen is fully rendered *before*
	# the engine freezes to load the new scene. This makes
	# the transition feel much smoother.
	await get_tree().process_frame
	
	# 5. Now that the screen is black, proceed to change the scene.
	if next_scene_path.is_empty() or next_scene_path == "res://your_main_game_scene.tscn":
		print("ERROR: 'Next Scene Path' is not set in NarrativeLoader.gd!")
		get_tree().quit()
	else:
		SceneChanger.change_scene_to_file(next_scene_path, "SPAWN")


# --- NEW: Typewriter Functions ---

# This function is called every time the TypewriterTimer finishes.
func _on_typewriter_timer_timeout() -> void:
	if _current_char_index < _target_text.length():
		# Add one more character to the label
		dialogue_label.text += _target_text[_current_char_index]
		_current_char_index += 1
		
		# Restart the one-shot timer to type the next character
		typewriter_timer.start()
	else:
		# We've reached the end of the line
		_is_typing = false


# This function is called by _input() to skip the typing.
func _finish_typing() -> void:
	# Stop the timer from running
	typewriter_timer.stop()
	
	# Set the label's text to the full target text immediately
	dialogue_label.text = _target_text
	
	# Update the state
	_is_typing = false
