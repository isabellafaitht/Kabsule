extends TileMapLayer

const GROUND_SCENE_PATH = "res://SCENES/ground_floor_dit/Ground_Floor_DIT.tscn"

func _on_to_ground_area_body_entered(body):
	if body.is_in_group("player"):
		SceneChanger.change_scene_to_file(GROUND_SCENE_PATH, "LabEntrance")

func _on_to_ground_area_2_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		SceneChanger.change_scene_to_file(GROUND_SCENE_PATH, "LabEntrance")
