extends StaticBody2D

# --- CONFIGURATION ---
@export_group("Schedule Settings")
# Type the exact day name (Monday, Tuesday, etc.)
@export var allowed_day: String = "Thu"
@export var open_hour: int = 13 #1pm to 3pm
@export var close_hour: int = 15

# --- DIALOGUE REFERENCE ---
# Assign your existing "Pop Up" Area2D here so we can turn it off when the door opens
@export var dialogue_trigger: Area2D 

@onready var collision_shape: CollisionShape2D = $CollisionShape2D

func _process(_delta: float) -> void:
	check_schedule()

func check_schedule() -> void:
	var current_day_name = GameManager.get_weekday_name()
	var current_hour = int(GameManager.current_total_minutes / 60)
	
	# ... rest of your logic
	# 2. Check if conditions match
	var is_correct_day = (current_day_name == allowed_day)
	var is_correct_time = (current_hour >= open_hour and current_hour < close_hour)
	
	# 3. Toggle the Door
	if is_correct_day and is_correct_time and GameManager.current_day >=15: 
		open_door()
	else:
		close_door()

func open_door() -> void:
	# Disable collision so player walks through
	collision_shape.set_deferred("disabled", true)
	
	# Disable the "Locked" popup message if you assigned it
	if dialogue_trigger:
		dialogue_trigger.monitoring = false

func close_door() -> void:
	# Enable collision so player gets stuck
	collision_shape.set_deferred("disabled", false)
	
	# Enable the "Locked" popup message
	if dialogue_trigger:
		dialogue_trigger.monitoring = true
