extends Area2D

# --- Configuration ---
@export_multiline var item_text: String = "Room 201: " + GameData.player_name + "'s Room."
@export var dialogue_speed: float = 0.05

# --- Nodes ---
@onready var dialogue_box = $CanvasLayer/DialogueBox
@onready var text_label = $CanvasLayer/DialogueBox/RichTextLabel

# --- State ---
var player_in_range: bool = false
var is_dialogue_active: bool = false
var is_typing: bool = false
var current_line_index: int = 0
var type_tween: Tween

var dialogue_data = []

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	dialogue_box.visible = false
	dialogue_box.scale = Vector2.ZERO
	
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	print("Ready. Press 'Interact' to open, 'Space' to read.")

func _input(event):
	if not player_in_range:
		return
	
	# --- CASE 1: OPENING THE DIALOGUE ---
	# We listen for "interact" ONLY if the box is currently closed.
	if not is_dialogue_active and event.is_action_pressed("interact"):
		if event.is_echo(): return
		print("Interact pressed -> Opening Dialogue")
		start_dialogue()
		return # Stop here so we don't accidentally trigger other logic

	# --- CASE 2: READING / SKIPPING / CLOSING ---
	# We listen for "ui_accept" (Space) ONLY if the box is open.
	if is_dialogue_active and event.is_action_pressed("ui_accept"):
		if event.is_echo(): return
		
		print("Space pressed -> Controlling Dialogue")
		
		if is_typing:
			rush_text()
		else:
			current_line_index += 1
			show_current_line()

func start_dialogue():
	dialogue_data = [{"text": item_text}]
	
	# Pause the game (Player stops moving)
	get_tree().paused = true
	
	is_dialogue_active = true
	dialogue_box.visible = true
	current_line_index = 0
	
	# Open Animation
	dialogue_box.pivot_offset = dialogue_box.size / 2
	var tween = create_tween()
	tween.tween_property(dialogue_box, "scale", Vector2.ONE, 0.4)\
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	
	show_current_line()

func show_current_line():
	if current_line_index < dialogue_data.size():
		var line_data = dialogue_data[current_line_index]
		
		text_label.text = line_data["text"]
		text_label.visible_characters = 0
		is_typing = true
		
		if type_tween: type_tween.kill()
		type_tween = create_tween()
		var duration = text_label.text.length() * dialogue_speed
		
		type_tween.tween_property(text_label, "visible_characters", text_label.text.length(), duration)
		type_tween.finished.connect(func(): is_typing = false)
	else:
		end_dialogue()

func rush_text():
	if type_tween:
		type_tween.kill()
		type_tween = null
	
	text_label.visible_characters = -1
	is_typing = false

func end_dialogue():
	print("Closing Dialogue...")
	is_dialogue_active = false
	
	# Close Animation
	var tween = create_tween()
	tween.tween_property(dialogue_box, "scale", Vector2.ZERO, 0.2)\
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	
	# Unpause the game immediately
	get_tree().paused = false
	
	tween.finished.connect(func(): dialogue_box.visible = false)

# --- DETECTION ---
func _on_body_entered(body):
	if body.name == "CharacterBody2D":
		player_in_range = true

func _on_body_exited(body):
	if body.name == "CharacterBody2D":
		player_in_range = false
		if is_dialogue_active:
			end_dialogue()
