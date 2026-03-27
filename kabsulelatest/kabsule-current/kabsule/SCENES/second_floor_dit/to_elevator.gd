extends Area2D

# --- Drag the interior scene from FileSystem into the Inspector ---
@export var elevator_interior_scene: PackedScene

# --- Set this for each floor in the Inspector ---
@export var this_floor_number = 2
# ------------------------------------------------

func _ready():
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	if body.is_in_group("player"):
		# Player is entering the elevator.

		# 1. Set the destination to our *current* floor (so the menu knows where we are)
		GlobalState.selected_destination_floor = this_floor_number
		# 2. Go to the elevator interior scene
		get_tree().change_scene_to_packed(elevator_interior_scene)
