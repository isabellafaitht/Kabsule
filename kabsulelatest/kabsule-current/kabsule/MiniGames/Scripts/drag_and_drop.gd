extends Control

# --- CONFIGURATION ---
@export var time_limit: int = 60
@export var SCENE_PATH: String = "res://SCENES/third_floor_dit/CCL302.tscn"

@export var texture_zero: Texture2D 
@export var texture_one: Texture2D

var bit_values = [128, 64, 32, 16, 8, 4, 2, 1]
var current_target_number: int = 0
var time_left: float

# --- NODES ---
@onready var target_label: Label = $TargetNumberLabel
@onready var timer_label: Label = $TimerLabel
@onready var feedback_label: Label = $FeedbackLabel
@onready var drop_zone_container: HBoxContainer = $DropZone/HBoxContainer
@onready var exit: Button = $Exit
# Updated type to Container to support both HBox and Grid
@onready var card_container: Container = $CardContainer

func _ready():
	randomize()
	drop_zone_container.alignment = BoxContainer.ALIGNMENT_CENTER
	
	start_game()
	exit.pressed.connect(quit_game)

func _process(delta):
	if time_left > 0:
		time_left -= delta
		timer_label.text = "Time: " + str(int(time_left))
	else:
		game_over()

func start_game():
	current_target_number = randi_range(15, 255) 
	target_label.text = "Target Code: " + str(current_target_number)
	time_left = time_limit
	
	# Clear existing cards
	for child in card_container.get_children():
		child.queue_free()
	for child in drop_zone_container.get_children():
		child.queue_free()
		
	# Spawn supply: 8 ones and 8 zeros
	for i in range(8):
		create_draggable_card(1, card_container)
		create_draggable_card(0, card_container)

func create_draggable_card(bit_type: int, parent: Node):
	var card = TextureRect.new()
	
	# Visual Setup
	if bit_type == 1 and texture_one:
		card.texture = texture_one
	elif bit_type == 0 and texture_zero:
		card.texture = texture_zero
	else:
		# Fallback visuals
		var color_bg = ColorRect.new()
		color_bg.color = Color(0.8, 0.8, 0.8, 1) if bit_type == 1 else Color(0.2, 0.2, 0.2, 1)
		color_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
		color_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE 
		card.add_child(color_bg)
		
		var lbl = Label.new()
		lbl.text = str(bit_type)
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		lbl.set_anchors_preset(Control.PRESET_FULL_RECT)
		lbl.modulate = Color.BLACK if bit_type == 1 else Color.WHITE
		card.add_child(lbl)

	card.custom_minimum_size = Vector2(64, 80)
	card.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	card.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	card.name = "Bit_" + str(bit_type)
	
	card.set_script(preload("res://MiniGames/Scripts/draggable_card.gd"))
	card.set_meta("bit_value", bit_type)
	
	parent.add_child(card)

func _on_submit_button_pressed():
	var cards_in_zone = drop_zone_container.get_children()
	
	if cards_in_zone.size() != 8:
		feedback_label.text = "INVALID: NEED 8 BITS"
		feedback_label.modulate = Color.YELLOW
		return

	var calculated_sum = 0
	
	for i in range(cards_in_zone.size()):
		var card = cards_in_zone[i]
		if card.has_meta("bit_value"):
			if card.get_meta("bit_value") == 1:
				calculated_sum += bit_values[i]
	
	if calculated_sum == current_target_number:
		feedback_label.text = "ACCESS GRANTED"
		feedback_label.modulate = Color.GREEN
		Global.is_find_the_notes_completed = true
		# --- FIX: STOP TIMER IMMEDIATELY ---
		set_process(false) 
		
		await get_tree().create_timer(2.0).timeout
		SceneChanger.change_scene_to_file(SCENE_PATH)
	else:
		feedback_label.text = "WRONG SEQUENCE"
		feedback_label.modulate = Color.RED

func game_over():
	feedback_label.text = "SYSTEM LOCKDOWN"
	set_process(false)
	await get_tree().create_timer(2.0).timeout
	get_tree().reload_current_scene()
	GameManager.increase_stress()
	
func quit_game():
	feedback_label.text = "SYSTEM LOCKDOWN"
	set_process(false)
	await get_tree().create_timer(2.0).timeout
	SceneChanger.change_scene_to_file(SCENE_PATH, "Lecture_SpawnPoint")
	GameManager.increase_stress()
