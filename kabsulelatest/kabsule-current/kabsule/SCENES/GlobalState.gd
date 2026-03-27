# GlobalState.gd
extends Node

# --- Elevator Variables ---
var spawn_location_name = "default" # "default", "from_elevator"
var selected_destination_floor = 1

# --- SceneChanger Variables ---
var scene_changer_spawn_point: String = ""
var is_transitioning: bool = false  # <-- ADD THIS LINE
