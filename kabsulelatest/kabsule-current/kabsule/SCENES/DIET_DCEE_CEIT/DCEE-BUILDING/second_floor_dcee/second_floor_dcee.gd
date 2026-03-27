extends Node2D

const GROUND = "res://SCENES/DIET_DCEE_CEIT/DCEE-BUILDING/ground_floor_dcee/ground_floor_dcee.tscn"
const THIRD = "res://SCENES/DIET_DCEE_CEIT/DCEE-BUILDING/third_floor_dcee/third_floor_dcee.tscn"
const LECTURE = "res://SCENES/DIET_DCEE_CEIT/DCEE-BUILDING/LectureScenes/es_lecture_left.tscn"


func _on_to_ground_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		SceneChanger.change_scene_to_file(GROUND, "Default")

func _on_to_third_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		SceneChanger.change_scene_to_file(THIRD, "Default")

func _on_es_201_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		var room_name: String = "ES201"
		GameManager.current_lecture_room = room_name
		SceneChanger.change_scene_to_file(LECTURE)

func _on_es_202_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		var room_name: String = "ES202"
		GameManager.current_lecture_room = room_name
		SceneChanger.change_scene_to_file(LECTURE)

func _on_es_203_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		var room_name: String = "ES203"
		GameManager.current_lecture_room = room_name
		SceneChanger.change_scene_to_file(LECTURE)
