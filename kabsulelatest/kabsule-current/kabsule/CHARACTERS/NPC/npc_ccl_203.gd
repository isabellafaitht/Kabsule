extends Area2D

@export_multiline var dialogue_text: Array[String] = [
	"Good Morning.",
	"Are you ready for your next task?",
	"Don't worry, you just need to survive for 30 seconds.",
	"Well, goodluck!"
	
]

func interact():
	# 2. Trigger the Dialogue
	# We pass the text inside [] because your system expects an Array of lines.
	DialogueManager.start_dialogue(dialogue_text, "Sir Charles")
	await DialogueManager.dialogue_finished
	SceneChanger.change_scene_to_file("res://MiniGames/Network Defender/main_arena.tscn")
