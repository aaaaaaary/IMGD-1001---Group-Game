extends Area2D

@export var quest: FetchQuest
@export var quest_timed: TimedQuest
@onready var timer: Timer = $Timer
@onready var rep_label: Label = $RepLabel
@onready var dialogue_manager: CanvasLayer = %DialogueManager
@onready var dialogue_choices: CanvasLayer = $DialogueChoices

var template_item := load("res://Scenes/Items/sign_wife.tscn")
var new_item


var dialogue_start: Array[String] = ["placeholder"]
var choices: Array[String] = ["accept", "decline"]

var dialogue_accept: Array[String] = ["placeholder"]
var dialogue_decline: Array[String] = ["placeholder"]

var dialogue_complete: Array[String] = ["placeholder"]

func _ready() -> void:
	rep_label.text = str(quest.reputation_requirement)


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		if GameState.reputation >= quest.reputation_requirement:
			if quest.quest_status == quest.QuestStatus.available:
					dialogue_manager.start_dialogue(dialogue_start);
					await dialogue_manager.get_node("DialogueBox").visibility_changed
					get_tree().paused = true;
					dialogue_choices.visible = true;
					dialogue_choices.set_choices(choices);
					
			if quest.quest_status == quest.QuestStatus.reached_goal:
				timer.stop()
				dialogue_manager.start_dialogue(dialogue_complete);
				quest.finish_quest()
				rep_label.queue_free()




func _on_dialogue_choices_selected(index: Variant) -> void:
	
	if(index == 0):
		dialogue_manager.start_dialogue(dialogue_accept);
		await dialogue_manager.get_node("DialogueBox").visibility_changed
		#timer.start()
		quest.start_quest()
		new_item = template_item.instantiate()
		add_child(new_item)
		new_item.position = $SpawnPoint.position
		new_item.quest = quest
	if(index == 1):
		dialogue_manager.start_dialogue(dialogue_decline);



func _on_timer_timeout() -> void:
	timer.stop()
	quest.restart_quest()
	new_item.queue_free()
