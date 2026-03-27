class_name ItemPickup
extends Area2D

## Set this in the Inspector for each item you place in the world
@export var item: ItemResource
@export var quantity: int = 1

@onready var sprite: Sprite2D = $Sprite2D

func _ready():
	# Set sprite based on item resource
	if item:
		sprite.texture = item.texture
	
	# Connect to our own signals
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _on_body_entered(body):
	# We assume the player is a CharacterBody2D named "Player"
	# A better way is to use groups
	if body.name == "player":
		body.set_item_in_range(self)


func _on_body_exited(body):
	if body.name == "player":
		body.set_item_in_range(null)


# This will be called by the Player
func pickup():
	# Try to add to inventory
	if Inventory.add_item(item, quantity):
		# If successful, remove from world
		queue_free()
	else:
		print("Inventory is full!")
