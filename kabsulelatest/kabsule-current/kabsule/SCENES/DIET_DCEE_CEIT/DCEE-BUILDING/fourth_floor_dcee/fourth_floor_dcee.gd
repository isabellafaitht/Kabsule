extends Node2D

const THIRD = "res://SCENES/DIET_DCEE_CEIT/DCEE-BUILDING/third_floor_dcee/third_floor_dcee.tscn"
const LECTURE = "res://SCENES/DIET_DCEE_CEIT/DCEE-BUILDING/LectureScenes/es_lecture_right.tscn"

func _on_to_third_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		SceneChanger.change_scene_to_file(THIRD, "Default2")

func _on_es_401_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		var room_name: String = "ES401"
		GameManager.current_lecture_room = room_name
		SceneChanger.change_scene_to_file(LECTURE)

func _on_es_402_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		var room_name: String = "ES402"
		GameManager.current_lecture_room = room_name
		SceneChanger.change_scene_to_file(LECTURE)
		
func _on_es_403_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		var room_name: String = "ES403"
		GameManager.current_lecture_room = room_name
		SceneChanger.change_scene_to_file(LECTURE)
