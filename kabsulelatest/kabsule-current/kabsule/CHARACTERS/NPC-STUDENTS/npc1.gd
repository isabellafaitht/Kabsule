extends CharacterBody2D

@export var move_speed : float = 30.0
@export var wander_time : float = 1.5

# Reference your specific nodes
@onready var anim_sprite = $AnimatedSprite2D
@onready var timer = $Timer
@onready var chat_anim = $ChatBubbleZone/ChatBubble
@onready var happy_icon = $ChatBubbleZone/Sprite2D

var current_state = IDLE
var dir = Vector2.DOWN # Default facing direction
var is_chatting = false
var bob_tween: Tween
var default_happy_y: float

enum {
	IDLE,
	MOVE
}

func _ready():
	randomize()
	# Setup Timer
	timer.wait_time = wander_time
	timer.timeout.connect(_on_timer_timeout)
	timer.start()
	
	# Setup Visuals
	chat_anim.visible = false
	happy_icon.visible = false
	
	default_happy_y = happy_icon.position.y

func _physics_process(_delta):
	# 1. PRIORITY: If chatting, freeze completely
	if is_chatting:
		velocity = Vector2.ZERO
		anim_sprite.stop()
		return 

	# 2. State Machine for Movement
	match current_state:
		IDLE:
			velocity = Vector2.ZERO
			anim_sprite.play("idle") # Or "idle_down" if you have specific ones
		
		MOVE:
			velocity = dir * move_speed
			_update_walk_animation()
			
			# Move and Handle Collision
			move_and_slide()
			
			# Stop if we hit a wall/player
			if get_slide_collision_count() > 0:
				current_state = IDLE
				timer.start(wander_time) # Reset timer to think again

func _update_walk_animation():
	if dir == Vector2.RIGHT:
		anim_sprite.play("right")
	elif dir == Vector2.LEFT:
		anim_sprite.play("left")
	elif dir == Vector2.UP:
		anim_sprite.play("up")
	elif dir == Vector2.DOWN:
		anim_sprite.play("down")

func _on_timer_timeout():
	# This function acts as the "Brain" deciding what to do next
	
	# If we were IDLE, maybe start moving?
	if current_state == IDLE:
		# Pick a random direction (Right, Left, Up, Down)
		dir = [Vector2.RIGHT, Vector2.LEFT, Vector2.UP, Vector2.DOWN].pick_random()
		current_state = MOVE
	
	# If we were MOVING, stop and rest
	elif current_state == MOVE:
		current_state = IDLE
	
	# Randomize how long we stay in this new state (between 1 and 2 seconds)
	timer.start(randf_range(1.0, 2.0))

func start_bobbing():
	# 1. Clear any old tweens to prevent conflicts
	if bob_tween:
		bob_tween.kill()
	
	# 2. Reset position just in case
	happy_icon.position.y = default_happy_y
	
	# 3. Create a new Tween
	bob_tween = create_tween()
	bob_tween.set_loops() # Make it repeat forever
	
	# 4. Animate UP by 4 pixels over 0.6 seconds
	# TRANS_SINE makes it look smooth (like floating) rather than robotic
	bob_tween.tween_property(happy_icon, "position:y", default_happy_y - 2, 0.6).set_trans(Tween.TRANS_SINE)
	
	# 5. Animate back DOWN to default
	bob_tween.tween_property(happy_icon, "position:y", default_happy_y, 0.6).set_trans(Tween.TRANS_SINE)
# --- Chat Zone Logic ---

func _on_chat_bubble_zone_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		is_chatting = true
		velocity = Vector2.ZERO # Force stop immediately
		
		chat_anim.visible = true
		chat_anim.play("chat_open")
		await chat_anim.animation_finished
		happy_icon.visible = true
		start_bobbing()

func _on_chat_bubble_zone_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		if bob_tween:
			bob_tween.kill()
		happy_icon.visible = false
		chat_anim.play("chat_close")
		await chat_anim.animation_finished
		chat_anim.visible = false
		
		# Allow movement again
		is_chatting = false
