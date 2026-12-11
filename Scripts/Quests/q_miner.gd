extends Area2D


@export var quest: FetchQuest
@onready var rep_label: Label = $RepLabel
@onready var dialogue_manager: CanvasLayer = %DialogueManager
@onready var dialogue_choices: CanvasLayer = $DialogueChoices

var pickaxe:= load("res://Scenes/Items/pickaxe.tscn")
var new_pick


var dialogue_start: Array[String] = ["Hey there.", "I uh, I kinda lost my pickaxe.", "At the bottom of this cave.", "I've seen the moves you've got, think you can grab it for me?"]
var choices: Array[String] = ["Help the goblin miner.", "No thanks."]

var dialogue_accept: Array[String] = ["Thanks pal.","Should be alllllll the way at the bottom."]
var dialogue_decline: Array[String] = ["Worth a shot.", "I'll be here if you change your mind.", "Waitin' patiently."]

var dialogue_complete: Array[String] = ["Ah feels good to have the ol' girl back.", "Now I can get back to mining.", "Yknow, because I'm a miner and such.", "Thanks."]

func _ready() -> void:
	rep_label.text = str(quest.reputation_requirement)


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		if GameState.reputation >= quest.reputation_requirement:
			if quest.quest_status == quest.QuestStatus.available:
				if get_tree().get_node_count_in_group("CurrentQuest") == 0:
					dialogue_manager.start_dialogue(dialogue_start);
					await dialogue_manager.get_node("DialogueBox").visibility_changed
					get_tree().paused = true;
					dialogue_choices.visible = true;
					dialogue_choices.set_choices(choices);
					
			if quest.quest_status == quest.QuestStatus.reached_goal:
				dialogue_manager.start_dialogue(dialogue_complete);
				quest.finish_quest()
				rep_label.queue_free()




func _on_dialogue_choices_selected(index: Variant) -> void:
	
	if(index == 0):
		dialogue_manager.start_dialogue(dialogue_accept);
		await dialogue_manager.get_node("DialogueBox").visibility_changed
		quest.start_quest()
		new_pick = pickaxe.instantiate()
		add_child(new_pick)
		new_pick.position = $SpawnPoint.position
		new_pick.quest = quest
	if(index == 1):
		dialogue_manager.start_dialogue(dialogue_decline);
