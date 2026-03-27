extends Container

func _can_drop_data(_at_position, data):
	# Accept the drop if it contains a card node
	return data.has("node")

func _drop_data(_at_position, data):
	var card = data["node"]
	var old_parent = card.get_parent()
	
	# If the card is coming from somewhere else (like the Drop Zone)
	if old_parent != self:
		old_parent.remove_child(card)
		add_child(card)
		
		# Optional: Reset card visual properties if needed
		# (e.g. remove any highlighting from the game board)
