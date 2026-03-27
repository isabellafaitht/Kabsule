extends Node2D

# --- Configuration ---
@export_group("Time Settings")
@export var open_hour: int = 8  # 8:00 AM
@export var close_hour: int = 17 # 5:00 PM (17:00)

@export_group("Dialogue Settings")
@export_multiline var closed_message: Array[String] = ["The building is closed.", "Reach Second Year First."]
@export_multiline var closed_message_2: Array[String] = ["The building is closed.", "Open Hours: 8:00 AM to 5:00 PM"]
@export var speaker_name: String = "Guard"

# --- Node References ---
# We need to toggle these on and off
@onready var physical_block: CollisionShape2D = $StaticBody2D/CollisionShape2D
@onready var dialogue_area: Area2D = $DialogueArea

# State tracking
var is_open: bool = false

func _ready() -> void:
	# Connect the Area2D signal via code so you don't have to do it manually
	dialogue_area.body_entered.connect(_on_body_entered)
	
	# Run the check immediately
	check_schedule()

func _process(_delta: float) -> void:
	# Check the time every frame (or you could use a Timer for performance)
	check_schedule()

func check_schedule() -> void:
	var current_mins = GameManager.current_total_minutes
	var open_mins = open_hour * 60
	var close_mins = close_hour * 60
	
	# Determine if we are currently in "Open Hours"
	var currently_open = current_mins >= open_mins and current_mins < close_mins
	
	# Only update if the state has strictly changed (optimization)
	if GameManager.current_day >= 15:
		if currently_open != is_open:
			is_open = currently_open
			update_door_state()
		

func update_door_state() -> void:
	if is_open:
		# --- OPEN STATE ---
		# 1. Disable the physical wall (Player can walk through)
		physical_block.set_deferred("disabled", true)
		
		# 2. Disable the dialogue trigger (No popup when walking through)
		dialogue_area.monitoring = false
		print("Door Opened")
		
	else:
		# --- CLOSED STATE ---
		# 1. Enable the physical wall (Player gets stuck)
		physical_block.set_deferred("disabled", false)
		
		# 2. Enable the dialogue trigger (Popup appears on touch)
		dialogue_area.monitoring = true
		print("Door Closed")

# --- Your Dialogue Logic (Triggered only when CLOSED) ---
func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		if GameManager.current_day >= 15:
			DialogueManager.start_dialogue(closed_message_2, speaker_name)
		else: 
			DialogueManager.start_dialogue(closed_message, speaker_name)
