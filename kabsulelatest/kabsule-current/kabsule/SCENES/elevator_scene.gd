# ElevatorInterior.gd
extends Node2D

# --- Drag your nodes from the Scene Tree into the Inspector ---
@export var player: CharacterBody2D
@export var spawn_point: Marker2D
@export var elevator_button: Area2D
@export var elevator_menu: CanvasLayer
# -----------------------------------------------------------

func _ready():
	# --- Add Null Checks to prevent crashes ---

	# 1. Connect this scene's button to its menu
	if elevator_button and elevator_menu:
		# Also, make sure the custom signal "interacted" actually exists
		if elevator_button.has_signal("interacted"):
			elevator_button.interacted.connect(elevator_menu.show_menu)
		else:
			printerr("Elevator Error: The 'elevator_button' node is missing the 'interacted' signal.")
	else:
		printerr("Elevator Error: 'elevator_button' or 'elevator_menu' is not assigned in the Inspector.")


	# 2. Place the player at the spawn point
	if player and spawn_point:
		player.global_position = spawn_point.global_position
	else:
		# This error is OK if you are testing the scene directly
		print("Elevator Info: 'player' or 'spawn_point' is not assigned. This is normal if testing the elevator scene by itself.")


	# 3. Reset the global spawn flag
	# This check ensures your GlobalState autoload is working
	if GlobalState:
		GlobalState.spawn_location_name = "default"
	else:
		printerr("Elevator Error: Cannot find Autoload 'GlobalState'.")
