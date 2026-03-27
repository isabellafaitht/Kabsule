extends PanelContainer

@onready var grid_container: GridContainer = $MarginContainer/ScrollContainer/GridContainer

## We'll pack our slot scene to instance it
const InventorySlotScene = preload("res://SCENES/Inventory/InventorySlot.tscn")

func _ready():
	# Connect to the global inventory's signal
	Inventory.inventory_changed.connect(redraw_inventory)
	
	# Create all the slot UIs
	for i in Inventory.INVENTORY_SIZE:
		var slot = InventorySlotScene.instantiate()
		slot.slot_index = i # Tell the slot its ID
		grid_container.add_child(slot)
		
	# Do an initial draw
	redraw_inventory()


# This function updates all slots
func redraw_inventory():
	for i in grid_container.get_child_count():
		var slot_ui = grid_container.get_child(i)
		var slot_data = Inventory.slots[i]
		slot_ui.update_slot(slot_data)
