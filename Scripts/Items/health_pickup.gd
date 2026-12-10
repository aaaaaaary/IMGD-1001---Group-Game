extends Area2D

@onready var game_manager: Node = %"Game Manager"
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var respawn_timer: Timer = $RespawnTimer


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		animation_player.play("pickup")
		respawn_timer.start()
		body.get_node("Health").set_health(body.get_node("Health").get_health() + 1)



func _on_respawn_timer_timeout() -> void:
	respawn_timer.stop()
	animation_player.play("RESET")
