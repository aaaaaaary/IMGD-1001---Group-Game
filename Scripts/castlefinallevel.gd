extends Node2D

func _ready() -> void:
	Music.stop()

func _exit_tree() -> void:
	Music.play()
