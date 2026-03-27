class_name Scene_trigger extends Area2D

@export var connected_Scene: String

func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		scene_manager.change_scenes(self, connected_Scene)
