extends Control

@onready var click_sound = $click

func _on_start_pressed() -> void:
	click_sound.play()
	await get_tree().create_timer(0.15).timeout
	get_tree().change_scene_to_file("res://Scenes/Worlds/tutorial.tscn")
