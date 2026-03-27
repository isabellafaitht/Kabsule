extends Node2D

@onready var interact_label: Label = $Label
@onready var interact_range: Area2D = $InteractRange

var current_interaction: Array = []
var can_interact := true

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") and can_interact:
		if current_interaction.size() > 0:
			can_interact = false
			interact_label.hide()

			await current_interaction[0].interact.call()

			can_interact = true

func _process(_delta: float) -> void:
	if current_interaction.size() > 0 and can_interact:
		current_interaction.sort_custom(sortbynearest)
		var nearest = current_interaction[0]
		if nearest.is_interactable:
			interact_label.text = nearest.interact_name
			interact_label.show()
		else:
			interact_label.hide()
	else:
		interact_label.hide()

func sortbynearest(a, b):
	return global_position.distance_to(a.global_position) < global_position.distance_to(b.global_position)

func _on_InteractRange_area_entered(area: Area2D) -> void:
	if area.has_method("interact"):
		current_interaction.push_back(area)

func _on_InteractRange_area_exited(area: Area2D) -> void:
	current_interaction.erase(area)
