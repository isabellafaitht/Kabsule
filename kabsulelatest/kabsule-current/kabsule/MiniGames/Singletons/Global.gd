extends Node

# Autoload Name: Global

var notes_collected: int = 0
var max_notes: int = 8 

#For Static Body
var is_quiz_completed: bool = false
var is_find_the_notes_completed: bool = false
var is_defender_completed:bool = false
var is_disposal_completed: bool = false

# Signal to update UI immediately when a note is picked up
signal note_count_updated(current_count)

func add_note():
	notes_collected += 1
	emit_signal("note_count_updated", notes_collected)
	print("Note collected! Total: ", notes_collected)

func reset_progress():
	notes_collected = 0
