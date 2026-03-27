extends CharacterBody2D

signal health_changed(current_hearts)
signal player_died

@onready var anim = $AnimatedSprite2D 
@onready var shoot_timer = $ShootTimer

@export var speed: int = 150
@export var max_hearts: int = 3
@export var fire_rate: float = 0.4
@export var projectile_scene: PackedScene

var current_hearts: int
var can_shoot: bool = true
var is_invincible: bool = false
var is_attacking: bool = false

func _ready():
	current_hearts = max_hearts
	
	# 1. ALLOW SHOOTING AGAIN
	$ShootTimer.timeout.connect(func(): can_shoot = true)
	
	# 2. TURN OFF INVINCIBILITY (This is the missing link!)
	$InvicibilityTimer.timeout.connect(func(): is_invincible = false)
	
	# Play default animation
	anim.play("idle_side")

func _physics_process(_delta):
	# 1. MOVEMENT (Always allow movement, even when shooting)
	var direction = Input.get_vector("left", "right", "up", "down")
	velocity = direction * speed
	move_and_slide()

	# 2. FLIP LOGIC (Based on movement direction)
	# Only update facing direction if we are moving
	if velocity.x < 0: 
		anim.flip_h = true
	elif velocity.x > 0:
		anim.flip_h = false

	# 3. ANIMATION LOGIC
	# Only play Walk/Idle animations if we are NOT currently shooting.
	# This prevents the Walk animation from cutting off the Shoot animation.
	if not is_attacking:
		if velocity.length() > 0:
			anim.play("walk_side")
		else:
			anim.play("idle_side")

	# 4. SHOOTING INPUT
	if Input.is_action_pressed("shoot") and can_shoot:
		shoot()

func shoot():
	can_shoot = false
	is_attacking = true
	shoot_timer.start(fire_rate)
	
	# Play shoot animation
	anim.play("shoot_side")
	
	# Spawn Arrow
	var arrow = projectile_scene.instantiate()
	get_parent().add_child(arrow)
	arrow.global_position = global_position
	arrow.look_at(get_global_mouse_position()) 
	
	# Wait for animation to finish
	await anim.animation_finished
	
	# Unlock animations so we can walk/idle again
	is_attacking = false
	
	# Force face the mouse when shooting
	if get_global_mouse_position().x < global_position.x:
		anim.flip_h = true
	else:
		anim.flip_h = false

# Add this inside player_soldier.gd
func take_damage():
	if is_invincible: return
	
	current_hearts -= 1
	health_changed.emit(current_hearts) # Update UI
	
	if current_hearts <= 0:
		player_died.emit()
		# optional: queue_free() or show game over screen
	else:
		is_invincible = true
		$InvicibilityTimer.start(1.0)
		modulate = Color(1, 0, 0) # Flash red
		await get_tree().create_timer(0.1).timeout
		modulate = Color(1, 1, 1) # Back to normald
