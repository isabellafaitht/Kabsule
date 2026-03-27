extends Area2D

@export var room_name: String = "Default Room"
@export var fade_duration: float = 0.1 # You can change this in the Inspector!

@onready var panel = $PanelContainer
@onready var label = $PanelContainer/Label # Or PanelContainer/TextureRect/Label

# This variable will hold our active fade animation
var tween: Tween

func _ready():
	label.text = room_name
	
	# Start completely transparent
	panel.modulate.a = 0.0
	# And hidden (so it doesn't process)
	panel.hide()

func _on_body_entered(body):
	# Make sure your player node is *actually* in a group named "player"
	# (Groups are case-sensitive!)
	if body.is_in_group("player"):
		
		# --- ALL THIS IS NOW INDENTED ---
		if tween:
			tween.kill()

		panel.show()
		
		tween = create_tween()
		tween.tween_property(panel, "modulate:a", 1.0, fade_duration)
	

func _on_body_exited(body):
	if body.is_in_group("player"):
		
		# --- ALL THIS IS NOW INDENTED ---
		if tween:
			tween.kill()

		tween = create_tween()
		tween.tween_property(panel, "modulate:a", 0.0, fade_duration)
		tween.tween_callback(panel.hide)
