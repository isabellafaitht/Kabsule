extends Node2D

const KWARTO_FLOOR_PATH = "res://SCENES/DORM/dorm_kwarto.tscn"
const GROUND_FLOOR_PATH = "res://SCENES/DORM/dorm_ground.tscn"

func _on_to_kwarto_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		SceneChanger.change_scene_to_file(KWARTO_FLOOR_PATH, "Default")

func _on_to_ground_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		SceneChanger.change_scene_to_file(GROUND_FLOOR_PATH, "Default")
