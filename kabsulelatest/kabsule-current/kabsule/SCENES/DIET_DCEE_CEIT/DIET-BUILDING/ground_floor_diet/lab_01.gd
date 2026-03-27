extends Node2D

const GROUND = "res://SCENES/DIET_DCEE_CEIT/DIET-BUILDING/ground_floor_diet/diet_groundfloor.tscn"

func _on_lab_011_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		GameManager.complete_task_by_keyword("LAB01")
		SceneChanger.change_scene_to_file(GROUND, "LAB01") 

func _on_lab_012_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		GameManager.complete_task_by_keyword("LAB01")
		SceneChanger.change_scene_to_file(GROUND, "LAB01-2") 
