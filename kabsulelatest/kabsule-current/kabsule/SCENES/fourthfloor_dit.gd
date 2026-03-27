extends Node2D

const BACK_TO_SECOND = "res://SCENES/second_floor_dit/SECONDFLOOR_DIT.tscn"
const CCL_301_SCENE = "res://SCENES/third_floor_dit/CCL301.tscn"
const CCL_302_SCENE = "res://SCENES/third_floor_dit/CCL302.tscn"
const CCL_303_SCENE = "res://SCENES/third_floor_dit/CCL303.tscn"
const CCL_304_SCENE = "res://SCENES/third_floor_dit/CCL304.tscn"
const FOURTH_FLOOR_SCENE = "res://SCENES/fourth_floor_dit/FOURTHFLOOR.tscn"

func _on_back_to_second_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		SceneChanger.change_scene_to_file(BACK_TO_SECOND, "Stairs2_1")

func _on_back_to_second_2_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		SceneChanger.change_scene_to_file(BACK_TO_SECOND, "Stairs2_2")

func _on_ccl_301_down_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		SceneChanger.change_scene_to_file(CCL_301_SCENE, "CCL301_1")

func _on_ccl_301_up_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		SceneChanger.change_scene_to_file(CCL_301_SCENE, "CCL301_2")

func _on_ccl_302_down_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		SceneChanger.change_scene_to_file(CCL_302_SCENE, "CCL302_1")
		
func _on_ccl_302_up_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		SceneChanger.change_scene_to_file(CCL_302_SCENE, "CCL302_2")

func _on_ccl_303_down_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		SceneChanger.change_scene_to_file(CCL_303_SCENE, "CCL303_1")

func _on_ccl_303_up_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		SceneChanger.change_scene_to_file(CCL_303_SCENE, "CCL303_2")

func _on_ccl_304_down_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		SceneChanger.change_scene_to_file(CCL_304_SCENE, "CCL304_1")

func _on_ccl_304_up_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		SceneChanger.change_scene_to_file(CCL_304_SCENE, "CCL304_2")

func _on_to_fourth_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		SceneChanger.change_scene_to_file(FOURTH_FLOOR_SCENE, "CCL304_1")
