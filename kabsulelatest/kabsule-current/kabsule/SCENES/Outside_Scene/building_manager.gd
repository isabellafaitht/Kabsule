extends Node2D

@export var render_distance: float = 800.0 # Adjust this based on your screen size
@onready var player = get_tree().get_first_node_in_group("player")

func _process(_delta):
	if not player:
		return
		
	for building in get_children():
		var distance = building.global_position.distance_to(player.global_position)
		
		# Only toggle visibility. Collisions stay active because Process Mode is 'Inherit'.
		if distance < render_distance:
			building.visible = true
		else:
			building.visible = false
