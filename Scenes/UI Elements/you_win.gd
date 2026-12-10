extends Control

@onready var click_sound = $click

func _ready():
	$ShellCountLabel.text = "Shells Collected: " + str(GameState.collectibles)
	Music.stop()


func _on_main_menu_pressed() -> void:
	click_sound.play()
	await get_tree().create_timer(0.15).timeout
	get_tree().change_scene_to_file("res://Scenes/UI Elements/main_menu.tscn")
