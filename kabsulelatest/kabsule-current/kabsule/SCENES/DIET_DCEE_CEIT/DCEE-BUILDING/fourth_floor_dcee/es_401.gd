extends Node2D

const BACK = "res://SCENES/DIET_DCEE_CEIT/DCEE-BUILDING/fourth_floor_dcee/fourth_floor_dcee.tscn"


func _on_to_dcee_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		GameManager.complete_task_by_keyword("ES401")
		SceneChanger.change_scene_to_file(BACK, "DEFAULT1")
