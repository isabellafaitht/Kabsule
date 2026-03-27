extends Area2D
class_name NoteItem 

@export_multiline var dialogue_text: String = "You found a cryptic note about binary code."

func interact():
	# 1. Add to global count
	Global.add_note()
	
	# 2. Trigger the Dialogue
	# We pass the text inside [] because your system expects an Array of lines.
	DialogueManager.start_dialogue([dialogue_text], "Note")
	
	# 3. Remove the note from the floor
	queue_free()
