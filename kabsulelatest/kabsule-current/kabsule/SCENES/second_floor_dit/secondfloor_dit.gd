extends Node2D

@onready var camera = $CharacterBody2D2/Camera2D
const BACK_TO_GROUND_SCENE_PATH = "res://SCENES/ground_floor_dit/Ground_Floor_DIT.tscn"
const ITC_201_SCENE = "res://SCENES/LECTURE SCENES/lecture_scene.tscn"
const CCL_201_SCENE = "res://SCENES/LECTURE SCENES/lab_lecture.tscn"
const CCL_202_SCENE = "res://SCENES/LECTURE SCENES/lab_lecture.tscn"
const CCL_203_SCENE = "res://SCENES/LECTURE SCENES/lab_lecture.tscn"
const CCL_204_SCENE = "res://SCENES/LECTURE SCENES/lab_lecture.tscn"
const TO_THIRD_FLOOR = "res://SCENES/third_floor_dit/THIRDFLOOR_DIT.tscn"

func _on_back_to_ground_body_entered(body):
	if body.is_in_group("player"):
		SceneChanger.change_scene_to_file(BACK_TO_GROUND_SCENE_PATH, "Ground_Stair1")

func _on_back_to_ground_2_body_entered(body):
	if body.is_in_group("player"):
		SceneChanger.change_scene_to_file(BACK_TO_GROUND_SCENE_PATH, "Ground_Stair2")

func _on_itc_201_down_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		var room_name: String = "ITC201"
		GameManager.current_lecture_room = room_name
		SceneChanger.change_scene_to_file(ITC_201_SCENE, "ITCEntrance1")

func _on_itc_201_up_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		var room_name: String = "ITC201"
		GameManager.current_lecture_room = room_name
		SceneChanger.change_scene_to_file(ITC_201_SCENE, "ITCEntrance2")

func _on_ccl_201_down_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		var room_name: String = "CCL201"
		GameManager.current_lecture_room = room_name
		SceneChanger.change_scene_to_file(CCL_201_SCENE, "CCL201_1")

func _on_ccl_201_up_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		var room_name: String = "CCL201"
		GameManager.current_lecture_room = room_name
		SceneChanger.change_scene_to_file(CCL_201_SCENE, "CCL201_2")
		
func _on_ccl_202_down_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		var room_name: String = "CCL202"
		GameManager.current_lecture_room = room_name
		SceneChanger.change_scene_to_file(CCL_202_SCENE, "CCL202_1")

func _on_ccl_202_up_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		var room_name: String = "CCL202"
		GameManager.current_lecture_room = room_name
		SceneChanger.change_scene_to_file(CCL_202_SCENE, "CCL202_2")

func _on_ccl_203_down_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		var room_name: String = "CCL203"
		GameManager.current_lecture_room = room_name
		SceneChanger.change_scene_to_file(CCL_203_SCENE, "CCL203_1")

func _on_ccl_203_up_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		var room_name: String = "CCL203"
		GameManager.current_lecture_room = room_name
		SceneChanger.change_scene_to_file(CCL_203_SCENE, "CCL203_2")

func _on_ccl_204_down_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		var room_name: String = "CCL204"
		GameManager.current_lecture_room = room_name
		SceneChanger.change_scene_to_file(CCL_204_SCENE, "CCL204_1")

func _on_ccl_204_up_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		var room_name: String = "CCL204"
		GameManager.current_lecture_room = room_name
		SceneChanger.change_scene_to_file(CCL_204_SCENE, "CCL204_2")

func _on_to_third_floor_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		SceneChanger.change_scene_to_file(TO_THIRD_FLOOR, "Stairs3_1")
		
func _on_to_third_floor_2_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		SceneChanger.change_scene_to_file(TO_THIRD_FLOOR, "Stairs3_2")
