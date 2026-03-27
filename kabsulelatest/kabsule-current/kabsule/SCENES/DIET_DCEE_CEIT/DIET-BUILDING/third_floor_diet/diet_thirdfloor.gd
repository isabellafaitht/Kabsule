extends Node2D

const SECOND_PATH = "res://SCENES/DIET_DCEE_CEIT/DIET-BUILDING/second_floor_diet/diet_secondfloor.tscn"
const DIET301 = "res://SCENES/DIET_DCEE_CEIT/DIET-BUILDING/third_floor_diet/DIET301.tscn"
const DIET302 = "res://SCENES/DIET_DCEE_CEIT/DIET-BUILDING/third_floor_diet/DIET302.tscn"
const DIET303 = "res://SCENES/DIET_DCEE_CEIT/DIET-BUILDING/third_floor_diet/DIET303.tscn"
const DIET304 = "res://SCENES/DIET_DCEE_CEIT/DIET-BUILDING/third_floor_diet/DIET304.tscn"
const LECTURE = "res://SCENES/DIET_DCEE_CEIT/DIET-BUILDING/LECTURE_SCENES/lecture_left.tscn"

func _on_to_second_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		SceneChanger.change_scene_to_file(SECOND_PATH, "FromSecond")

func _on_to_second_2_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		SceneChanger.change_scene_to_file(SECOND_PATH, "FromSecond2") 

func _on_diet_301_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		var room_name: String = "DIET301"
		GameManager.current_lecture_room = room_name
		SceneChanger.change_scene_to_file(LECTURE, "Default")
		
func _on_diet_3012_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		var room_name: String = "DIET301"
		GameManager.current_lecture_room = room_name
		SceneChanger.change_scene_to_file(LECTURE, "Default2") 

func _on_diet_302_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		var room_name: String = "DIET302"
		GameManager.current_lecture_room = room_name
		SceneChanger.change_scene_to_file(LECTURE, "Default")

func _on_diet_3022_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		var room_name: String = "DIET302"
		GameManager.current_lecture_room = room_name
		SceneChanger.change_scene_to_file(LECTURE, "Default2")
	
func _on_diet_303_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		var room_name: String = "DIET303"
		GameManager.current_lecture_room = room_name
		SceneChanger.change_scene_to_file(LECTURE, "Default")
		
func _on_diet_3032_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		var room_name: String = "DIET303"
		GameManager.current_lecture_room = room_name
		SceneChanger.change_scene_to_file(LECTURE, "Default2")

func _on_diet_304_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		var room_name: String = "DIET304"
		GameManager.current_lecture_room = room_name
		SceneChanger.change_scene_to_file(LECTURE, "Default")

func _on_diet_3042_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		var room_name: String = "DIET304"
		GameManager.current_lecture_room = room_name
		SceneChanger.change_scene_to_file(LECTURE, "Default2")
