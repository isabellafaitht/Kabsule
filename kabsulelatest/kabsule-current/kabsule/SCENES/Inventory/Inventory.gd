extends Node

## Signal emitted when the inventory changes
signal inventory_changed
## Signal emitted when the held item changes
signal held_item_changed

## The number of inventory slots
const INVENTORY_SIZE = 12

## This array holds our inventory data
## Each element will be an InventorySlotData object
var slots: Array = []

## This holds the item stack currently on the mouse cursor
var held_item: InventorySlotData = null:
	set(value):
		held_item = value
		held_item_changed.emit()


## A custom class to hold data for a single slot
class InventorySlotData:
	var item: ItemResource
	var quantity: int
	
	func _init(p_item: ItemResource = null, p_quantity: int = 0):
		item = p_item
		quantity = p_quantity
		
	## Can this slot accept the item being added?
	func can_accept(item_to_add: ItemResource) -> bool:
		return item == null or (item.item_name == item_to_add.item_name and item.stackable)
		
	## How much space is left in this stack?
	func space_left() -> int:
		if item and item.stackable:
			return item.max_stack_size - quantity
		elif item:
			return 0 # Not stackable and full
		else:
			return 999 # Empty slot


func _ready():
	# Initialize all our empty slots
	for i in INVENTORY_SIZE:
		slots.append(InventorySlotData.new())


## Tries to add an item to the inventory
func add_item(item_to_add: ItemResource, quantity_to_add: int = 1) -> bool:
	var quantity_left = quantity_to_add
	
	# First, try to stack with existing items
	for slot in slots:
		if quantity_left <= 0: break
		if slot.item and slot.item.item_name == item_to_add.item_name and slot.item.stackable:
			var can_add = min(quantity_left, slot.space_left())
			if can_add > 0:
				slot.quantity += can_add
				quantity_left -= can_add
				
	# Next, fill empty slots
	if quantity_left > 0:
		for slot in slots:
			if quantity_left <= 0: break
			if slot.item == null:
				slot.item = item_to_add
				var can_add = min(quantity_left, item_to_add.max_stack_size)
				slot.quantity = can_add
				quantity_left -= can_add

	inventory_changed.emit()
	
	# Return true if we added everything, false if inventory was full
	return quantity_left <= 0


## This is called by the UI when a slot is clicked
func on_slot_clicked(slot_index: int, button: int):
	var clicked_slot = slots[slot_index]
	
	if button == MOUSE_BUTTON_LEFT:
		# --- LEFT CLICK ---
		if held_item == null:
			# Pick up item from slot
			if clicked_slot.item != null:
				held_item = clicked_slot
				slots[slot_index] = InventorySlotData.new() # Empty the slot
		else:
			# Place held_item into slot
			if clicked_slot.can_accept(held_item.item):
				if clicked_slot.item == null:
					# Place directly into empty slot
					slots[slot_index] = held_item
					held_item = null
				else:
					# Stack with existing
					var can_add = min(held_item.quantity, clicked_slot.space_left())
					clicked_slot.quantity += can_add
					held_item.quantity -= can_add
					if held_item.quantity <= 0:
						held_item = null
			else:
				# Swap
				var temp_slot_data = clicked_slot
				slots[slot_index] = held_item
				held_item = temp_slot_data
				
	elif button == MOUSE_BUTTON_RIGHT:
		# --- RIGHT CLICK (Split Stack) ---
		if held_item == null:
			# Pick up half
			if clicked_slot.item != null and clicked_slot.quantity > 1:
				var half_quantity = snapped(clicked_slot.quantity / 2.0, 1)
				held_item = InventorySlotData.new(clicked_slot.item, half_quantity)
				clicked_slot.quantity -= half_quantity
		else:
			# Place one
			if clicked_slot.can_accept(held_item.item):
				if clicked_slot.item == null:
					clicked_slot.item = held_item.item
				
				if clicked_slot.space_left() > 0:
					clicked_slot.quantity += 1
					held_item.quantity -= 1
					if held_item.quantity <= 0:
						held_item = null

	# Notify UI to update
	inventory_changed.emit()
