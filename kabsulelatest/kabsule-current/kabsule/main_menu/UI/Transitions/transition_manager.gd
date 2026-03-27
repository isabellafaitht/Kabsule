extends CanvasLayer

@onready var color_rect: ColorRect = $ColorRect
@onready var anim_player: AnimationPlayer = $AnimationPlayer

func _ready() -> void:
	# Ensure it starts transparent and invisible
	color_rect.visible = false
	color_rect.modulate.a = 0.0

func change_scene(target_path: String) -> void:
	# 1. Block input and show the black layer
	color_rect.visible = true
	color_rect.mouse_filter = Control.MOUSE_FILTER_STOP # Blocks clicks
	
	# 2. Play Fade Out (Transparent -> Black)
	anim_player.play("fade_out")
	await anim_player.animation_finished
	
	# 3. Change Scene
	get_tree().change_scene_to_file(target_path)
	
	# 4. Play Fade In (Black -> Transparent)
	anim_player.play("fade_in")
	await anim_player.animation_finished
	
	# 5. Hide and Unblock
	color_rect.visible = false
	color_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
