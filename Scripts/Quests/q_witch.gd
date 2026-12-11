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


var dialogue_start: Array[String] = ["Hello there, deary.", "I want to make a very special potion for a very special someone, but I lost the recipe.", "Would you mind helping me find the recipe? It would mean oh so much to me."]
var choices: Array[String] = ["Help the old witch (hat) find the potion recipe.", "Walk away."]

var dialogue_accept: Array[String] = ["Yes, yes. Thank you deary."]
var dialogue_decline: Array[String] = ["Oh, that's too bad, deary."]

var dialogue_complete: Array[String] = ["You've been oh so helpful.", "I will remember your kindness and worthiness.", "I think I hear the castle bridge coming down.", "I am off to deliver this potion now.", "[You can now enter the castle]"]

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
				portal.visible = true
				bridge_down.visible = true
				bridge_down.collision_enabled = true
				bridge_up.visible = false
				bridge_up.collision_enabled = false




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
