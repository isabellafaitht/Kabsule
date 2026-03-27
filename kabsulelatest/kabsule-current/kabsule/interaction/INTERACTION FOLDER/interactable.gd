extends Area2D

@export var interact_name: String = ""
@export var is_interactable: bool = true 

var interact_callback: Callable
#var interact: Callable = func ():
#	pass

func interact():
	if interact_callback and is_interactable:
		interact_callback.call()
