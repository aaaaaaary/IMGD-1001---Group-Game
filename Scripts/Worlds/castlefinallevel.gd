extends Node2D

func _ready() -> void:
	Music.stop()

func _exit_tree() -> void:
	Music.play()


func _on_portal_2_body_shape_entered(body_rid: RID, body: Node2D, body_shape_index: int, local_shape_index: int) -> void:
	pass # Replace with function body.
