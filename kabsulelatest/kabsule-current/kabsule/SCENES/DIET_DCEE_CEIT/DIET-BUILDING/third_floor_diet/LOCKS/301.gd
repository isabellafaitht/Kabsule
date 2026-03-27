extends Area2D

# --- EXPORT VARIABLES ---
# This allows you to type the dialogue directly in the Inspector tab!
@export_multiline var lines: Array[String] 
@export var speaker_name: String = "Guide"
@export var is_one_shot: bool = false # If true, only plays once per game session
@export var allowed_day: String = "Mon"
@export var open_hour: int = 13 #1pm to 3pm
@export var close_hour: int = 15

var has_triggered: bool = false

func _on_body_entered(body: Node2D) -> void:
	if is_one_shot and has_triggered:
		return
		
	# 2. Check if the object entering is the Player
	# (Make sure your Player node is named "Player" or is in a group called "player")
	if body.is_in_group("player"):
		var current_day_name = GameManager.get_weekday_name()
		var current_hour = int(GameManager.current_total_minutes / 60)
		var is_correct_day = (current_day_name == allowed_day)
		var is_correct_time = (current_hour >= open_hour and current_hour < close_hour)
	
		if !is_correct_day or !is_correct_time: 
			DialogueManager.start_dialogue(lines, speaker_name)
				# 4. Mark as triggered so it doesn't happen again immediately
			has_triggered = true
		else:
			return
