extends Camera2D

# SETTINGS
@export var shake_strength: float = 0.5  # Keep this low (1.0 to 3.0) so it's not annoying
var is_burning_out: bool = false
@export var bounds_node: ReferenceRect

func _ready():
	# Connect to the generic change signal from GameManager
	GameManager.stress_changed.connect(_on_stress_changed)
	
	# Check immediately when scene loads (in case player enters room while already stressed)
	_check_stress_level(GameManager.current_stress)
	
	if bounds_node:
		setup_camera_limits()

func _on_stress_changed(new_value):
	_check_stress_level(new_value)

func _check_stress_level(value):
	# If stress is at max (5 or more), start shaking
	if value >= GameManager.max_stress:
		is_burning_out = true
	else:
		# Stop shaking and reset camera to center
		is_burning_out = false
		offset = Vector2.ZERO

func _process(_delta):
	if is_burning_out:
		# Apply constant jitter every frame
		offset = Vector2(
			randf_range(-shake_strength, shake_strength),
			randf_range(-shake_strength, shake_strength)
		)
		
# --- CALL THIS WHEN TELEPORTING ---
func change_bounds(new_bounds: ReferenceRect):
	# 1. Update the variable
	bounds_node = new_bounds
	
	# 2. Re-calculate the limits
	setup_camera_limits()
	
	# 3. CRITICAL: Snap camera instantly so it doesn't "slide" across the map
	reset_smoothing()
func setup_camera_limits():
	# 1. Get the GLOBAL position and size of the box
	# Using global_position ensures it works even if nodes are nested
	var top_left = bounds_node.global_position
	var size = bounds_node.get_rect().size
	var bottom_right = top_left + size
	
	# 2. Lock the camera walls to those coordinates
	limit_left = int(top_left.x)
	limit_top = int(top_left.y)
	limit_right = int(bottom_right.x)
	limit_bottom = int(bottom_right.y)
	
	print("Camera limits set to: ", limit_left, ",", limit_top, ",", limit_right, ",", limit_bottom)
