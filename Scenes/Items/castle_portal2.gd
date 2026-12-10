extends Area2D

func _ready() -> void:
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	print("Portal touched by: ", body.name)
	if body.is_in_group("Player"):
		print("Player reached portal!")
		get_tree().call_deferred("change_scene_to_file", "res://Scenes/UI Elements/YouWIN.tscn")
