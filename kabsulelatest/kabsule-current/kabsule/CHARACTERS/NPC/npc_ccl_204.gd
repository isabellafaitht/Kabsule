extends Area2D

@export_multiline var dialogue_text: Array[String] = [
	"Finally, at last.",
	"You've come here to solve the last task, aren't you?",
	"Well, here's my tip: Proper waste disposal is the way to go!",
	"You ready? Goodluck!"
	
]

func interact():
	# 2. Trigger the Dialogue
	# We pass the text inside [] because your system expects an Array of lines.
	DialogueManager.start_dialogue(dialogue_text, "Ma'am")
	await DialogueManager.dialogue_finished
	SceneChanger.change_scene_to_file("res://MiniGames/Sort The Trash/main_game.tscn")
