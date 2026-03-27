extends StaticBody2D

# --- Configuration ---
@onready var interact_area: Area2D = $InteractArea
@export var sleep_scene: PackedScene 
@export var min_sleep_hour: int = 1

var player_in_range: bool = false

func _ready() -> void:
	interact_area.body_entered.connect(_on_body_entered)
	interact_area.body_exited.connect(_on_body_exited)

func _unhandled_input(event: InputEvent) -> void:
	if player_in_range and event.is_action_pressed("interact"):
		attempt_sleep()

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_in_range = true

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_in_range = false

func attempt_sleep() -> void:
	var current_hour = int(GameManager.current_total_minutes / 60)
	
	if current_hour >= min_sleep_hour or current_hour < 6:
		print("Going to sleep...")
		
		# 1. Reset Day/Time Logic
		#GameManager.start_next_day()
		
		# 2. Trigger Transition using the NEW singleton
		if sleep_scene:
			# We use the new TransitionManager here
			TransitionManager.change_scene(sleep_scene.resource_path)
		else:
			print("Error: No Sleep Scene assigned in Inspector!")
			
	else:
		DialogueManager.start_dialogue(["It's too early to sleep."], "Player")
