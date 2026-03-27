extends Control

@onready var name_entry = $VBoxContainer/NameEntry

func _ready():
	# clear the text box when the scene starts
	name_entry.text = ""
	name_entry.grab_focus() # Automatically focuses the typing cursor

# Connect this function to the LineEdit's "text_submitted" signal
# This allows the player to press "Enter" on their keyboard to submit
func _on_name_entry_text_submitted(new_text):
	submit_name()

func submit_name():
	var player_input = name_entry.text.strip_edges() # Removes spaces from start/end
	
	if player_input == "":
		return # Don't allow empty names
		
	# --- HERE IS WHERE WE SAVE TO YOUR SINGLETON ---
	GameData.player_name = player_input
	
	# Transition to your next scene (e.g., the actual game level)
	get_tree().change_scene_to_file("res://SCENES/starting_dialogue/narrative_loader.tscn")


func _on_confirm_pressed() -> void:
	submit_name()
