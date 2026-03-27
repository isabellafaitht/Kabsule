extends Area2D

@export_multiline var dialogue_text:  Array[String] = [
		"Ms. Mojica, You're Late!",
		"You missed our laboratory activity.",
		"Fine, I'll give you an incentive.",
		"You will be transported into a room full of notes. Find the 8 lost notes, and decode.",
		"Goodluck, Ms. Mojica."
	
	]


func interact():
	# 2. Trigger the Dialogue
	# We pass the text inside [] because your system expects an Array of lines.
	DialogueManager.start_dialogue(dialogue_text, "Ma'am Ria")
	await DialogueManager.dialogue_finished
	SceneChanger.change_scene_to_file("res://MiniGames/find-the-note.tscn")
