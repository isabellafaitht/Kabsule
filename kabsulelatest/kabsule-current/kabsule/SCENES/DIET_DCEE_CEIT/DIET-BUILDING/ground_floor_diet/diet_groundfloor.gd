extends Node2D

const OUTSIDE_DIET = "res://SCENES/Outside_Scene/OUTSIDE_DIET.tscn"
const SECOND_FLOOR = "res://SCENES/DIET_DCEE_CEIT/DIET-BUILDING/second_floor_diet/diet_secondfloor.tscn"
const LAB01 = "res://SCENES/DIET_DCEE_CEIT/DIET-BUILDING/ground_floor_diet/LAB01.tscn"
const LAB02 = "res://SCENES/DIET_DCEE_CEIT/DIET-BUILDING/ground_floor_diet/LAB02.tscn"
const LAB03 = "res://SCENES/DIET_DCEE_CEIT/DIET-BUILDING/ground_floor_diet/LAB03.tscn"
const LAB04 = "res://SCENES/DIET_DCEE_CEIT/DIET-BUILDING/ground_floor_diet/LAB04.tscn"
const LECTURE = "res://SCENES/DIET_DCEE_CEIT/DIET-BUILDING/LECTURE_SCENES/lab_lecture.tscn"

func _on_to_outside_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		SceneChanger.change_scene_to_file(OUTSIDE_DIET, "Spawn_DIET2")

func _on_to_second_floor_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		SceneChanger.change_scene_to_file(SECOND_FLOOR, "ToSecond")
	
func _on_to_second_2_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		SceneChanger.change_scene_to_file(SECOND_FLOOR, "ToSecondFloor") 

func _on_lab_01_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		var room_name: String = "LAB01"
		GameManager.current_lecture_room = room_name
		SceneChanger.change_scene_to_file(LECTURE, "Default") 
		
func _on_lab_012_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		var room_name: String = "LAB01"
		GameManager.current_lecture_room = room_name
		SceneChanger.change_scene_to_file(LECTURE, "Default2")  

func _on_lab_02_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		var room_name: String = "LAB02"
		GameManager.current_lecture_room = room_name
		SceneChanger.change_scene_to_file(LECTURE, "Default") 

func _on_lab_022_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		var room_name: String = "LAB02"
		GameManager.current_lecture_room = room_name
		SceneChanger.change_scene_to_file(LECTURE, "Default2") 

func _on_lab_03_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		var room_name: String = "LAB03"
		GameManager.current_lecture_room = room_name
		SceneChanger.change_scene_to_file(LECTURE, "Default") 
			
func _on_lab_032_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		var room_name: String = "LAB03"
		GameManager.current_lecture_room = room_name
		SceneChanger.change_scene_to_file(LECTURE, "Default2")
 
func _on_lab_04_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		var room_name: String = "LAB04"
		GameManager.current_lecture_room = room_name
		SceneChanger.change_scene_to_file(LECTURE, "Default") 

func _on_lab_042_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		var room_name: String = "LAB04"
		GameManager.current_lecture_room = room_name
		SceneChanger.change_scene_to_file(LECTURE, "Default2") 
