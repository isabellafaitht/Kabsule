extends Control

@onready var parallax_bg = $ParallaxBackground
@onready var anim_player = $CanvasLayer/AnimationPlayer
@onready var progress_bar = $CanvasLayer/ProgressBar
@onready var status_label = $CanvasLayer/Label

var scene_path: String
var min_load_time: float = 2.0 
var load_timer: float = 0.0
var load_finished: bool = false

func _ready():
	print("--- LOADING DIT SCREEN STARTED ---")
	
	# Logic to set text
	match SceneChanger.transition_type:
		"LEAVING_DIT":
			status_label.text = "Leaving DIT Building..."
		"TO_SCHOOL":
			status_label.text = "Going to Campus..."
			
	scene_path = SceneChanger.target_scene_path
	
	if scene_path == "":
		print("Error: No scene path")
		return

	ResourceLoader.load_threaded_request(scene_path)
	load_timer = 0.0
	load_finished = false

func _process(delta):
	# MOVED SCROLLING LOGIC HERE
	if parallax_bg:
		parallax_bg.scroll_offset.x -= 200 * delta
	
	load_timer += delta
	
	var progress = []
	var status = ResourceLoader.load_threaded_get_status(scene_path, progress)
	
	if status == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		if not progress.is_empty():
			progress_bar.value = progress[0] * 100
	elif status == ResourceLoader.THREAD_LOAD_LOADED and not load_finished:
		load_finished = true
		progress_bar.value = 100

	if load_finished and load_timer >= min_load_time:
		_final_transition()

func _final_transition():
	set_process(false)
	SceneChanger.transition_layer.visible = true
	SceneChanger.animation_player.play("fade_out")
	await SceneChanger.animation_player.animation_finished
	
	var packed_scene = ResourceLoader.load_threaded_get(scene_path)
	if packed_scene:
		get_tree().change_scene_to_packed(packed_scene)
		SceneChanger.animation_player.play("fade_in")
		await SceneChanger.animation_player.animation_finished
		SceneChanger.transition_layer.visible = false
	
	SceneChanger.is_transitioning = false
