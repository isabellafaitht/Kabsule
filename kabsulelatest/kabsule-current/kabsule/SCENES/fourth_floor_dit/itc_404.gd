extends Node2D

const BACK_TO_SCENE = "res://SCENES/fourth_floor_dit/FOURTHFLOOR_DIT.tscn"

func _on_itc_404_down_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		GameManager.complete_task_by_keyword("ITC 404")
		SceneChanger.change_scene_to_file(BACK_TO_SCENE, "ITC404_1")

func _on_itc_404_up_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		GameManager.complete_task_by_keyword("ITC 404")
		SceneChanger.change_scene_to_file(BACK_TO_SCENE, "ITC404_2")
