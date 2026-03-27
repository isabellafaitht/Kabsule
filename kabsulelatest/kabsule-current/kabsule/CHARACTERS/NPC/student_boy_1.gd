extends StaticBody2D

# --- ANIMATION SETTINGS ---
@onready var sprite_parts = [$Body, $Body/Clothes, $Body/Hair]
@onready var timer = $Timer
var directions = ["look_up", "look_left", "look_right"]
# This will hold the TEMPORARY copy of the conversation
var active_queue: Array = []

# --- DIALOGUE SETTINGS ---
@onready var dialogue_box = $CanvasLayer/DialogueBox
@onready var text_label = $CanvasLayer/DialogueBox/RichTextLabel
@onready var option_list = $CanvasLayer/DialogueBox/OptionList
@export var dialogue_speed: float = 0.03
@onready var anim_sprite = $ChatBubbleZone/ChatBubble
@onready var happy = $ChatBubbleZone/Sprite2D

# --- DATA ---
var dialogue_data = [
	{ "text": "Student: I wonder if the professor is late..." },
	{ 
		"text": "Student: Do you think we'll have a quiz today?", 
		"options": [
			# --- OPTION 1 START ---
			{
				"label": "Probably.",
				"follow_up": [
					{ "text": "Student: Ugh... I haven't prepared for anything yet." },
					{ "text": "Student: What do you think will be the scope?" },
					{
						"options": [
							{ "label": "Programming", "response_text": "Student: Thank you!" },
							{ "label": "I don't know", "response_text": "Student: ughh, but thank you still" }
						]
					}
				]
			},  
			# --- OPTION 2 START ---
			{
				"label": "I hope not.",
				"follow_up": [
					{ "text": "Student: You know what, me too." },
					{ "text": "Student: What are your plans after class?" },
					{
						"options": [
							{ "label": "Mall", "response_text": "Student: sige ingat" },
							{ "label": "Dorm", "response_text": "Student: ay wow parang ang baho" }
						]
					}
				]
			}
		]
	} 	
]

# --- STATE ---
var player_in_range: bool = false
var is_dialogue_active: bool = false
var is_typing: bool = false
var is_waiting_for_choice: bool = false
var current_line_index: int = 0
var type_tween: Tween

func _ready():
	anim_sprite.visible = false
	happy.visible = false 
	# 1. Setup Animation Loop
	pick_random_direction()
	timer.wait_time = randf_range(1.0, 2.0)
	timer.timeout.connect(_on_timer_timeout)
	timer.start()
	
	# 2. Setup Interaction Zone
	var zone = $InteractionZone
	zone.body_entered.connect(_on_body_entered)
	zone.body_exited.connect(_on_body_exited)
	
	# 3. Hide UI initially
	dialogue_box.visible = false

# --- INTERACTION LOGIC ---
func _input(event):
	# Case A: STARTING Dialogue
	if player_in_range and not is_dialogue_active and event.is_action_pressed("interact"):
		start_dialogue()
		return # Stop here so we don't instantly skip the first line

	# Case B: ADVANCING Dialogue
	if is_dialogue_active and event.is_action_pressed("ui_accept"):
		if is_waiting_for_choice: return # Block input if options are open
		
		if is_typing:
			rush_text()
		else:
			current_line_index += 1
			show_current_line()

func _on_body_entered(body):
	if body.name == "CharacterBody2D":
		player_in_range = true

func _on_body_exited(body):
	if body.name == "CharacterBody2D":
		player_in_range = false
		if is_dialogue_active:
			end_dialogue() 

# --- ANIMATION LOGIC ---
func _on_timer_timeout():
	# Only look around if NOT talking
	if not is_dialogue_active:
		pick_random_direction()
		timer.wait_time = randf_range(2.0, 5.0)
		timer.start()

func pick_random_direction():
	var new_dir = directions.pick_random()
	set_sprite_dir(new_dir)

