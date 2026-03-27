extends Area2D

signal trash_dropped(trash_instance, success)

# Enums help prevent typo errors in strings
enum TrashType { RECYCLE, COMPOST, LANDFILL, HAZARDOUS }

@export var type: TrashType
var is_dragging: bool = false
var original_position: Vector2

func _ready():
	# Keep your existing mouse connection code
	mouse_entered.connect(func(): if not is_dragging: scale = Vector2(1.1, 1.1))
	mouse_exited.connect(func(): if not is_dragging: scale = Vector2(1.0, 1.0))

	# --- NEW BOUNCE ANIMATION ---
	scale = Vector2.ZERO # Start invisible (size 0)
	
	var tween = create_tween()
	# Scale up to 1.2 (Overshoot) in 0.3 seconds
	tween.tween_property(self, "scale", Vector2(1.2, 1.2), 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	# Scale back down to 1.0 (Normal) in 0.1 seconds
	tween.tween_property(self, "scale", Vector2(1.0, 1.0), 0.1)

func _on_input_event(_viewport, event, _shape_idx):
	if event.is_action_pressed("click"):
		is_dragging = true
		original_position = global_position
		z_index = 10 # Bring to front while dragging

func _input(event):
	if event.is_action_released("click") and is_dragging:
		is_dragging = false
		z_index = 0
		# The Bin will handle the logic if we are over it. 
		# If we aren't over a bin, we snap back.
		await get_tree().create_timer(0.1).timeout
		if global_position != Vector2(-1000, -1000): # Hacky check if handled
			return_to_spawn()

func _process(_delta):
	if is_dragging:
		global_position = get_global_mouse_position()

func return_to_spawn():
	# Tween back to original spot if dropped on nothing
	var tween = create_tween()
	tween.tween_property(self, "global_position", original_position, 0.2)

func destroy():
	queue_free()
