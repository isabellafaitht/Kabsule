# ElevatorExitDoor.gd
extends Area2D

# --- Drag your FLOOR scenes from the FileSystem into the Inspector ---
@export var floor_1_scene: PackedScene
@export var floor_2_scene: PackedScene
# -----------------------------------------------------------------

func _ready():
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	if body.is_in_group("player"):
		# Player is leaving!

		# 1. Tell the *next* scene the player is coming from the elevator
		GlobalState.spawn_location_name = "from_elevator"

		# 2. Check the destination and change the scene
		if GlobalState.selected_destination_floor == 1:
			get_tree().change_scene_to_packed(floor_1_scene)
		elif GlobalState.selected_destination_floor == 2:
			get_tree().change_scene_to_packed(floor_2_scene)
		# ... add 'elif' for more floors
