extends Node2D

const SECOND_FLOOR_DCEE = "res://SCENES/DIET_DCEE_CEIT/DCEE-BUILDING/second_floor_dcee/second_floor_dcee.tscn"
const LECTURE = "res://SCENES/DIET_DCEE_CEIT/DCEE-BUILDING/LectureScenes/es_lecture_left.tscn"
const OUTSIDE = "res://SCENES/Outside_Scene/OUTSIDE_DIET.tscn"


func _on_to_second_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		SceneChanger.change_scene_to_file(SECOND_FLOOR_DCEE, "Default")

func _on_es_101_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		var room_name: String = "ES101"
		GameManager.current_lecture_room = room_name
		SceneChanger.change_scene_to_file(LECTURE)

func _on_es_102_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		var room_name: String = "ES102"
		GameManager.current_lecture_room = room_name
		SceneChanger.change_scene_to_file(LECTURE)

func _on_es_103_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		var room_name: String = "ES101"
		GameManager.current_lecture_room = room_name
		SceneChanger.change_scene_to_file(LECTURE)

func _on_diet_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		SceneChanger.change_scene_to_file(OUTSIDE, "Spawn")
