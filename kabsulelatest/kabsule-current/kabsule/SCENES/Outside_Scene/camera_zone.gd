# Attach this script to your CameraZone (Area2D) node
extends Area2D

# Ensure these variables are correctly referenced or fetched
@export var camera_node_path: NodePath
@onready var camera: Camera2D = get_node(camera_node_path)
@onready var collision_shape: CollisionShape2D = $CollisionShape2D

func _on_body_entered(body: Node2D):
	# 1. Basic checks
	if not body.is_in_group("player") or not camera or not collision_shape: 
		return
		
	# --- CRITICAL BOUNDS CALCULATION (Alternative Method) ---
	
	# 2. Get the Rect2 (size) defined by the CollisionShape in its local space.
	var local_shape_rect: Rect2 = collision_shape.shape.get_rect()
	
	# 3. Calculate the shape's Global Transform by compounding the Area2D's transform 
	#    and the CollisionShape2D's local transform (which handles any local offset).
	var shape_global_transform: Transform2D = global_transform * collision_shape.transform
	
	# 4. Use the combined global transform to create the final Global Bounding Box.
	var global_bounds_rect: Rect2 = shape_global_transform * local_shape_rect
	
	# --- VIEWPORT OFFSET CALCULATION ---

	var viewport_size: Vector2 = get_viewport_rect().size
	var zoom: Vector2 = camera.get_zoom()
	var half_viewport: Vector2 = (viewport_size / zoom) / 2.0
	
	# --- DEBUGGING OUTPUT (Highly Recommended) ---
	print("MAX X WORLD EDGE: ", global_bounds_rect.end.x)
	print("1. Collision Rect (Global): ", global_bounds_rect)
	print("2. Half Viewport Offset: ", half_viewport)
	
	# --- APPLYING LIMITS ---
	
	# Limit Left (Min X + Offset X)
	camera.limit_left = int(global_bounds_rect.position.x + half_viewport.x)
	
	# Limit Top (Min Y + Offset Y)
	camera.limit_top = int(global_bounds_rect.position.y + half_viewport.y)
	
	# Limit Right (Max X - Offset X)
	camera.limit_right = int(global_bounds_rect.end.x - half_viewport.x)
	
	# Limit Bottom (Max Y - Offset Y)
	camera.limit_bottom = int(global_bounds_rect.end.y - half_viewport.y)
	
	print("3. Calculated Limit Right: ", camera.limit_right)
