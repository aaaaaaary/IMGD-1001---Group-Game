extends CharacterBody2D

var speed = 50
var chase_player = false
var player = null


func _physics_process(delta: float) -> void:
	if chase_player:
		position.x += (player.position.x - position.x) / speed
		position.y += (player.position.y - position.y) / (speed*2)
		$AnimatedSprite2D.play("fly")
	else:
		$AnimatedSprite2D.play("default")


func _on_detection_area_body_entered(body: Node2D) -> void:
	player = body
	chase_player = true


func _on_detection_area_body_exited(body: Node2D) -> void:
	player = null 
	chase_player = false
