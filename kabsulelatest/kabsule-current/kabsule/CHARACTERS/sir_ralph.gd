extends CharacterBody2D

const speed = 30
var current_state = IDLE

var dir = Vector2.RIGHT
var start_pos

var is_roaming = true
var is_chatting = false

var player
var player_in_chat_zone = false

enum {
	IDLE,
	NEW_DIR,
	MOVE
}

func _ready():
	randomize()
	start_pos = position
	$AnimatedSprite2D.animation = "idle"
	$AnimatedSprite2D.play()

func _process(delta):
	if current_state == 0 or current_state == 1:
		$AnimatedSprite2D.play("idle")
	elif current_state == 2 and !is_chatting:
		if dir.x == -1:
			$AnimatedSprite2D.play("walk_left")
		if dir.x == 1:
			$AnimatedSprite2D.play("walk_right")
		if dir.y == -1:
			$AnimatedSprite2D.play("walk_up")
		if dir.y == 1:  # ← Fixed! Was dir.y == -1 before
			$AnimatedSprite2D.play("walk_down")
		
	if is_roaming:
		match current_state:
			IDLE:
				pass
			NEW_DIR:
				dir = choose([Vector2.RIGHT, Vector2.UP, Vector2.LEFT, Vector2.DOWN])
			MOVE:
				move(delta)
				
func choose(array):
	array.shuffle()
	return array.front()

func move(delta):
	if !is_chatting:
		position += dir * speed * delta 


func _on_chat_detection_area_body_entered(body: Node2D) -> void:
	if body.has_method("player"):
		player = body
		player_in_chat_zone = true


func _on_chat_detection_area_body_exited(body: Node2D) -> void:
	if body.has_method("player"):
		player_in_chat_zone = false


func _on_timer_timeout() -> void:
	$Timer.wait_time = choose([0.5, 1, 1.5])
	current_state = choose ([IDLE, NEW_DIR, MOVE])
	
func _on_dialogue_dialogue_finished() -> void:
	is_chatting = false
	is_roaming = true
	
# We use @export so we can write the dialogue directly in the Godot Inspector.
@export var speaker_name: String = "Sir Ralph"
@export var dialogue_lines: Array[String] = [
	"Hello there, Student! Welcome to Kabsule, a student life in a capsulated simulation game!.",
	"The weather has been quite nice lately, don't you think?",
	"Are you ready to explore and learn proper eco-friendly practices?",
	"Go forth and be a competitive student of CvSU!"
	
]

# This function will be called by the player.
func interact():
	# We call the start_dialogue function on our Autoloaded DialogueManager.
	DialogueManager.start_dialogue(dialogue_lines, speaker_name)
