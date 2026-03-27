extends CharacterBody2D

@onready var anim = $AnimatedSprite2D

@export var speed: int = 100
@export var attack_range: float = 35.0 # The "certain distance" to trigger attack

var player: Node2D = null
var is_attacking: bool = false

func _ready():
	# Find the player node automatically at the start
	player = get_tree().get_first_node_in_group("player")

func _physics_process(_delta):
	# 1. Safety Check: If player died (is null), stop everything
	if player == null:
		velocity = Vector2.ZERO
		return

	# 2. Attack State Lock: If currently animating an attack, don't move or change logic
	if is_attacking:
		return

	# 3. Distance Check
	var dist = global_position.distance_to(player.global_position)

	if dist <= attack_range:
		start_attack()
	else:
		chase_player()

func chase_player():
	# Calculate direction to player
	var direction = (player.global_position - global_position).normalized()
	velocity = direction * speed
	move_and_slide()

	# Handle Facing Direction (based on movement)
	if velocity.x < 0:
		anim.flip_h = true  # Moving Left -> Flip Sprite
	elif velocity.x > 0:
		anim.flip_h = false # Moving Right -> Normal Sprite
	
	anim.play("walk_side")
	
func take_damage():
	queue_free() # Immediately removes the enemy from the game
	
func start_attack():
	is_attacking = true
	velocity = Vector2.ZERO # Stop moving completely
	
	# Handle Facing Direction (Force face the player)
	if player.global_position.x < global_position.x:
		anim.flip_h = true # Player is to the Left
	else:
		anim.flip_h = false # Player is to the Right

	# Play the attack animation
	anim.play("attack_side")
	
	if player:
		print("Enemy attacking player!") # DEBUG
		player.take_damage()
	
	# Deal Damage
	# Note: We check if player is still valid before hurting
	if player and player.has_method("take_damage"):
		player.take_damage()
	
	# Wait for the animation to finish before moving again
	await anim.animation_finished
	
	# Add a tiny cooldown (optional) so they don't attack instantly again
	await get_tree().create_timer(0.5).timeout
	
	is_attacking = false
