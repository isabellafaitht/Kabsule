extends Area2D
class_name MinigameTable 

@export var minigame_scene_path: String = "res://MiniGames/Drag-and-drop.tscn"

func interact():
	var missing = Global.max_notes - Global.notes_collected
	
	if missing > 0:
		# Player needs more notes
		var msg = "You need to find " + str(missing) + " more notes to decipher the code."
		DialogueManager.start_dialogue([msg], "Table")
	else:
		# Player has all notes
		DialogueManager.start_dialogue(["The notes are arranged...", "Deciphering code..."], "Table")
		
		# Wait for the dialogue to finish before switching scenes!
		await DialogueManager.dialogue_finished
		start_minigame()

func start_minigame():
	SceneChanger.change_scene_to_file(minigame_scene_path)
