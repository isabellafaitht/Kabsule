extends Node2D

const BACK_TO_THIRD = "res://SCENES/third_floor_dit/THIRDFLOOR_DIT.tscn"
const ITC_401_SCENE = "res://SCENES/LECTURE SCENES/lecture_scene.tscn"
const ITC_402_SCENE = "res://SCENES/LECTURE SCENES/lecture_scene.tscn"
const ITC_403_SCENE = "res://SCENES/LECTURE SCENES/lecture_scene.tscn"
const ITC_404_SCENE = "res://SCENES/LECTURE SCENES/lecture_scene.tscn"


func _on_back_to_third_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		SceneChanger.change_scene_to_file(BACK_TO_THIRD, "Stairs4_1")

func _on_itc_402_down_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		var room_name: String = "ITC402"
		GameManager.current_lecture_room = room_name
		SceneChanger.change_scene_to_file(ITC_402_SCENE, "ITC402_1")

func _on_itc_402_up_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		var room_name: String = "ITC402"
		GameManager.current_lecture_room = room_name
		SceneChanger.change_scene_to_file(ITC_402_SCENE, "ITC402_2")

func _on_itc_401_down_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		var room_name: String = "ITC401"
		GameManager.current_lecture_room = room_name
		SceneChanger.change_scene_to_file(ITC_401_SCENE, "ITC401_1")

func _on_itc_401_up_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		var room_name: String = "ITC401"
		GameManager.current_lecture_room = room_name
		SceneChanger.change_scene_to_file(ITC_401_SCENE, "ITC401_2")

func _on_itc_403_down_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		var room_name: String = "ITC403"
		GameManager.current_lecture_room = room_name
		SceneChanger.change_scene_to_file(ITC_403_SCENE, "ITC403_1")

func _on_itc_403_up_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		var room_name: String = "ITC403"
		GameManager.current_lecture_room = room_name
		SceneChanger.change_scene_to_file(ITC_403_SCENE, "ITC403_2")
		
func _on_itc_404_down_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		var room_name: String = "ITC404"
		GameManager.current_lecture_room = room_name
		SceneChanger.change_scene_to_file(ITC_404_SCENE, "ITC404_1")

func _on_itc_404_up_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		var room_name: String = "ITC404"
		GameManager.current_lecture_room = room_name
		SceneChanger.change_scene_to_file(ITC_404_SCENE, "ITC404_2")

func _on_back_to_third_2_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		SceneChanger.change_scene_to_file(BACK_TO_THIRD, "Stairs4_2")
