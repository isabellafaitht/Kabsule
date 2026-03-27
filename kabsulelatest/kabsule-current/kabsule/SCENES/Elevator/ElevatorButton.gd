extends Area2D

# This signal just tells the elevator "I was pressed!"
signal interacted

var is_player_near = false

func _ready():
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _physics_process(_delta):
	if is_player_near and Input.is_action_just_pressed("interact"):
		interacted.emit()

func _on_body_entered(body):
	if body.is_in_group("player"):
		is_player_near = true

func _on_body_exited(body):
	if body.is_in_group("player"):
		is_player_near = false
