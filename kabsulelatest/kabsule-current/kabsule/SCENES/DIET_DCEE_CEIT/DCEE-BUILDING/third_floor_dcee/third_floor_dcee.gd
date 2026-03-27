extends Node2D

const SECOND = "res://SCENES/DIET_DCEE_CEIT/DCEE-BUILDING/second_floor_dcee/second_floor_dcee.tscn"
const FOURTH = "res://SCENES/DIET_DCEE_CEIT/DCEE-BUILDING/fourth_floor_dcee/fourth_floor_dcee.tscn"
const LECTURE = "res://SCENES/DIET_DCEE_CEIT/DCEE-BUILDING/LectureScenes/es_lecture_right.tscn"

func _on_to_second_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		SceneChanger.change_scene_to_file(SECOND, "Default2")
		
func _on_to_fourth_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		SceneChanger.change_scene_to_file(FOURTH, "Default")

func _on_es_301_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		var room_name: String = "ES301"
		GameManager.current_lecture_room = room_name
		SceneChanger.change_scene_to_file(LECTURE)

func _on_es_302_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		var room_name: String = "ES302"
		GameManager.current_lecture_room = room_name
		SceneChanger.change_scene_to_file(LECTURE)

func _on_es_303_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		var room_name: String = "ES303"
		GameManager.current_lecture_room = room_name
		SceneChanger.change_scene_to_file(LECTURE)
