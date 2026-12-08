extends Area2D

@onready var game_manager: Node = %"Game Manager"
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var player: CharacterBody2D = %Player



func _on_body_entered(body: Node2D) -> void:
	player.health.set_health(player.health.get_health() + 1)
	animation_player.play("pickup")
