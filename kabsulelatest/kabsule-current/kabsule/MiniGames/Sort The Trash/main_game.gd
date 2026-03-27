extends Node2D

@export var trash_scene: PackedScene 

# We categorize textures into specific arrays
@export var recycle_items: Array[Texture2D]
@export var compost_items: Array[Texture2D]
@export var landfill_items: Array[Texture2D]
@export var hazardous_items: Array[Texture2D]

var score = 0
var target_score = 15
var game_active = true

@onready var score_label = $CanvasLayer/Score
@onready var time_label = $CanvasLayer/Time
@onready var spawn_area = $SpawnArea
@onready var msg_label = $CanvasLayer/GameOverMessage # Ensure this Label exists in your scene

func _ready():
	$SpawnTimer.timeout.connect(spawn_trash)
	$GameTimer.timeout.connect(_on_game_end)
	
	msg_label.visible = false # Hide message at start
	update_ui()
	spawn_trash() 

func _process(_delta):
	if game_active:
		time_label.text = "Time: " + str(int($GameTimer.time_left))

func spawn_trash():
	if not game_active: return

	var new_trash = trash_scene.instantiate()
	add_child(new_trash)
	
	# 1. Pick a random category (0 to 3)
	var type_id = randi() % 4
	new_trash.type = type_id
	
	# 2. Pick a random texture based on that category
	var chosen_texture = null
	
	match type_id:
		0: # Recycle
			if recycle_items.size() > 0: chosen_texture = recycle_items.pick_random()
		1: # Compost
			if compost_items.size() > 0: chosen_texture = compost_items.pick_random()
		2: # Landfill
			if landfill_items.size() > 0: chosen_texture = landfill_items.pick_random()
		3: # Hazardous
			if hazardous_items.size() > 0: chosen_texture = hazardous_items.pick_random()

	# 3. Apply the texture
	if chosen_texture:
		new_trash.get_node("Sprite2D").texture = chosen_texture
	
	# 4. Set Position 
	var rect = $SpawnArea.get_global_rect()
	new_trash.global_position = Vector2(
		randf_range(rect.position.x, rect.end.x),
		randf_range(rect.position.y, rect.end.y)
	)

func handle_score(is_correct: bool):
	if not game_active: return
	
	if is_correct:
		score += 1
	
	update_ui()
	check_win()

func update_ui():
	score_label.text = "Sorted: %d / %d" % [score, target_score]

func check_win():
	if score >= target_score:
		game_over(true)

func _on_game_end():
	# This runs when the 30s timer runs out
	game_over(false)

# --- MODIFIED GAME OVER LOGIC ---
func game_over(win: bool):
	game_active = false
	$SpawnTimer.stop()
	$GameTimer.stop() # Stop the main timer too
	
	msg_label.visible = true
	
	if win:
		msg_label.text = "YOU WIN!\nClean Planet!"
		msg_label.modulate = Color.GREEN
		SceneChanger.change_scene_to_file("res://SCENES/DIET_DCEE_CEIT/DIET-BUILDING/ground_floor_diet/LAB01.tscn", "Lecture_SpawnPoint")
		
	else:
		# --- MISSION FAILED SEQUENCE ---
		msg_label.text = "MISSION FAILED"
		msg_label.modulate = Color.RED
		
		# Wait 1.5 seconds so player reads "Mission Failed"
		await get_tree().create_timer(1.5).timeout
		if not is_inside_tree(): return # Safety check
		
		# Countdown 3... 2... 1...
		var countdown = 3
		while countdown > 0:
			msg_label.text = "MISSION FAILED\nRestarting in " + str(countdown) + "..."
			await get_tree().create_timer(1.0).timeout
			if not is_inside_tree(): return # Safety check
			countdown -= 1
			
		msg_label.text = "RESTARTING..."
		await get_tree().create_timer(0.5).timeout
		if not is_inside_tree(): return # Safety check
		
		# Reload the scene to try again
		get_tree().reload_current_scene()
