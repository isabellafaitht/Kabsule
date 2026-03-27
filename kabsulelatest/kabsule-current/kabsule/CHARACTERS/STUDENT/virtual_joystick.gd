extends Control

@onready var tip = $Tip
@onready var base = $Base

var max_distance = 50 
var input_vector = Vector2.ZERO
var touch_index = -1 # Tracks the specific finger ID

func _input(event):
	if event is InputEventScreenTouch:
		if event.pressed and touch_index == -1:
			# Check if the touch started within the base area
			if event.position.distance_to(base.global_position) < max_distance * 1.5:
				touch_index = event.index
		elif not event.pressed and event.index == touch_index:
			_reset_joystick()

	if event is InputEventScreenDrag and event.index == touch_index:
		_update_joystick(event.position)

func _update_joystick(touch_pos):
	var center = base.global_position
	var direction = touch_pos - center
	
	# Smoothing: Use move_toward or lerp to prevent 'snapping'
	if direction.length() > max_distance:
		direction = direction.normalized() * max_distance
	
	# Update position with slight smoothing for a more premium feel
	tip.global_position = center + direction
	input_vector = direction / max_distance

func _reset_joystick():
	touch_index = -1
	input_vector = Vector2.ZERO
	# Smoothly return the tip to center
	var tween = create_tween()
	tween.tween_property(tip, "global_position", base.global_position, 0.1).set_trans(Tween.TRANS_SINE)
