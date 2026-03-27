extends PanelContainer

func _can_drop_data(_at_position, data):
	# Only accept data if it's one of our cards
	return data.has("node") and data.has("value")

func _drop_data(at_position, data):
	var card_node = data["node"]
	var old_parent = card_node.get_parent()
	
	# Get the HBoxContainer inside this Panel
	# ensuring we put the card in the layout, not just the panel
	var hbox = get_child(0) 
	
	# 1. Move card to the HBox if it's not there already
	if old_parent != hbox:
		old_parent.remove_child(card_node)
		hbox.add_child(card_node)
	
	# 2. Calculate where to insert the card (Sorting Logic)
	var new_index = 0
	
	# Scan all children in the HBox
	for i in hbox.get_child_count():
		var child = hbox.get_child(i)
		
		# Skip checking against itself
		if child == card_node:
			continue
			
		# Get the horizontal center of the card we are hovering over
		var child_center = child.position.x + (child.size.x / 2)
		
		# If mouse is to the left of this child's center, insert here
		if at_position.x < child_center:
			break
			
		new_index += 1
			
	# 3. Apply the move
	hbox.move_child(card_node, new_index)
