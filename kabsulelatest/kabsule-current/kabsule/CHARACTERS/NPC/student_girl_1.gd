extends StaticBody2D

@onready var anim_sprite = $ChatBubbleZone/ChatBubble
@onready var love = $ChatBubbleZone/Sprite2D

func _ready() -> void:
	anim_sprite.visible = false
	love.visible = false

func _on_chat_bubble_zone_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		anim_sprite.visible = true
		anim_sprite.play("chat_open")
		await anim_sprite.animation_finished
		love.visible = true	

func _on_chat_bubble_zone_body_exited(body: Node2D) -> void:
		love.visible = false
		anim_sprite.play("chat_close")
		await anim_sprite.animation_finished
		anim_sprite.visible = false
		love.visible = false
