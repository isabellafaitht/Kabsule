extends Panel

@onready var texture_rect: TextureRect = $TextureRect
@onready var quantity_label: Label = $QuantityLabel

## This will be set by the parent InventoryPanel
var slot_index: int = -1

func _ready():
	# Stop mouse from being blocked by children
	mouse_filter = MOUSE_FILTER_PASS

# This is called by the InventoryPanel to update visuals
func update_slot(slot_data: Inventory.InventorySlotData):
	if slot_data and slot_data.item != null:
		texture_rect.texture = slot_data.item.texture
		quantity_label.visible = slot_data.item.stackable and slot_data.quantity > 1
		quantity_label.text = str(slot_data.quantity)
	else:
		# Clear the slot
		texture_rect.texture = null
		quantity_label.visible = false
		quantity_label.text = ""


# Detect clicks on this slot
func _gui_input(event: InputEvent):
	if event is InputEventMouseButton and event.is_pressed():
		
		# --- THIS IS THE FIX ---
		# Check if it's a scroll wheel event. If it is, ignore it
		# so it can propagate up to the ScrollContainer.
		if event.button_index == MOUSE_BUTTON_WHEEL_UP or event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			return # Do nothing, let the event pass
		# --- END OF FIX ---

		# It's a regular click, so handle it.
		# Let the global Inventory manager handle the logic
		Inventory.on_slot_clicked(slot_index, event.button_index)
		
		# We've handled this click, so stop it from propagating
		get_viewport().set_input_as_handled()
