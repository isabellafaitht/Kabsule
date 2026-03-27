extends Node2D

@export var enemy_scene: PackedScene
@export var return_scene_path: String = "res://SCENES/second_floor_dit/CCL203.tscn" 

@onready var game_timer = $GameTimer
@onready var spawn_timer = $SpawnTimer
@onready var timer_label = $CanvasLayer/TimerLabel
@onready var heart_container = $CanvasLayer/HBoxContainer

var max_hearts: int = 0
var current_hearts: int = 0

func _ready():
	randomize()
	max_hearts = heart_container.get_children().size()
	current_hearts = max_hearts
	
	game_timer.start()
	spawn_timer.start()
	
	$Soldier.health_changed.connect(_on_health_changed)
	$Soldier.player_died.connect(_on_game_over)
	game_timer.timeout.connect(_on_game_win)
	spawn_timer.timeout.connect(_spawn_enemy)

func _process(_delta):
	if not get_tree().paused:
		var time_left = int(game_timer.time_left)
		timer_label.text = "Survive: " + str(time_left)

func _spawn_enemy():
	var enemy = enemy_scene.instantiate()
	var spawn_pos = Vector2.ZERO
	match randi() % 4:
		0: spawn_pos = Vector2(randf_range(0, 1152), -50)
		1: spawn_pos = Vector2(randf_range(0, 1152), 648 + 50)
		2: spawn_pos = Vector2(-50, randf_range(0, 648))
		3: spawn_pos = Vector2(1152 + 50, randf_range(0, 648))
	enemy.global_position = spawn_pos
	add_child(enemy)

func _on_health_changed(hearts):
	current_hearts = hearts
	var hearts_ui = heart_container.get_children()
	for i in range(hearts_ui.size()):
		hearts_ui[i].visible = i < hearts

func _on_game_over():
	# Only runs if health hits 0
	start_restart_sequence("GAME OVER")

func _on_game_win():
	# If this function runs, the timer finished. 
	# We assume the player is alive because _on_game_over didn't trigger.
	
	# 1. Stop everything
	spawn_timer.stop()
	get_tree().paused = true 
	$Soldier.is_invincible = true
	
	# 2. Success Sequence
	timer_label.text = "Mission success!\nTransporting you back..."
	
	# 3. Wait 3 seconds
	await get_tree().create_timer(3.0).timeout
	
	if not is_inside_tree(): return
	
	# 4. Finish
	Global.is_defender_completed = true
	get_tree().paused = false
	
	# 5. Switch Scene
	SceneChanger.change_scene_to_file(return_scene_path, "Spawn_AfterMiniGame")
	
	# --- FIX: The "Failed" lines were deleted here ---
	# The function now ends naturally.

func start_restart_sequence(reason_text: String):
	spawn_timer.stop()
	get_tree().paused = true 
	timer_label.text = reason_text
	
	await get_tree().create_timer(1.5).timeout 
	if not is_inside_tree(): return 
	
	var countdown = 3
	while countdown > 0:
		timer_label.text = str(countdown) + "..."
		await get_tree().create_timer(1.0).timeout 
		if not is_inside_tree(): return 
		countdown -= 1
	
	timer_label.text = "START!"
	await get_tree().create_timer(0.5).timeout
	
	if not is_inside_tree(): return
	
	get_tree().paused = false
	get_tree().reload_current_scene()
