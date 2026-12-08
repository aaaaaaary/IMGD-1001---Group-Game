extends Area2D

@onready var game_manager: Node = %GameManager
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var timer: Timer = $Timer


func _on_body_entered(body: Node2D) -> void:
	game_manager.update_collectibles()
	animation_player.play("pickup")
