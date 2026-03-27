extends Area2D

@export_multiline var dialogue_text: Array[String] = [
	"Did you learn something, student?",
	"We're going to have a quiz next week, so don't be late.",
	"Class Dismissed."
]

func interact():
	# 2. Trigger the Dialogue
	# We pass the text inside [] because your system expects an Array of lines.
	DialogueManager.start_dialogue(dialogue_text, "Sir Miguel")
	await DialogueManager.dialogue_finished
#	SceneChanger.change_scene_to_file("res://MiniGames/Quiz Game/Scenes/quizgame.tscn")
