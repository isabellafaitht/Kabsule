@tool
class_name ItemResource
extends Resource

## The name of the item to display
@export var item_name: String = "New Item"
## The description for a tooltip
@export var description: String = ""
## Whether the item can stack
@export var stackable: bool = true
## The max stack size
@export var max_stack_size: int = 99
## The item's texture for the UI
@export var texture: Texture2D


func _init(p_name = "", p_desc = "", p_texture = null, p_stackable = true, p_max_stack = 99):
	item_name = p_name
	description = p_desc
	texture = p_texture
	stackable = p_stackable
	max_stack_size = p_max_stack
