extends Camera2D

# How many pixels the camera will move up and down
@export var shake_amplitude: float = 2.0
# How fast the camera oscillates.
@export var shake_frequency: float = 70.0

# This timer still controls the duration
var shake_timer: float = 0.0

# --- No _ready() function is needed since we aren't using Noise ---

# Call this from other scripts to start the shake
func start_shake(duration: float):
	shake_timer = duration

func _process(delta):
	# Check if the timer is running
	if shake_timer > 0.0:
		# Count down the timer
		shake_timer -= delta
		
		# --- NEW SHAKE LOGIC ---
		
		# 1. Get a continuous, increasing time value
		var time = Time.get_ticks_msec() / 1000.0
		
		# 2. Use sin() to create a smooth wave between -1.0 and 1.0
		# We multiply 'time' by our 'shake_frequency' to speed it up.
		var sine_wave = sin(time * shake_frequency)
		
		# 3. Apply the wave to our 'shake_amplitude'
		var y_offset = sine_wave * shake_amplitude
		
		# 4. Apply to the camera offset
		offset.x = 0 # Force horizontal to zero
		
		# 5. THIS IS THE GBA SECRET:
		# Round the offset to the nearest whole number (pixel).
		# This creates the "snappy" retro feel instead of a smooth float.
		offset.y = round(y_offset)
		
		# --- END OF NEW LOGIC ---
		
	else:
		# When the timer hits 0, stop shaking and reset.
		shake_timer = 0.0
		# We can just set to ZERO directly since the stop will be instant
		offset = Vector2.ZERO
