extends CanvasLayer

@onready var held_item_texture: TextureRect = $HeldItemTexture
@onready var inventory_panel: PanelContainer = $InventoryPanel

# We track if it is open or closed ourselves now
var is_open: bool = false
# We will store the original "visible" position here
var default_position: Vector2

func _ready():
	# 1. IMMEDIATE FIX: Hide the panel instantly.
	# This ensures that during the "await" frame, the player sees nothing.
	inventory_panel.visible = false 
	
	Inventory.held_item_changed.connect(on_held_item_changed)
	on_held_item_changed()
	
	# 2. Now we wait for the layout to calculate size
	await get_tree().process_frame
	
	# 3. Save the "Open" position (Where it is in the editor)
	default_position = inventory_panel.position
	
	# 4. Move the panel to the "Closed" position (Off-screen)
	inventory_panel.position.x = -inventory_panel.size.x
	
	# 5. NOW we turn visibility back on.
	# Since it is now positioned off-screen, the player won't see it pop in.
	inventory_panel.visible = true

func toggle_inventory():
	# Create a tween for smooth animation
	var tween = create_tween().set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
	
	if is_open:
		# SLIDE OUT (Close)
		# Animate x position to negative width (off-screen left)
		tween.tween_property(inventory_panel, "position:x", -inventory_panel.size.x, 0.3)
	else:
		# SLIDE IN (Open)
		# Animate x position back to the default position
		tween.tween_property(inventory_panel, "position:x", default_position.x, 0.3)
	
	# Flip the state
	is_open = !is_open


# Update the "held item" texture that follows the mouse
func on_held_item_changed():
	var held_item = Inventory.held_item
	if held_item:
		held_item_texture.texture = held_item.item.texture
		held_item_texture.visible = true
	else:
		held_item_texture.visible = false


# Make the held_item texture follow the mouse
func _process(delta):
	if held_item_texture.visible:
		held_item_texture.global_position = get_viewport().get_mouse_position()


# Listen for the toggle button
func _unhandled_input(event: InputEvent):
	if event.is_action_pressed("toggle_inventory"): 
		toggle_inventory()
