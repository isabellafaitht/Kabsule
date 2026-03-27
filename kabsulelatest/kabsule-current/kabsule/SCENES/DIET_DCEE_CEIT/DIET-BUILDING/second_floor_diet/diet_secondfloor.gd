extends Node2D

const GROUND_PATH = "res://SCENES/DIET_DCEE_CEIT/DIET-BUILDING/ground_floor_diet/diet_groundfloor.tscn"
const THIRD_PATH = "res://SCENES/DIET_DCEE_CEIT/DIET-BUILDING/third_floor_diet/diet_thirdfloor.tscn"
const DIT201 = "res://SCENES/DIET_DCEE_CEIT/DIET-BUILDING/second_floor_diet/DIET201.tscn"
const DIT202 = "res://SCENES/DIET_DCEE_CEIT/DIET-BUILDING/second_floor_diet/DIET202.tscn"
const DIT203 = "res://SCENES/DIET_DCEE_CEIT/DIET-BUILDING/second_floor_diet/DIET203.tscn"
const DIT204 = "res://SCENES/DIET_DCEE_CEIT/DIET-BUILDING/second_floor_diet/DIET204.tscn"
const LECTURE = "res://SCENES/DIET_DCEE_CEIT/DIET-BUILDING/LECTURE_SCENES/lecture_left.tscn"


func _on_to_ground_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		SceneChanger.change_scene_to_file(GROUND_PATH, "ToGround")

func _on_to_ground_2_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		SceneChanger.change_scene_to_file(GROUND_PATH, "ToGround2")

func _on_to_third_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		SceneChanger.change_scene_to_file(THIRD_PATH, "ToSecond")
		
func _on_to_third_2_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		SceneChanger.change_scene_to_file(THIRD_PATH, "ToSecond2")

func _on_diet_201_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		var room_name: String = "DIET201"
		GameManager.current_lecture_room = room_name
		SceneChanger.change_scene_to_file(LECTURE, "Default")

func _on_diet_2012_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		var room_name: String = "DIET201"
		GameManager.current_lecture_room = room_name
		SceneChanger.change_scene_to_file(LECTURE, "Default2")

func _on_diet_202_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		var room_name: String = "DIET202"
		GameManager.current_lecture_room = room_name
		SceneChanger.change_scene_to_file(LECTURE, "Default") 

func _on_diet_2021_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		var room_name: String = "DIET202"
		GameManager.current_lecture_room = room_name
		SceneChanger.change_scene_to_file(LECTURE, "Default2")
		
func _on_diet_203_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		var room_name: String = "DIET203"
		GameManager.current_lecture_room = room_name
		SceneChanger.change_scene_to_file(LECTURE, "Default")

func _on_diet_2031_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		var room_name: String = "DIET203"
		GameManager.current_lecture_room = room_name
		SceneChanger.change_scene_to_file(LECTURE, "Default2")

func _on_diet_204_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		var room_name: String = "DIET204"
		GameManager.current_lecture_room = room_name
		SceneChanger.change_scene_to_file(LECTURE, "Default") 

func _on_diet_2042_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		var room_name: String = "DIET204"
		GameManager.current_lecture_room = room_name
		SceneChanger.change_scene_to_file(LECTURE, "Default2")
