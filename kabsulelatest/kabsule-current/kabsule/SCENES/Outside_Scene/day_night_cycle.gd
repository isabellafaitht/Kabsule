extends CanvasModulate

# --- Configuration ---
# A gradient that defines the color of the light throughout the day
@export var day_night_gradient: Gradient

func _process(delta: float) -> void:
	# 1. Get the current time from your Global GameManager
	var current_mins = GameManager.current_total_minutes
	
	# 2. Get the Start and End times (in minutes)
	var start_mins = GameManager.start_hour * 60
	var end_mins = GameManager.end_hour * 60
	
	# 3. Calculate "Progress" (0.0 = Start of Day, 1.0 = End of Day)
	# We map the current time to a value between 0 and 1
	var day_progress = remap(current_mins, start_mins, end_mins, 0.0, 1.0)
	
	# 4. Sample the color from the Gradient based on progress
	# If progress is 0.5 (Noon), it picks the middle color.
	# If progress is 1.0 (8 PM), it picks the end color.
	self.color = day_night_gradient.sample(day_progress)
