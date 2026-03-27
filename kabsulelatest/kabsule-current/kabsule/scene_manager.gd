class_name scenemanager extends Node

var player: Player
var scene_dir_path = "res://SCENES/"

func change_scenes(from, to_scene_name: String) -> void:
	player = from.player #set player from any scenes
	player.get_parent().remove_child(player)
	var full_path = scene_dir_path + to_scene_name + ".tscn"
	from.get_tree().scene_deffered("change_scene_to_file", full_path)
