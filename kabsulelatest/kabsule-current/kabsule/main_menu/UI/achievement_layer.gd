extends CanvasLayer

# --- NODES ---
@onready var box = $PopUpBox
@onready var label = $PopUpBox/TitleLabel
@onready var icon_rect = $PopUpBox/IconTexture# Uncomment if you have an icon

# --- CONFIG ---
@export var display_time: float = 3.0
@export var slide_duration: float = 0.6
@export var padding: float = 20.0 # Distance from left edge

var box_width: float
var visible_x: float
var hidden_x: float

func _ready():
	# 1. Get Box Width
	# Ensure the Control node has a defined size in the editor!
	box_width = box.size.x
	
	# 2. Calculate Positions for LEFT side
	
	# Hidden: Negative width puts it completely off the left side
	hidden_x = -box_width 
	
	# Visible: Just the padding amount (e.g., 20px from left)
	visible_x = padding
	
	# 3. Set Initial State
	box.position.x = hidden_x
	box.visible = false

func show_achievement(text_content: String, icon_texture: Texture2D = null):
	# Update Text
	label.text = text_content
	box.visible = true
	
	if icon_texture:
		# Use the texture passed in the function call
		icon_rect.texture = icon_texture
	
	# --- ANIMATION CHAIN ---
	var tween = create_tween()
	
	# 1. Slide IN (Left -> Right)
	# Moves from negative x to positive x
	tween.tween_property(box, "position:x", visible_x, slide_duration)\
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	
	# 2. WAIT
	tween.tween_interval(display_time)
	
	# 3. Slide OUT (Right -> Left)
	# Moves back to negative x
	tween.tween_property(box, "position:x", hidden_x, slide_duration)\
		.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	
	# 4. Cleanup
	tween.finished.connect(func(): box.visible = false)
