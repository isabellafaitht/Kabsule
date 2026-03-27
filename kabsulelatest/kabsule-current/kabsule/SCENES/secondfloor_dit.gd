extends Node2D

const BACK_TO_GROUND_SCENE_PATH = "res://SCENES/ground_floor_dit/Ground_Floor_DIT.tscn"
const ITC_201_SCENE = "res://SCENES/second_floor_dit/ITC201.tscn"

func _on_back_to_ground_body_entered(body):
	if body.is_in_group("player"):
		SceneChanger.change_scene_to_file(BACK_TO_GROUND_SCENE_PATH, "Ground_Stair1")

func _on_back_to_ground_2_body_entered(body):
	if body.is_in_group("player"):
		SceneChanger.change_scene_to_file(BACK_TO_GROUND_SCENE_PATH, "Ground_Stair2")

func _on_itc_201_d_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		SceneChanger.change_scene_to_file(ITC_201_SCENE, "ITCEntrance1")

func _on_itc_201_u_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		SceneChanger.change_scene_to_file(ITC_201_SCENE, "ITCEntrance2")
