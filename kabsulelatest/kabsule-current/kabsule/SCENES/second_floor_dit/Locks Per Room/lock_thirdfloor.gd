extends StaticBody2D

func _ready():
	# Check the global variable as soon as the scene loads
	if Global.is_disposal_completed:
		queue_free() # Deletes the barrier entirely
