extends Area2D

@export var speed: int = 400

func _physics_process(delta):
	# Move forward in the direction the arrow is facing
	var direction = Vector2.RIGHT.rotated(rotation)
	position += direction * speed * delta

func _on_body_entered(body):
	print("Arrow touched: " + body.name)
	
	# 1. IF WE HIT THE PLAYER -> DO NOTHING (Don't destroy arrow!)
	if body.name == "Soldier" or body.is_in_group("player"):
		return 

	# 2. IF WE HIT AN ENEMY -> DAMAGE AND DESTROY
	if body.has_method("take_damage"):
		body.take_damage()
		queue_free() # Only destroy if we hit a valid target!

func _on_visible_on_screen_notifier_2d_screen_exited():
	queue_free() # Clean up arrows that leave the screen
