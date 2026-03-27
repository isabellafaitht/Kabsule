extends Node

# --- SCENE PATHS ---
const LOADING_SCREEN_PATH = "res://SCENES/LoadingScreen.tscn" 
const DORM_PATH = "res://SCENES/DORM/dorm_room.tscn"
const OUTSIDE_PATH = "res://SCENES/Outside_Scene/outside.tscn"
const DIT_INSIDE = "res://SCENES/ground_floor_dit/Ground_Floor_DIT.tscn"

# --- NEW LOADING SCREEN ---
const LOADING_DIT = "res://SCENES/Loading_Screens/DIT/loading_dit.tscn"

# --- NODES ---
@onready var transition_layer: CanvasLayer = $TransitionLayer
@onready var animation_player: AnimationPlayer = $TransitionLayer/AnimationPlayer
var _loading_path: String = ""
var _is_loading_in_background: bool = false

# --- STATE ---
var is_transitioning := false
var spawn_point_name: String = ""
var target_scene_path: String = ""
var transition_type: String = ""

func _ready():
	# Ensure the transition layer exists to prevent crashes
	if transition_layer:
		transition_layer.visible = false
	else:
		push_error("SceneChanger: TransitionLayer not found!")

func change_scene_to_file(scene_path: String, target_spawn_point: String = ""):
	if is_transitioning: return
	is_transitioning = true
	
	target_scene_path = scene_path
	spawn_point_name = target_spawn_point

	# 1. Start the Background Load Request
	ResourceLoader.load_threaded_request(scene_path)
	_loading_path = scene_path
	_is_loading_in_background = true

	# 2. Visual Transition (Fade Out)
	transition_layer.visible = true
	animation_player.play("fade_out")
	await animation_player.animation_finished

	# 3. Instead of switching immediately, we wait for the load to finish
	_check_loading_status()

func _check_loading_status():
	var status = ResourceLoader.load_threaded_get_status(_loading_path)
	
	if status == ResourceLoader.THREAD_LOAD_LOADED:
		# Scene is ready!
		var new_scene = ResourceLoader.load_threaded_get(_loading_path)
		get_tree().change_scene_to_packed(new_scene)
		
		# Finish animation
		animation_player.play("fade_in")
		await animation_player.animation_finished
		transition_layer.visible = false
		is_transitioning = false
		_is_loading_in_background = false
	elif status == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		# Still loading? Wait one frame and check again
		await get_tree().process_frame
		_check_loading_status()
	else:
		push_error("Loading failed for: " + _loading_path)
