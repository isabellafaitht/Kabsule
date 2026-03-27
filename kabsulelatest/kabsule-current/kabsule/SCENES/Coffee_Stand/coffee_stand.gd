extends StaticBody2D # Or Area2D, depending on your root node

# --- DIALOGUE UI REFERENCES ---
# Make sure you copied the CanvasLayer structure to this scene!
@onready var dialogue_box = $CanvasLayer/DialogueBox
@onready var text_label = $CanvasLayer/DialogueBox/RichTextLabel
@onready var option_list = $CanvasLayer/DialogueBox/OptionList
signal interaction_started
signal interaction_finished

# --- SETTINGS ---
@export var dialogue_speed: float = 0.03
var active_queue: Array = []
var is_dialogue_active: bool = false
var is_typing: bool = false
var is_waiting_for_choice: bool = false
var current_line_index: int = 0
var type_tween: Tween

# --- COFFEE DATA ---
var choice_data = [
	{
		"text": "The machine hums quietly. Drink Coffee?",
		"options": [
			{ "label": "Yes", "action": "drink" }, # We added a custom "action" key
			{ "label": "No", "action": "close" }
		]
	}
]

var limit_data = [
	{ "text": "You've had enough caffeine for today." }
]

func _ready():
	dialogue_box.visible = false

# --- INPUT HANDLING (Advancing Text) ---
func _input(event):
	if is_dialogue_active and event.is_action_pressed("ui_accept"):
		if is_waiting_for_choice: return
		
		if is_typing:
			rush_text()
		else:
			# If no more lines, close.
			if current_line_index >= active_queue.size() - 1:
				end_dialogue()
			else:
				current_line_index += 1
				show_current_line()

# --- INTERACTION TRIGGER ---
# Call this from your Player's interaction code
func interact():
	if is_dialogue_active: return
	
	# 2. Emit when starting
	interaction_started.emit() 

	if GameManager.coffee_drunk_today >= GameManager.MAX_COFFEE_LIMIT:
		start_dialogue(limit_data)
	else:
		start_dialogue(choice_data)
		
# --- DIALOGUE CORE LOGIC ---
func start_dialogue(data_to_load):
	is_dialogue_active = true
	active_queue = data_to_load.duplicate(true)
	current_line_index = 0
	
	dialogue_box.visible = true
	show_current_line()

func end_dialogue():
	is_dialogue_active = false
	dialogue_box.visible = false
	active_queue = []
	
	# 3. Emit when closing
	interaction_finished.emit()
	
func show_current_line():
	if current_line_index < active_queue.size():
		var line_data = active_queue[current_line_index]
		
		# 1. Show Text
		if line_data.has("text"):
			text_label.text = line_data["text"]
			text_label.visible_characters = 0
			is_typing = true
			
			if type_tween: type_tween.kill()
			type_tween = create_tween()
			var time = text_label.text.length() * dialogue_speed
			type_tween.tween_property(text_label, "visible_characters", text_label.text.length(), time)
			type_tween.finished.connect(on_typing_finished.bind(line_data))
			
		# 2. If no text, check for options immediately
		elif line_data.has("options"):
			is_typing = false
			show_options(line_data["options"])
	else:
		end_dialogue()

func on_typing_finished(line_data):
	is_typing = false
	if line_data.has("options"):
		show_options(line_data["options"])

func rush_text():
	if type_tween: type_tween.kill(); type_tween = null
	text_label.visible_characters = -1
	is_typing = false
	if active_queue[current_line_index].has("options"):
		show_options(active_queue[current_line_index]["options"])

# --- OPTION HANDLING ---
func show_options(options):
	is_waiting_for_choice = true
	for opt in options:
		var btn = Button.new()
		btn.text = opt["label"]
		btn.focus_mode = Control.FOCUS_NONE
		
		# Connect the clicked signal
		btn.pressed.connect(on_option_clicked.bind(opt))
		
		option_list.add_child(btn)

func on_option_clicked(opt_data):
	# 1. Clear buttons
	for child in option_list.get_children():
		child.queue_free()
	
	is_waiting_for_choice = false
	
	# 2. CHECK CUSTOM ACTIONS
	if opt_data.has("action"):
		match opt_data["action"]:
			"drink":
				attempt_drink_coffee()
				end_dialogue()
			"close":
				end_dialogue()

# --- GAMEPLAY LOGIC ---
func attempt_drink_coffee():
	GameManager.decrease_stress(1)
	GameManager.coffee_drunk_today += 1
	print("Coffee consumed. Total today: ", GameManager.coffee_drunk_today)
