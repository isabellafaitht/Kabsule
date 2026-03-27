extends Control

@onready var parallax_bg = $BackgroundLayers
@onready var anim_player = $AnimationPlayer
@onready var progress_bar = $ProgressBar
@onready var status_label = $Label

var scene_path: String
var min_load_time: float = 2.0 
var load_timer: float = 0.0
var load_finished: bool = false

func _ready():
	# Check what the SceneChanger saved
	match SceneChanger.transition_type:
		"TO_SCHOOL":
			status_label.text = "Going to School..."
		"TO_DORM":
			status_label.text = "Going Back to Dorm..."
		_:
			status_label.text = "Loading..."
			
	scene_path = SceneChanger.target_scene_path
	print("[LoadingScreen] Ready. Target path from Singleton: ", scene_path)
	
	if scene_path == "":
		print("[LoadingScreen] ERROR: Target path is empty!")
		return

	var request_err = ResourceLoader.load_threaded_request(scene_path)
	print("[LoadingScreen] Threaded request status: ", request_err)
	
	load_timer = 0.0
	load_finished = false

func _process(delta):
	parallax_bg.scroll_offset.x -= 200 * delta
	load_timer += delta
	
	var progress = []
	var status = ResourceLoader.load_threaded_get_status(scene_path, progress)
	
	if status == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		if not progress.is_empty():
			progress_bar.value = progress[0] * 100
			
	elif status == ResourceLoader.THREAD_LOAD_LOADED:
		if not load_finished:
			print("[LoadingScreen] ResourceLoader status: LOADED (100%)")
			load_finished = true
			progress_bar.value = 100
		
	# Final Check Logic
	if load_finished and load_timer >= min_load_time:
		print("[LoadingScreen] Conditions met! Starting final transition...")
		_final_transition()

func _final_transition():
	set_process(false)
	
	# 1. Fade to Black over the parallax road
	anim_player.play("fade_to_black") 
	await anim_player.animation_finished 
	
	# 2. Get the pre-loaded Outside campus
	var packed_scene = ResourceLoader.load_threaded_get(SceneChanger.target_scene_path)
	get_tree().change_scene_to_packed(packed_scene)
	
	# 3. Final Reset
	SceneChanger.is_transitioning = false
		
func _start_game():
	set_process(false)
	
	# Final Fade out before entering the Outside campus
	$AnimationPlayer.play("fade_to_black")
	await $AnimationPlayer.animation_finished
	
	var packed_scene = ResourceLoader.load_threaded_get(SceneChanger.target_scene_path)
	get_tree().change_scene_to_packed(packed_scene)
	
	# CRITICAL: Reset the lock only AFTER the new scene is loaded
	SceneChanger.is_transitioning = false
