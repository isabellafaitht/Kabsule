extends CanvasLayer

@onready var camera = $"../CharacterBody2D/Camera2D"
func _ready():
	visible = false # Start hidden
	process_mode = Node.PROCESS_MODE_WHEN_PAUSED # So buttons work when game is paused

	# Connect signals
	$PanelContainer/VBoxContainer/Floor1Button.pressed.connect(_on_floor1_pressed)
	$PanelContainer/VBoxContainer/Floor2Button.pressed.connect(_on_floor2_pressed)
	$PanelContainer/VBoxContainer/CancelButton.pressed.connect(_on_cancel_pressed)

func show_menu():
	visible = true
	get_tree().paused = true

func hide_menu():
	visible = false
	get_tree().paused = false

# --- Button Callbacks ---

func _on_floor1_pressed():
	GlobalState.selected_destination_floor = 1
	camera.start_shake(1)
	hide_menu()

func _on_floor2_pressed():
	GlobalState.selected_destination_floor = 2
	camera.start_shake(1)
	hide_menu()

func _on_cancel_pressed():
	hide_menu()
