extends Node2D

const SECOND_FLOOR_PATH = "res://SCENES/DORM/dorm_secondfloor.tscn"
const OUTSIDE_PATH = "res://SCENES/Outside_Scene/OUTSIDE_DIT.tscn"

func _on_to_second_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		SceneChanger.change_scene_to_file(SECOND_FLOOR_PATH, "Default2")
		
func _on_to_outside_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		SceneChanger.change_scene_to_file(OUTSIDE_PATH, "outside_spawn")
