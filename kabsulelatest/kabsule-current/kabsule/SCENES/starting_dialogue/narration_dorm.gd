extends Control

# --- Configuration ---
const Dorm_Scene = "res://SCENES/DORM/dorm_kwarto.tscn"
@export var dialogue_speed: float = 0.05
@onready var Name: String = GameData.player_name

# --- Nodes ---
@onready var dialogue_box = $CanvasLayer2/DialogueBox
@onready var text_label = $CanvasLayer2/DialogueBox/RichTextLabel
@onready var option_list = $CanvasLayer2/DialogueBox/OptionList

# --- DATA ---
var dialogue_data = [
	{"text": GameData.player_name + ": ...So, this is it. Room 201. My 'Second Home' for the next four years."},
	{"text": "(It’s smaller than the photos... and it smells faintly of old furnitures)"},
	{"text": GameData.player_name + ": No roommate to fight over the LAN cable with. At least I get 100% of the bandwidth. Silver linings, I guess."},
	{"text": GameData.player_name + ": One travel bag, three boxes of noodles, 4 cans of sardines, and a dream. Let's see if I can actually survive this college life."}
]

# --- State ---
var current_line_index: int = 0
var is_dialogue_active: bool = false
var is_typing: bool = false
var is_waiting_for_choice: bool = false
var type_tween: Tween

# --- COOLDOWN STATE ---
var is_input_locked: bool = false # The master switch

func _ready():
	start_dialogue()

func start_dialogue():
	is_dialogue_active = true
	dialogue_box.visible = true
	
	# Pop Up Animation
	dialogue_box.scale = Vector2.ZERO
	dialogue_box.pivot_offset = dialogue_box.size / 2
	var tween = create_tween()
	tween.tween_property(dialogue_box, "scale", Vector2.ONE, 0.4)\
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	
	current_line_index = 0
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
		type_tween.finished.connect(on_typing_finished.bind(line_data))
		
	else:
		end_dialogue()

func on_typing_finished(line_data):
	is_typing = false
	if line_data.has("options"):
		show_options(line_data["options"])

# --- ROBUST INPUT HANDLING ---
func _input(event):
	if not is_dialogue_active: return

	# 1. GLOBAL LOCK CHECK
	# If we just clicked recently, IGNORE everything.
	if is_input_locked: 
		return

	if event.is_action_pressed("ui_accept") or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		
		if is_waiting_for_choice: return

		# 2. ACTIVATE LOCK IMMEDIATELY
		# We accepted this input. Do not accept another one for 0.2 seconds.
		activate_cooldown()

		if is_typing:
			rush_text()
		else:
			current_line_index += 1
			show_current_line()

func activate_cooldown():
	is_input_locked = true
	# Create a temporary timer to unlock it
	get_tree().create_timer(0.2).timeout.connect(func(): is_input_locked = false)

func rush_text():
	if type_tween: 
		type_tween.kill()
		type_tween = null
	
	text_label.visible_characters = -1
	is_typing = false
	
	# Manually run finish logic
	var current_line = dialogue_data[current_line_index]
	on_typing_finished(current_line)

# --- OPTIONS ---
func show_options(options):
	is_waiting_for_choice = true
	for opt in options:
		var btn = Button.new()
		btn.text = opt["label"]
		btn.focus_mode = Control.FOCUS_NONE
		btn.pressed.connect(on_option_clicked.bind(opt["response_text"]))
		option_list.add_child(btn)

func on_option_clicked(response_text):
	for child in option_list.get_children(): child.queue_free()
	is_waiting_for_choice = false
	
	dialogue_data.insert(current_line_index + 1, { "text": response_text })
	current_line_index += 1
	show_current_line()

func end_dialogue():
	is_dialogue_active = false
	var tween = create_tween()
	tween.tween_property(dialogue_box, "scale", Vector2.ZERO, 0.2)
	tween.finished.connect(func(): dialogue_box.visible = false)
	SceneChanger.change_scene_to_file(Dorm_Scene, "SPAWN")
	
