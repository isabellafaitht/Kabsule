extends StaticBody2D

@onready var interactable: Area2D = $interactable
@onready var sprite_2d: Sprite2D = $Sprite2D

func _ready() -> void:
	# Assign this object's interaction function
	interactable.interact = _on_interact
	interactable.interact_name = "Read Bulletin Board"  # optional, shows in label
	
func  _on_interact():
	if sprite_2d.frame == 0:
		sprite_2d.frame = 1
		interactable.is_interactable = false
		print("hi maurine, this is a content for bulletin board")
