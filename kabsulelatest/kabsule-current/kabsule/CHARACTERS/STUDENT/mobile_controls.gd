extends Control # Attached to your MobileControls parent node

func _ready():
	# Connect to the global singleton (working for main story)
	DialogueManager.dialogue_started.connect(_hide_controls)
	DialogueManager.dialogue_finished.connect(_show_controls)
	
	# Connect to local objects like the Coffee Stand
	var interactables = get_tree().get_nodes_in_group("interactable")
	for item in interactables:
		item.interaction_started.connect(_hide_controls)
		item.interaction_finished.connect(_show_controls)
	
	var lecture = get_tree().get_first_node_in_group("lecture_scene")
	if lecture:
		lecture.lecture_started.connect(_hide_controls)
		lecture.lecture_finished.connect(_show_controls)

func _hide_controls():
	var tween = create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.2) # Smooth fade

func _show_controls():
	var tween = create_tween()
	tween.tween_property(self, "modulate:a", 1.0, 0.2)

func _on_dialogue_started():
	var tween = create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.2) # Fade to transparent

func _on_dialogue_finished():
	var tween = create_tween()
	tween.tween_property(self, "modulate:a", 1.0, 0.2) # Fade to visible
