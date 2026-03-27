extends Node2D

const BACK_TO_SCENE = "res://SCENES/fourth_floor_dit/FOURTHFLOOR_DIT.tscn"

func _on_itc_403_down_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		GameManager.complete_task_by_keyword("ITC 403")
		SceneChanger.change_scene_to_file(BACK_TO_SCENE, "ITC403_1")

func _on_itc_403_up_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		GameManager.complete_task_by_keyword("ITC 403")
		SceneChanger.change_scene_to_file(BACK_TO_SCENE, "ITC403_2")
