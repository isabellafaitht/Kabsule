extends Node2D

@onready var dit_bounds = $CameraBounds/DIT_Bounds 
@onready var dit_spawn = $dit_spawn

const DORM_PATH = "res://SCENES/DORM/dorm_ground.tscn"
const DIT_BUILDING = "res://SCENES/ground_floor_dit/Ground_Floor_DIT.tscn"
const DIET_BUILDING = "res://SCENES/Outside_Scene/OUTSIDE_DIET.tscn"

func bounds (player):
		player.global_position = dit_spawn.global_position
		var cam = player.get_node("Camera2D")
		if cam: cam.change_bounds(dit_bounds)
		
func _on_to_dit_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		SceneChanger.change_scene_to_file(DIT_BUILDING, "DIT_Inside")

func _on_to_dorm_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		SceneChanger.change_scene_to_file(DORM_PATH, "DORM_Inside")
		
func _on_to_diet_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		SceneChanger.change_scene_to_file(DIET_BUILDING, "Spawn_DIET")
