extends Node2D

const BACK_TO_SECOND_FLOOR_SCENE = "res://SCENES/second_floor_dit/SECONDFLOOR_DIT.tscn"

	
func _on_itc_201_up_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		GameManager.complete_task_by_keyword("ITC 201")
		SceneChanger.change_scene_to_file(BACK_TO_SECOND_FLOOR_SCENE, "ITC201_2")
