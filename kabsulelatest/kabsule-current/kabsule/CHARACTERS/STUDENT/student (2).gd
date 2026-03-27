class_name Player extends CharacterBody2D

@export var move_speed: float = 100.0
@export var starting_direction: Vector2 = Vector2(0, 1)

@onready var animation_tree = $AnimationTree
@onready var animation_state = animation_tree.get("parameters/playback")

func _ready():
	animation_tree.active = true
	animation_state = animation_tree.get("parameters/playback")

	update_animation_parameters(starting_direction)

func _physics_process(_delta):
	# Get input
	var input_direction = Vector2(
		Input.get_action_strength("right") - Input.get_action_strength("left"),
		Input.get_action_strength("down") - Input.get_action_strength("up")
	)

	# Movement
	if input_direction != Vector2.ZERO:
		velocity = input_direction.normalized() * move_speed
	else:
		velocity = Vector2.ZERO

	move_and_slide()

	# Animations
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
