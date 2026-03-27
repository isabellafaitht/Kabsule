extends CharacterBody2D

@export var move_speed: float = 125.0
@export var starting_direction: Vector2 = Vector2(0, 0.5)

# Ensure this class exists in your project, or change type to Node if generic
var item_in_range: Node = null 

@onready var animation_tree = $AnimationTree
@onready var animation_state = animation_tree.get("parameters/playback")
@onready var main_camera = get_viewport().get_camera_2d()
@onready var interaction_area = $InteractionArea

func _ready():
	# Check if the SceneChanger has a spawn point name for us.
	# Ensure you have a SceneChanger autoload or remove this block if not needed.
	if get_tree().root.has_node("SceneChanger"):
		var scene_changer = get_tree().root.get_node("SceneChanger")
		if "spawn_point_name" in scene_changer and scene_changer.spawn_point_name != "":
			var spawn_point_node = get_tree().get_root().find_child(scene_changer.spawn_point_name, true, false)
			if is_instance_valid(spawn_point_node):
				self.global_position = spawn_point_node.global_position
			else:
				print("Warning: Could not find spawn point named '", scene_changer.spawn_point_name, "'")
			scene_changer.spawn_point_name = ""
		
func _process(_delta):
	# This must run every frame to keep the camera focused on the player
	if main_camera:
		main_camera.global_position = global_position
#	$MobileControls.visible = !DialogueManager.is_active
		
func _physics_process(_delta):
	# 1. Get Keyboard Input
	var input_direction = Vector2(
		Input.get_action_strength("right") - Input.get_action_strength("left"),
		Input.get_action_strength("down") - Input.get_action_strength("up")
	)
	
	# 2. If no keyboard input, use the Virtual Joystick
	# Make sure the path to your joystick node is correct!
	if input_direction == Vector2.ZERO:
		input_direction = $MobileControls/ControlContainer/VirtualJoystick.input_vector

	# Movement logic (unchanged)
	if input_direction != Vector2.ZERO:
		velocity = input_direction.normalized() * move_speed
	else:
		velocity = Vector2.ZERO
		
	move_and_slide()

	# Animations (unchanged)
	update_animation_parameters(input_direction)


func update_animation_parameters(move_input: Vector2) -> void:
	if move_input != Vector2.ZERO:
		# Update blend positions for both states
		animation_tree.set("parameters/Walk/blend_position", move_input)
		animation_tree.set("parameters/Idle/blend_position", move_input)
		# Switch to Walk
		animation_state.travel("Walk")
	else:
		# Switch to Idle
		animation_state.travel("Idle")

func _unhandled_input(event):
	# 1. Existing Pickup Logic
	if event.is_action_pressed("pickup"):
		if item_in_range != null and item_in_range.has_method("pickup"):
			item_in_range.pickup()
			
	# 2. Generic Interaction Logic (Notes & Tables)
	if event.is_action_pressed("interact"):
		var interact_success = false
		
		# CHECK BODIES (NPCs, Static Objects)
		var overlapping_bodies = interaction_area.get_overlapping_bodies()
		for body in overlapping_bodies:
			if body == self: continue 
			if body.has_method("interact"):
				body.interact()
				interact_success = true
				break # Stop after finding one
		
		# CHECK AREAS (This is what we added for Notes/Table)
		# If we haven't interacted with a body yet, check for areas
		if not interact_success:
			var overlapping_areas = interaction_area.get_overlapping_areas()
			for area in overlapping_areas:
				if area.has_method("interact"):
					area.interact()
					break

# This is called by the ItemPickup's Area2D
func set_item_in_range(item):
	item_in_range = item
