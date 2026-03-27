class_name mainmenu extends Control

@onready var main: VBoxContainer = $Panel/MAIN
@onready var option_1: Panel = $OPTION1

var scene_path = "res://SCENES/"
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	main.visible = true
	option_1.visible = false
	
func _on_start_pressed() -> void:
	SceneChanger.change_scene_to_file("res://main_menu/name_input_scene.tscn")


func _on_options_pressed() -> void:
	option_1.visible = true
	main.visible = false


func _on_exit_pressed() -> void:
	get_tree().quit()


func _on_load_game_pressed() -> void:
	pass # Replace with function body.


func _on_option_exit_pressed() -> void:
	_ready()