func set_sprite_dir(anim_name):
	for part in sprite_parts:
		if part.sprite_frames.has_animation(anim_name):
			part.play(anim_name)

func start_dialogue():
	is_dialogue_active = true
	
	# DUPLICATE the data so we don't mess up the original list
	active_queue = dialogue_data.duplicate(true)
	current_line_index = 0
	
	# --- ANIMATION START ---
	dialogue_box.visible = true
	dialogue_box.scale = Vector2.ZERO
	dialogue_box.pivot_offset = dialogue_box.size / 2
	
	var tween = create_tween()
	tween.tween_property(dialogue_box, "scale", Vector2(1, 1), 0.4)\
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	# --- ANIMATION END ---

	timer.stop()
	set_sprite_dir("look_down")
	show_current_line()

func end_dialogue():
	is_dialogue_active = false
	
	# --- CLOSE ANIMATION ---
	var tween = create_tween()
	tween.tween_property(dialogue_box, "scale", Vector2.ZERO, 0.4)\
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	
	tween.finished.connect(func():
		dialogue_box.visible = false
		timer.start() 
	)

# --- UI LOGIC ---
func show_current_line():
	# Use 'active_queue' instead of 'dialogue_data'
	if current_line_index < active_queue.size():
		var line_data = active_queue[current_line_index]
		
		# CHECK 1: Does this line actually have text?
		if line_data.has("text"):
			text_label.text = line_data["text"]
			text_label.visible_characters = 0
			is_typing = true
			
			if type_tween: type_tween.kill()
			type_tween = create_tween()
			var time = text_label.text.length() * dialogue_speed
			type_tween.tween_property(text_label, "visible_characters", text_label.text.length(), time)
			type_tween.finished.connect(on_typing_finished.bind(line_data))
			
		# CHECK 2: If no text, is it just an options block?
		elif line_data.has("options"):
			is_typing = false
			# Skip straight to showing options
			show_options(line_data["options"])
			
		# CHECK 3: Fallback for empty data
		else:
			current_line_index += 1
			show_current_line()
			
	else:
		end_dialogue()
		
func on_typing_finished(line_data):
	is_typing = false
	if line_data.has("options"):
		show_options(line_data["options"])

func show_options(options):
	is_waiting_for_choice = true
	for opt in options:
		var btn = Button.new()
		btn.text = opt["label"]
		btn.focus_mode = Control.FOCUS_NONE
		
		# CHANGE 1: We now pass the WHOLE 'opt' dictionary, not just the string
		btn.pressed.connect(on_option_clicked.bind(opt))
		
		option_list.add_child(btn)

func on_option_clicked(opt_data):
	# 1. Clear buttons
	for child in option_list.get_children():
		child.queue_free()
	
	is_waiting_for_choice = false
	
	# 2. Insert into the ACTIVE QUEUE only
	if opt_data.has("follow_up"):
		var new_events = opt_data["follow_up"]
		for i in range(new_events.size()):
			# Insert into active_queue
			active_queue.insert(current_line_index + 1 + i, new_events[i])
			
	elif opt_data.has("response_text"):
		active_queue.insert(current_line_index + 1, {"text": opt_data["response_text"]})
	
	# 3. Move forward
	current_line_index += 1
	show_current_line()
	
func rush_text():
	if type_tween: type_tween.kill(); type_tween = null
	text_label.visible_characters = -1
	is_typing = false
	# Update this to use active_queue
	on_typing_finished(active_queue[current_line_index])


func _on_chat_bubble_zone_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		anim_sprite.visible = true
		anim_sprite.play("chat_open")
		await anim_sprite.animation_finished
		happy.visible = true	

func _on_chat_bubble_zone_body_exited(body: Node2D) -> void:
		happy.visible = false
		anim_sprite.play("chat_close")
		await anim_sprite.animation_finished
		anim_sprite.visible = false
		happy.visible = false
		
