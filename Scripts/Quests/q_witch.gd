extends Area2D

@export var quest: FetchQuest
@onready var rep_label: Label = $RepLabel
@onready var dialogue_manager: CanvasLayer = %DialogueManager
@onready var dialogue_choices: CanvasLayer = $DialogueChoices

@onready var portal: Area2D = $"../../Portals/ToCastle"
@onready var bridge_up: TileMapLayer = $"../../Bridge up"
@onready var bridge_down: TileMapLayer = $"../../Bridge Down"


var scroll := load("res://Scenes/Items/scroll.tscn")
var new_scroll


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
				dialogue_manager.start_dialogue(dialogue_complete);
				quest.finish_quest()
				rep_label.queue_free()
				portal.visible = true
				bridge_down.visible = true
				bridge_up.visible = false




func _on_dialogue_choices_selected(index: Variant) -> void:
	
	if(index == 0):
		dialogue_manager.start_dialogue(dialogue_accept);
		await dialogue_manager.get_node("DialogueBox").visibility_changed
		quest.start_quest()
		new_scroll = scroll.instantiate()
		add_child(new_scroll)
		new_scroll.position = $SpawnPoint.position
		new_scroll.quest = quest
	if(index == 1):
		dialogue_manager.start_dialogue(dialogue_decline);
