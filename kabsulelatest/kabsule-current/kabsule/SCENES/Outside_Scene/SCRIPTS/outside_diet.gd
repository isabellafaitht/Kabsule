extends Node2D

@onready var diet_bounds = $DIET_Bounds
@onready var diet_spawn = $Spawn_DIET
const DIT_PATH = "res://SCENES/Outside_Scene/OUTSIDE_DIT.tscn"
const GROUND_FLOOR_DIET = "res://SCENES/DIET_DCEE_CEIT/DIET-BUILDING/ground_floor_diet/diet_groundfloor.tscn"
@onready var anim_player = $AnimationPlayer
const DCEE = "res://SCENES/DIET_DCEE_CEIT/DCEE-BUILDING/ground_floor_dcee/ground_floor_dcee.tscn"

func _ready() -> void:
	anim_player.play("arrow")
	
func bounds (player):
		player.global_position = diet_spawn.global_position
		var cam = player.get_node("Camera2D")
		if cam: cam.change_bounds(diet_bounds)
		
func _on_to_dit_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		SceneChanger.change_scene_to_file(DIT_PATH, "Spawn_DIT")
		
func _on_to_diet_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		SceneChanger.change_scene_to_file(GROUND_FLOOR_DIET, "Spawn_DIET")
		
func _on_to_dcee_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		SceneChanger.change_scene_to_file(DCEE, "Spawn")
