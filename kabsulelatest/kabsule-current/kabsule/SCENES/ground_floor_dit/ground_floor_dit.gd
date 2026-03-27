extends Node2D
#For Dialogue
@onready var dialogue_box = $DialogueUI
# This is the path to the scene we want to load.
const CLASSROOM_SCENE_PATH = "res://SCENES/ground_floor_dit/classroom.tscn"
const LAB_SCENE_PATH = "res://SCENES/ground_floor_dit/ComputerLab.tscn"
const CLASS1RIGHT_SCENE_PATH = "res://SCENES/ground_floor_dit/classroom1_right.tscn"
const SECOND_FLOOR_SCENE_PATH = "res://SCENES/second_floor_dit/SECONDFLOOR_DIT.tscn"
const OUTSIDE = "res://SCENES/Outside_Scene/OUTSIDE_DIT.tscn"
const LECTURE = "res://SCENES/LECTURE SCENES/lecture_scene.tscn"
	
func _on_to_classroom_area_body_entered(body):
	if body.is_in_group("player"):
		var room_name = "thesis_scene"
		GameManager.current_lecture_room = room_name
		# Tell the SceneChanger we want to appear at the "WorldEntrance" marker IN THE HOUSE.
		SceneChanger.change_scene_to_file(LECTURE, "WorldEntrance")

func _on_to_lab_area_body_entered(body):
	if body.is_in_group("player"):
		# Tell the SceneChanger we want to appear at the "WorldEntrance" marker IN THE HOUSE.
		SceneChanger.change_scene_to_file(LAB_SCENE_PATH, "WorldEntrance")

func _on_to_class_1_area_body_entered(body):
	if body.is_in_group("player"):
		SceneChanger.change_scene_to_file(CLASS1RIGHT_SCENE_PATH, "WorldEntrance")

func _on_to_second_floor_body_entered(body):
	if body.is_in_group("player"):
		SceneChanger.change_scene_to_file(SECOND_FLOOR_SCENE_PATH, "WorldEntrance")

func _on_to_second_floor_1_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		SceneChanger.change_scene_to_file(SECOND_FLOOR_SCENE_PATH, "WorldEntrance1")

func _on_to_outside_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		SceneChanger.change_scene_to_file(OUTSIDE, "DIT_Outside")
