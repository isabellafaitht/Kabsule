extends Node2D
# References to our nodes
@onready var tutorial_label = $CanvasLayer/TutorialLabel
@onready var door_blocker = $DoorBlocker/CollisionShape2D

const house_scene = "res://SCENES/DORM/dorm_room.tscn"
const outside_scene = "res://SCENES/Outside_Scene/outside.tscn"
@onready var animation_player = $AnimationPlayer
@onready var arrow = $Arrow_DormInside
var is_transitioning: bool = false

func _ready() -> void:
#	arrow.hide()
	#if GameData.tutorial_completed == true:
	#	$CanvasLayer/TutorialLabel.visible = false
	#	unlock_exit()
	#	arrow.show()
	#	animation_player.play("arrow")
	#	return
	# If no, start the tutorial as normal
	#update_tutorial_ui()
	
	await get_tree().process_frame
	await get_tree().process_frame
	GameManager.is_clock_running = true
#	unlock_exit()

func _on_to_room_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		SceneChanger.change_scene_to_file(house_scene, "InsideRoom")

func _on_to_house_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		SceneChanger.change_scene_to_file(house_scene, "InsideHouse")
		GameManager.increase_stress()

func _on_to_kwarto_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		SceneChanger.change_scene_to_file(house_scene, "LoobNgKwarto")

func _on_to_second_floor_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		SceneChanger.change_scene_to_file(house_scene, "LabasNgKwarto")

func _on_to_outside_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		SceneChanger.change_scene_to_file(outside_scene, "FromDorm")

# The Tutorial States
enum TutorialState { TEACH_MOVE, TEACH_INTERACT, TEACH_INVENTORY, COMPLETED }
var current_state = TutorialState.TEACH_MOVE

# Tracking specific keys for the first step
var has_pressed_w = false
var has_pressed_a = false
var has_pressed_s = false
var has_pressed_d = false

func _input(event):
	# Safety check: If transitioning, eat ALL inputs so nothing weird happens
	if is_transitioning:
		# If you press a key while fading out, we ignore it
		return 

	#match current_state:
	#	TutorialState.TEACH_MOVE:
	#		check_movement_inputs(event)
	#	TutorialState.TEACH_INTERACT:
	#		check_interact_inputs(event)
	#	TutorialState.TEACH_INVENTORY:
	#		check_inventory_inputs(event)

func _process(_delta):
	# Only check if we are currently in the movement stage
	#if current_state == TutorialState.TEACH_MOVE:
		check_joystick_movement()

func check_joystick_movement():
	var joystick = $CharacterBody2D/MobileControls/ControlContainer/VirtualJoystick
	
	# Check if the joystick is being moved at all
	#if joystick and joystick.input_vector.length() > 0.1: 
	#	has_pressed_w = true
	#	has_pressed_a = true
	#	has_pressed_s = true
	#	has_pressed_d = true
	#	advance_tutorial()

#func check_movement_inputs(event):
	# Keyboard logic remains the same
	#if event.is_action_pressed("up"): has_pressed_w = true
	#if event.is_action_pressed("left"): has_pressed_a = true
	#if event.is_action_pressed("down"): has_pressed_s = true
	#if event.is_action_pressed("right"): has_pressed_d = true
	
	#if has_pressed_w and has_pressed_a and has_pressed_s and has_pressed_d:
#		advance_tutorial()

#func check_interact_inputs(event):
#	if event.is_action_pressed("interact"):
#		advance_tutorial()

func check_inventory_inputs(event):
	if event.is_action_pressed("toggle_inventory"):
		get_viewport().set_input_as_handled()
		
#		advance_tutorial()

##func advance_tutorial():
	# Move logic to the next state
#	if current_state == TutorialState.TEACH_MOVE:
#		current_state = TutorialState.TEACH_INTERACT
#	elif current_state == TutorialState.TEACH_INTERACT:
#		current_state = TutorialState.TEACH_INVENTORY
#	elif current_state == TutorialState.TEACH_INVENTORY:
#		current_state = TutorialState.COMPLETED
		
#		GameData.tutorial_completed = true 

	
#	update_tutorial_ui()


#func update_tutorial_ui():
	# Create a tween for animation
#	var tween = create_tween()
	
	# Fade text out
#	tween.tween_property(tutorial_label, "modulate:a", 0.0, 0.2)
	
	# Wait for fade out to finish then change text
#	tween.tween_callback(func():
#		match current_state:	
#			TutorialState.TEACH_MOVE:
#				tutorial_label.text = "Use WASD / Arrow Keys OR the Joystick to move."
#			TutorialState.TEACH_INTERACT:
#				tutorial_label.text = "Press 'E' to interact."
#			TutorialState.TEACH_INVENTORY:
#				tutorial_label.text = "Press TAB or I to Open Inventory"
#			TutorialState.COMPLETED:
#				tutorial_label.visible = false
#	)
	
	# Fade text back in (unless completed)
#	if current_state != TutorialState.COMPLETED:
	#	tween.tween_property(tutorial_label, "modulate:a", 1.0, 0.2)

#func unlock_exit():
	# Disable the collision shape so the player can walk through
#	door_blocker.set_deferred("disabled", true)
#	arrow.show()
#	animation_player.play("arrow")
