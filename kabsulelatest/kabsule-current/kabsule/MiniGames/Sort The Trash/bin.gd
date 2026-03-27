extends Area2D

enum TrashType { RECYCLE, COMPOST, LANDFILL, HAZARDOUS }
@export var bin_type: TrashType
@export var bin_texture: Texture2D 

@onready var sprite = $Sprite2D
var original_scale: Vector2

func _ready():
	# 1. Assign texture if you used the Export Variable method
	if bin_texture:
		sprite.texture = bin_texture
	
	# 2. Connect signals
	area_entered.connect(_on_area_entered)
	area_exited.connect(_on_area_exited)
	
	# 3. SAVE the original size. This is crucial for the bounce!
	# If you resized it to (3, 3) in the editor, this remembers that.
	original_scale = scale

func _on_area_entered(area):
	if area.is_in_group("trash") and area.is_dragging:
		# HOVER EFFECT: Bounce up (Scale x 1.2)
		# No color change here, so the player doesn't know if it's right yet.
		var tween = create_tween()
		tween.tween_property(self, "scale", original_scale * 1.05, 0.1).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _on_area_exited(area):
	if area.is_in_group("trash"):
		# RESET EFFECT: Return to original size
		var tween = create_tween()
		tween.tween_property(self, "scale", original_scale, 0.1)

func _input(event):
	# Detect when mouse is released
	if event.is_action_released("click"):
		var overlapping = get_overlapping_areas()
		for area in overlapping:
			if area.is_in_group("trash"):
				process_trash(area)

func process_trash(trash_item):
	var is_correct = (trash_item.type == bin_type)
	
	# 1. Snap bin back to normal size instantly
	scale = original_scale
	
	# 2. COLOR FEEDBACK (Only happens on drop now)
	var color_tween = create_tween()
	if is_correct:
		# Flash GREEN, then fade back to normal WHITE
		modulate = Color(0, 1, 0) # Instant Green
		color_tween.tween_property(self, "modulate", Color(1, 1, 1), 0.5) 
	else:
		# Flash RED, then fade back to normal WHITE
		modulate = Color(1, 0, 0) # Instant Red
		color_tween.tween_property(self, "modulate", Color(1, 1, 1), 0.5)

	# 3. Update Score
	# Using "owner" is safer than get_root if Bin is a child of MainGame
	var main_game = owner 
	if main_game and main_game.has_method("handle_score"):
		main_game.handle_score(is_correct)
	
	# 4. Delete the trash
	trash_item.destroy()
