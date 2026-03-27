extends Node2D

const DIT_Inside = "res://SCENES/ground_floor_dit/Ground_Floor_DIT.tscn"
const DIET = "res://SCENES/Outside_Scene/outside.tscn"
const DORM = "res://SCENES/DORM/dorm_room.tscn"

@onready var anim = $Arrow/AnimationPlayer
@onready var diet_bounds = $CameraBounds/DIET_Bounds      # The ReferenceRect
@onready var diet_spawn = $"DIET/Entrance-DIET"   # The Marker2D
@onready var dit_spawn = $OUTSIDE1   # The Marker2D
@onready var dit_bounds = $CameraBounds/DIT_Bounds     # The Referen
@onready var black_screen = $HUDs/TransitionLayer/BlackScreen

func diet_transition(player):
	player.set_physics_process(false)
	var tween = create_tween()
	
	# Force visibility ON just in case it was hidden
	black_screen.visible = true 
	# Tween Alpha to 1.0 (Solid Black)
	tween.tween_property(black_screen, "modulate:a", 1.0, 0.5)
	
	tween.tween_callback(func():
		player.global_position = diet_spawn.global_position
		var cam = player.get_node("Camera2D")
		if cam: cam.change_bounds(diet_bounds)
	)
	tween.tween_interval(0.2)
	# Tween Alpha to 0.0 (Transparent)
	tween.tween_property(black_screen, "modulate:a", 0.0, 0.5)
	
	tween.tween_callback(func():
		player.set_physics_process(true)
	)
	
func dit_transition(player):
	player.set_physics_process(false)
	var tween = create_tween()
	
	# Force visibility ON just in case it was hidden
	black_screen.visible = true 
	# Tween Alpha to 1.0 (Solid Black)
	tween.tween_property(black_screen, "modulate:a", 1.0, 0.5)
	
	tween.tween_callback(func():
		player.global_position = dit_spawn.global_position
		var cam = player.get_node("Camera2D")
		if cam: cam.change_bounds(dit_bounds)
	)
	tween.tween_interval(0.2)
	# Tween Alpha to 0.0 (Transparent)
	tween.tween_property(black_screen, "modulate:a", 0.0, 0.5)
	
	tween.tween_callback(func():
		player.set_physics_process(true)
	)

	
func _ready() -> void:
	anim.play("arrow")
	set_process(false)
	set_physics_process(false)
	await get_tree().create_timer(0.1).timeout
	if black_screen:
		black_screen.visible = true
		black_screen.modulate.a = 0.0

func _on_to_ground_floor_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		SceneChanger.change_scene_to_file(DIT_Inside, "DIT_Inside")

func _on_to_diet_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
			diet_transition(body)

func _on_to_dorm_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		SceneChanger.change_scene_to_file(DORM, "Dorm-Entrance")
		
func _on_back_area_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
			dit_transition(body)
