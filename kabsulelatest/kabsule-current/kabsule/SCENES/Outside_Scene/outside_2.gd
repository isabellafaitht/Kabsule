extends Node2D

const Back_to_other_world= "res://SCENES/Outside_Scene/outside.tscn"

func _on_back_area_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		SceneChanger.change_scene_to_file(Back_to_other_world, "OUTSIDE1")
