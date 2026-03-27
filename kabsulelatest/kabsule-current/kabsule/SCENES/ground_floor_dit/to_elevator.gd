# ElevatorEntranceDoor.gd
extends Area2D

# --- Check these in the Inspector! ---
@export var elevator_interior_scene: PackedScene
@export var this_floor_number = 1
# ------------------------------------

func _ready():
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
		GlobalState.selected_destination_floor = this_floor_number
