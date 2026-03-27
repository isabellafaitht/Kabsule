extends TileMapLayer

const BACK_TO_SECOND_FLOOR_SCENE = "res://SCENES/second_floor_dit/SECONDFLOOR_DIT.tscn"

func _on_to_ground_area_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		GameManager.complete_task_by_keyword("CCL 203")
		SceneChanger.change_scene_to_file(BACK_TO_SECOND_FLOOR_SCENE, "CCL203_1")

func _on_to_ground_area_2_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		GameManager.complete_task_by_keyword("CCL 203")
		SceneChanger.change_scene_to_file(BACK_TO_SECOND_FLOOR_SCENE, "CCL203_2")
