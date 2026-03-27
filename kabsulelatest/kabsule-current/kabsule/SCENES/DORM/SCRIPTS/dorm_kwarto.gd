extends Node2D

const SECOND_FLOOR_PATH = "res://SCENES/DORM/dorm_secondfloor.tscn"

func _ready() -> void:
		GameManager.is_clock_running = true
		GameManager.complete_task_by_keyword("VACANT")
		
func _on_default_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		SceneChanger.change_scene_to_file(SECOND_FLOOR_PATH, "Default")
		var purple = load("res://Sprout Lands - UI Pack - Basic pack/Sprout Lands - UI Pack - Basic pack/emojis-free/purple_robot.png")
		Achievement.show_achievement("New Achievement! \nReached Second Year", purple)
