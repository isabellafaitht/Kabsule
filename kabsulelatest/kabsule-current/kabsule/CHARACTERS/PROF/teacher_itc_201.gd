extends CharacterBody2D

@export var npc_name: String = "Professor"
@onready var anim_player = $AnimationPlayer

# --- THE DIALOGUE "BRAIN" ---
# Structure: "RoomName" -> DayNumber -> { "lines": [], "scene": "" }
var npc_logic = {
	"ITC201": {
		1: {
			"lines": ["Good day, " + str(GameData.player_name), "Don't be late next meeting, okay?"],
			"scene": ""
		},
		8: {
			"lines": ["Ready for the Binary quiz?", "Limit your mistakes to 3.", "Good luck!"],
			"scene": "res://MiniGames/Quiz Game/Scenes/quizgame.tscn"
		}
	},
	"CCL302": {
		8: {
			"lines": ["You ready to take the laboratory?", "Goodluck!"],
			"scene": "res://MiniGames/find-the-note.tscn"
		}
	},
	"CCL202": {
		9: {
			"lines": ["Did you prepare for our quiz today?", "Prof: Goodluck!"],
			"scene": "res://MiniGames/Quiz Game/Scenes/quizgame.tscn"
		}
	},
	"ITC403": {
		9: {
			"lines": ["Prof: For your homework, read up on 'Union' and 'Intersection'. I will be calling people to the board next time."],
			"scene": ""
		}
	},
	"ITC401": {
		11: {
			"lines": ["Prof: With all you learned, I hope you all prepared for a small quiz.", "Goodluck, everyone."],
			"scene": "res://MiniGames/Quiz Game/Scenes/quizgame.tscn" 
		}
	},
	"ITC402": {
		12: {
			"lines": ["Prof: Did you prepare for the quiz class?", "Prof: I'll give you 20 mins to complete."],
			"scene" : "res://MiniGames/Quiz Game/Scenes/quizgame.tscn" 
		}
	},
	"LAB01": {
		15: {
			"lines": ["Prof: Hope you learned something, see you next week for our first lab."],
			"scene": ""
		},
		29: {
			"lines": ["Prof: You ready for our laboratory? Goodluck!"],
			"scene": "res://MiniGames/Sort The Trash/main_game.tscn"
		}
	},
	"LAB04": {
		18: {
			"lines": ["Prof: Did you learn something? Prepare for our lab next week."],
			"scene": ""
		}
	},
	"DIET202": {
		15: {
			"lines": ["Prof: Do not forget the concepts we learned today. See you next week."],
			"scene": ""
		},
		22: {
			"lines": ["Prof: Prepare for a quiz next week, okay?"],
			"scene": ""
		},
		29: {
			"lines": ["Prof: You ready for our quiz today?", "Prof: Don't worry, it'll be 5 items only. 3 will be our passing score."],
			"scene": "res://MiniGames/Quiz Game/Scenes/quizgame.tscn" 
		}
	},
	"DIET203" :{
		16: {
			"lines": ["Prof: Thank you for your time today, prepare for a quiz next week."],
			"scene": ""
		}
	},
	"DIET204": {
		16: {
			"lines": ["Prof: See you next week, class."],
			"scene": ""
		}
	},
	"DIET301": {
		15: {
			"lines": ["Prof: Hope you learned something.", "Prof: See you next week."],
			"scene": ""
		}
	},
	"DIET302" : {
		17 : {
			"lines": ["Prof: Did you learn something? Don't forget our lessons, okay?"],
			"scene": ""
		}
	},
	"DIET303": {
		18: {
			"lines": ["Prof: Prepare for our lesson next week."],
			"scene": ""
		}
	}
}

@onready var sprite = $Body

func _ready() -> void:
	anim_player.play("arrow")
	
func interact():
	# 1. Get current state from Global Managers
	var current_day = GameManager.current_day if "current_day" in GameManager else 1
	var current_room = GameManager.current_lecture_room if "current_lecture_room" in GameManager else "DEFAULT"
	
	# 2. Check if we have data for this room and day
	if npc_logic.has(current_room) and npc_logic[current_room].has(current_day):
		var data = npc_logic[current_room][current_day]
		run_dialogue_event(data)
	else:
		# Fallback if no specific dialogue is found for that room/day
		var fallback_data = {
			"lines": ["Hello " + str(GameData.player_name) + ".", "Always do your best, okay?"],
			"scene": ""
		}
		run_dialogue_event(fallback_data)

func run_dialogue_event(data):
	var lines: Array[String] = []
	lines.assign(data["lines"])	# Trigger the lines
	DialogueManager.start_dialogue(lines, npc_name)
	
	# If there is a scene attached, wait for dialogue to end then change scene
	if data["scene"] != "":
		if DialogueManager.has_signal("dialogue_finished"):
			await DialogueManager.dialogue_finished
			SceneChanger.change_scene_to_file(data["scene"])
		else:
			print("Error: DialogueManager needs 'dialogue_finished' signal to trigger scene change.")
	elif data["scene"] == "":
		return 
