
extends Node2D

const GROUND = "res://SCENES/DIET_DCEE_CEIT/DIET-BUILDING/third_floor_diet/diet_thirdfloor.tscn"

func _on_to_ground_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		GameManager.complete_task_by_keyword("DIET302")
		SceneChanger.change_scene_to_file(GROUND, "302")

func _on_to_ground_2_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		GameManager.complete_task_by_keyword("DIET302")
		SceneChanger.change_scene_to_file(GROUND, "302-2")
