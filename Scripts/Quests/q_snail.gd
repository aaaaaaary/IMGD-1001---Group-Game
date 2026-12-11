extends Area2D

@export var quest: TimedQuest
@onready var timer: Timer = $Timer
@onready var rep_label: Label = $RepLabel
@onready var dialogue_manager: CanvasLayer = %DialogueManager
@onready var dialogue_choices: CanvasLayer = $DialogueChoices
@onready var teleport: Marker2D = $Teleport
@onready var npc_spawn: Marker2D = $NPC_Spawn


var flag := load("res://Scenes/Items/flag.tscn")
var new_flag


var dialogue_start: Array[String] = ["Hey you! Yeah you!", "I'm the fastest guy around.", "My personal best from here to the other side of the plateau is 55 seconds.", "I bet you couldn't beat that."]
var choices: Array[String] = ["I could beat you.", "Wow."]

var dialogue_accept: Array[String] = ["You could beat me? Yeah right!", "But if you insist, let's see what you've got."]
var dialogue_decline: Array[String] = ["I know, I'm just so cool and fast."]

var dialogue_complete: Array[String] = ["WHAT", "YOU?!?!?! FASTER THAN ME?!?!?!?!", "You just got lucky!", "Or- or- or- you cheated!", "CHEATER!!!"]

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
				timer.stop()
				dialogue_manager.start_dialogue(dialogue_complete);
				quest.finish_quest()
				rep_label.queue_free()




func _on_dialogue_choices_selected(index: Variant) -> void:
	
	if(index == 0):
		dialogue_manager.start_dialogue(dialogue_accept);
		await dialogue_manager.get_node("DialogueBox").visibility_changed
		timer.start()
		quest.start_quest()
		new_flag = flag.instantiate()
		add_child(new_flag)
		new_flag.position = $SpawnPoint.position
		new_flag.quest = quest
		$Sprite2D.position = teleport.position
		$CollisionShape2D.position = teleport.position
		rep_label.visible = false
	if(index == 1):
		dialogue_manager.start_dialogue(dialogue_decline);



func _on_timer_timeout() -> void:
	timer.stop()
	quest.restart_quest()
	rep_label.visible = true
	if quest.quest_status == quest.QuestStatus.started:
		new_flag.queue_free()
	$Sprite2D.position = npc_spawn.position
	$CollisionShape2D.position = npc_spawn.position
