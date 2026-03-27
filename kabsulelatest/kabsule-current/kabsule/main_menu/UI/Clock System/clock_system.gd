extends CanvasLayer

@export_group("Node References")
@export var digit_h1: AnimatedSprite2D 
@export var digit_h2: AnimatedSprite2D 
@export var digit_m1: AnimatedSprite2D 
@export var digit_m2: AnimatedSprite2D 
@export var day_label: Label  
@export var weekday_label: Label
@export var name_label: Label
@export var year_label: Label

@export_group("Task Panel System")
@export var task_panel_bg: TextureRect 
@export var task_panel_fg: TextureRect 
@export var task_label_1: Label
@export var task_label_2: Label
@export var task_label_3: Label
@export var task_label_4: Label
@export var check_1: CheckBox
@export var check_2: CheckBox
@export var check_3: CheckBox
@export var check_4: CheckBox

# Drag and drop your actual sprites here in the Inspector
@export var empty_texture: Texture2D
@export var full_texture: Texture2D

@onready var bars_container = $StressBar

# Internal State
var is_tasks_open: bool = false
var default_pos: Vector2
var last_known_day: int = -1 

func _ready() -> void:
	update_visuals()
	
	# Setup Panel Positions (Hidden by default)
	if task_panel_bg:
		default_pos = task_panel_bg.position
		var hidden_x = default_pos.x + task_panel_bg.size.x
		task_panel_bg.position.x = hidden_x
		if task_panel_fg:
			task_panel_fg.position.x = hidden_x
			
	# Connect to the global signal to update UI whenever data changes
	GameManager.stress_changed.connect(_on_stress_changed)
	# Run once at start to ensure UI matches current data
	update_bars(GameManager.current_stress)

func _process(_delta: float) -> void:
	# Update every frame so checkmarks appear instantly
	update_visuals()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_tasks"):
		toggle_tasks()

func toggle_tasks():
	var tween = create_tween().set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
	tween.set_parallel(true)
	
	if is_tasks_open:
		var hidden_x = default_pos.x + task_panel_bg.size.x
		tween.tween_property(task_panel_bg, "position:x", hidden_x, 0.3)
		if task_panel_fg:
			tween.tween_property(task_panel_fg, "position:x", hidden_x, 0.3)
	else:
		tween.tween_property(task_panel_bg, "position:x", default_pos.x, 0.3)
		if task_panel_fg:
			tween.tween_property(task_panel_fg, "position:x", default_pos.x, 0.3)
	
	is_tasks_open = !is_tasks_open

func update_visuals() -> void:
	# 1. Update Time Variables
	var total_mins = GameManager.current_total_minutes
	var hours_24 = int(total_mins / 60)
	var minutes = total_mins % 60
	
	# 2. Update Labels
	if day_label: day_label.text = GameManager.get_day_name()
	if weekday_label: weekday_label.text = GameManager.get_weekday_name()
	if name_label: name_label.text = GameData.player_name
	
	# 3. Update Tasks (Text + Checkboxes)
	update_task_ui()
		
	# 5. Update Digits (12H Conversion)
	if digit_h1: 
		var hours_12 = hours_24 % 12
		if hours_12 == 0: hours_12 = 12
		
		digit_h1.visible = true 
		play_digit(digit_h1, int(hours_12 / 10))
		play_digit(digit_h2, hours_12 % 10)
		play_digit(digit_m1, int(minutes / 10))
		play_digit(digit_m2, minutes % 10)
		
		#This is for the update for Year
		update_year_display()

func play_digit(sprite: AnimatedSprite2D, number: int) -> void:
	var anim_name = str(number)
	if sprite.animation != anim_name:
		sprite.play(anim_name)

func update_task_ui() -> void:
	var tasks = GameManager.todays_tasks
	var completed = GameManager.completed_tasks
	
	var labels = [task_label_1, task_label_2, task_label_3, task_label_4]
	var checks = [check_1, check_2, check_3, check_4]
	
	for i in range(labels.size()):
		if labels[i] and checks[i]:
			if i < tasks.size():
				var task_name = tasks[i]
								# Set Text
				labels[i].text = task_name
				labels[i].visible = true
				checks[i].visible = true
				
				# Set Checkbox State
				if task_name in completed:
					checks[i].button_pressed = true
					# Optional: Dim the text if done
					labels[i].modulate = Color(0.6, 0.6, 0.6) 
				else:
					checks[i].button_pressed = false
					labels[i].modulate = Color(1, 1, 1)
			else:
				labels[i].visible = false
				checks[i].visible = false
				
func update_year_display() -> void:
	if year_label == null: return # Safety check
	var day = GameManager.current_day
	
	if day >= 60:
		year_label.text = "| 4th Year"
	elif day >= 35:
		year_label.text = "| 3rd Year"
	elif day >= 15:
		year_label.text = "| 2nd Year"
	else:
		# Default for Day 1 to 14
		year_label.text = "| 1st Year"

func _on_stress_changed(new_value):
	update_bars(new_value)

func update_bars(current_value):
	# Get all TextureRect children
	var bars = bars_container.get_children()
	
	for i in range(bars.size()):
		# If the index is less than current stress, it's filled.
		# Example: Stress is 3. 
		# i=0 (Filled), i=1 (Filled), i=2 (Filled), i=3 (Empty), i=4 (Empty)
		if i < current_value:
			bars[i].texture = full_texture
		else:
			bars[i].texture = empty_texture

func _on_advance_time_pressed() -> void:
	if GameManager.real_seconds_per_tick > 1 :
		GameManager.real_seconds_per_tick -= 1
		print ("Current Second per Tick: ", GameManager.real_seconds_per_tick)
	else:
		return
		print("MAX REACHED")
	
func _on_decrease_time_pressed() -> void:
	if GameManager.real_seconds_per_tick < 7 :
		GameManager.real_seconds_per_tick += 1
		print ("Current Second per Tick: ", GameManager.real_seconds_per_tick)
	else:
		return
		print("MAX REACHED")

func _on_pause_pressed() -> void:
	print("placeholder")
