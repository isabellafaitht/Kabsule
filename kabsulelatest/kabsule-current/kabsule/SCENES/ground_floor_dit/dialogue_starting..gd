extends CanvasLayer

# Signal to notify the game (e.g., the player) when dialogue is finished.
signal dialogue_finished

# --- NODES ---
# We use @onready to make sure the nodes are available when we access them.
@onready var nine_patch_rect = $NinePatchRect
@onready var name_label = $NinePatchRect/NameLabel
@onready var text_label = $NinePatchRect/TextLabel
@onready var next_indicator = $NinePatchRect/NextIndicator
@onready var type_timer = $TypeTimer


# --- VARIABLES ---
# An array to hold all the lines of dialogue for the current conversation.
var dialogue_lines: Array[String] = []
# Index to keep track of which line we are currently displaying.
var current_line_index: int = 0
# Holds the text that is currently being "typed out".
var displayed_text: String = ""
# A flag to check if the current line is fully displayed.
var is_line_complete: bool = false
# The speed at which characters appear (characters per second).
var type_speed: float = 45.0

func _ready():
	# Hide the dialogue box when the game starts.
	hide_box()
	# Set the speed of the timer based on our desired type speed.
	type_timer.wait_time = 1.0 / type_speed

# This function is called every frame. We use it to handle player input.
func _input(event):
	# We only care about input if the dialogue box is visible.
	if not nine_patch_rect.visible:
		return

	# 'ui_accept' is the default mapping for Enter and Spacebar.
	if event.is_action_pressed("ui_accept"):
		# Check if the line is still typing out.
		if not is_line_complete:
			# If it is, skip the typing effect and show the full line immediately.
			is_line_complete = true
			type_timer.stop()
			text_label.text = dialogue_lines[current_line_index]
			next_indicator.visible = true
		else:
			# If the line is already complete, advance to the next line.
			_advance_dialogue()

# --- PUBLIC METHODS ---
# This is the main function to be called from other objects (like an NPC)
# to start a conversation.
func start_dialogue(lines: Array[String], speaker_name: String):
	# Store the dialogue lines and set the speaker's name.
	self.dialogue_lines = lines
	name_label.text = speaker_name
	
	# Reset the state to the beginning of the conversation.
	current_line_index = 0
	
	# Show the dialogue box and start the first line.
	show_box()
	_load_current_line()
	
	# This is important! It pauses the player's input so they can't move around.
	get_tree().paused = true

# --- PRIVATE METHODS ---
# Loads and begins displaying the line at the current index.
func _load_current_line():
	# Reset variables for the new line.
	is_line_complete = false
	displayed_text = ""
	text_label.text = ""
	next_indicator.visible = false
	
	# Start the timer to begin the "typing" effect.
	type_timer.start()

func _on_type_timer_timeout() -> void:
	if not is_line_complete:
		# Get the full text of the current line.
		var full_text = dialogue_lines[current_line_index]
		
		# Add one more character to our displayed text.
		var next_char_index = displayed_text.length()
		displayed_text += full_text[next_char_index]
		text_label.text = displayed_text
		
		# Check if we have reached the end of the line.
		if displayed_text.length() >= full_text.length():
			is_line_complete = true
			next_indicator.visible = true
			type_timer.stop()

# Moves to the next line of dialogue or ends the conversation.
func _advance_dialogue():
	current_line_index += 1
	
	# Check if there are more lines left in the conversation.
	if current_line_index < dialogue_lines.size():
		# If so, load the next line.
		_load_current_line()
	else:
		# If not, finish the dialogue.
		finish_dialogue()

# Hides the box and unpauses the game.
func finish_dialogue():
	hide_box()
	dialogue_lines = []
	get_tree().paused = false
	# Emit the signal so other parts of the game know dialogue is done.
	dialogue_finished.emit()

# Helper functions to show/hide all UI elements at once.
func show_box():
	nine_patch_rect.visible = true
	
func hide_box():
	nine_patch_rect.visible = false
