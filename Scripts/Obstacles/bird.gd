extends Node2D

@onready var animation_player: AnimationPlayer = $AnimationPlayer


func _ready() -> void:
	animation_player.seek(randf_range(0, animation_player.current_animation_length))
