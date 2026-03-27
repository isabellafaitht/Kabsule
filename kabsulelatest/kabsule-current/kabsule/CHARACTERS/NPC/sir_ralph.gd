extends Area2D

@export_multiline var dialogue_text: Array[String] = [
	"Hello student, welcome to Kabsule!"
	
]

func interact():
	# 2. Trigger the Dialogue
	# We pass the text inside [] because your system expects an Array of lines.
	DialogueManager.start_dialogue(dialogue_text, "Sir Ralph")
