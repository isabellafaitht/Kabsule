extends TextureRect

# Store the visual for dragging
func _get_drag_data(_at_position):
	var preview = self.duplicate()
	preview.modulate.a = 0.5 # Make it semi-transparent
	set_drag_preview(preview)
	
	# Return data to be passed to the drop zone. 
	# We pass the object itself and its parent so we can move it.
	return { "node": self, "original_parent": get_parent(), "value": get_meta("value") }

# Note: The DROP logic happens on the DropZone, not the card. 
# See the script below for the DropZone logic.
