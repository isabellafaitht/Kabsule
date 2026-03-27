extends CanvasLayer

# Signal to notify the game (e.g., the player) when dialogue is finished.
signal dialogue_finished

# --- NODES ---
@onready var nine_patch_rect = $NinePatchRect
@onready var name_label = $NinePatchRect/NameLabel
@onready var text_label = $NinePatchRect/TextLabel
@onready var next_indicator = $NinePatchRect/NextIndicator
@onready var type_timer = $TypeTimer
#@onready var cat_emote = $"5870227747600528970942986286448787220023751N" #Palitan

# --- VARIABLES ---
var dialogue_lines: Array[String] = []
var current_line_index: int = 0
var displayed_text: String = ""
var is_line_complete: bool = false
var type_speed: float = 45.0

# --- ANIMATION SETTINGS ---
# Adjust these to make it snappier or slower
var anim_duration: float = 0.3
var start_scale: Vector2 = Vector2(0.0, 0.0) # Starts invisible (size 0)

func _ready():
	# Ensure the pivot is set correctly right at the start
	nine_patch_rect.pivot_offset = nine_patch_rect.size / 2
	
	# Hide the dialogue box when the game starts.
	nine_patch_rect.visible = false
#	cat_emote.visible = false
	
	type_timer.wait_time = 1.0 / type_speed

func _input(event):
	if not nine_patch_rect.visible:
		return

	if event.is_action_pressed("ui_accept"):
		if not is_line_complete:
			is_line_complete = true
			type_timer.stop()
			text_label.text = dialogue_lines[current_line_index]
			next_indicator.visible = true
		else:
			_advance_dialogue()

# --- PUBLIC METHODS ---
func start_dialogue(lines: Array[String], speaker_name: String):
	self.dialogue_lines = lines
	name_label.text = speaker_name
	current_line_index = 0
	
	show_box() # <--- Animation happens here now
	_load_current_line()
	
	get_tree().paused = true

# --- PRIVATE METHODS ---
func _load_current_line():
	is_line_complete = false
	displayed_text = ""
	text_label.text = ""
	next_indicator.visible = false
	type_timer.start()

func _on_type_timer_timeout() -> void:
	if not is_line_complete:
		var full_text = dialogue_lines[current_line_index]
		var next_char_index = displayed_text.length()
		displayed_text += full_text[next_char_index]
		text_label.text = displayed_text
		
		if displayed_text.length() >= full_text.length():
			is_line_complete = true
			next_indicator.visible = true
			type_timer.stop()

func _advance_dialogue():
	current_line_index += 1
	if current_line_index < dialogue_lines.size():
		_load_current_line()
	else:
		finish_dialogue()

# --- UPDATED ANIMATION LOGIC ---

func show_box():
	# 1. Prepare visual state
#	cat_emote.visible = true
	nine_patch_rect.visible = true
	
	# 2. CRITICAL: Set pivot to center so it zooms from the middle
	nine_patch_rect.pivot_offset = nine_patch_rect.size / 2
	
	# 3. Reset scale to 0 (tiny)
	nine_patch_rect.scale = start_scale
	
	# 4. Animate to 1 (full size)
	var tween = create_tween()
	# TRANS_BACK gives it that "Stardew" pop effect (it overshoots slightly)
	tween.tween_property(nine_patch_rect, "scale", Vector2.ONE, anim_duration)\
		.set_trans(Tween.TRANS_BACK)\
		.set_ease(Tween.EASE_OUT)

func finish_dialogue():
	# Hide the cat immediately so it doesn't float while box shrinks
#S	cat_emote.visible = false 
	
	# Ensure pivot is still center (in case window resized)
	nine_patch_rect.pivot_offset = nine_patch_rect.size / 2
	
	# Animate shrinking
	var tween = create_tween()
	# TRANS_BACK + EASE_IN makes it anticipate the close
	tween.tween_property(nine_patch_rect, "scale", start_scale, anim_duration)\
		.set_trans(Tween.TRANS_BACK)\
		.set_ease(Tween.EASE_IN)
	
	# Wait for animation to finish, THEN clean up
	tween.tween_callback(_on_close_animation_finished)

func _on_close_animation_finished():
	# This runs only after the box has shrunk to 0
	nine_patch_rect.visible = false
	dialogue_lines = []
	get_tree().paused = false
	dialogue_finished.emit()
