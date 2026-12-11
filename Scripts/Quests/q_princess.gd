extends Area2D

@export var quest: TimedQuest
@onready var timer: Timer = $Timer
@onready var rep_label: Label = $RepLabel
@onready var dialogue_manager: CanvasLayer = %DialogueManager
@onready var dialogue_choices: CanvasLayer = $DialogueChoices
@onready var teleport: Marker2D = $Teleport
@onready var spawn_position: Marker2D = $NPC_Spawn
@onready var portal: Area2D = $"../../Portals/ToEnd"


var template_item := load("res://Scenes/Items/sign_wife.tscn")
var new_item

var retry = false


var dialogue_start: Array[String] = ["Help me!", "The witch hat from the village poisoned me in my sleep!", "I can feel it now! The poison will kill me in 100 seconds!", "Oh help me please!", "If you do not help me, I'll have your head!"]
var dialogue_start_2: Array[String] = ["Let's try this again. AHEM!", "Help me!", "The witch hat from the village poisoned me in my sleep!", "I can feel it now! The poison will kill me in 100 seconds!", "Oh help me please!", "If you do not help me, I'll have your head!"]
var choices: Array[String] = ["You do not get a choice here, you will help the princess."]

var dialogue_accept: Array[String] = ["You find the antedote for me, I'll be waiting at the end of this room.", "How will I get there?", "Obviously I can teleport using my princess powers.", "Why don't I get it myself?", "STOP ASKING QUESTIONS!"]

var dialogue_complete: Array[String] = ["Oh thank you! I feel so much better now!", "You have been an incredible help to me and the people of my village.", "Good luck on your future adventures, outcast."]

func _ready() -> void:
	rep_label.text = str(quest.reputation_requirement)


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		if GameState.reputation >= quest.reputation_requirement:
			if quest.quest_status == quest.QuestStatus.available:
				if get_tree().get_node_count_in_group("CurrentQuest") == 0:
					if retry:
						dialogue_manager.start_dialogue(dialogue_start_2)
					else:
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
				portal.visible = true




func _on_dialogue_choices_selected(index: Variant) -> void:
	
	if(index == 0):
		dialogue_manager.start_dialogue(dialogue_accept);
		await dialogue_manager.get_node("DialogueBox").visibility_changed
		timer.start()
		quest.start_quest()
		rep_label.visible = false
		new_item = template_item.instantiate()
		add_child(new_item)
		new_item.position = $SpawnPoint.position
		new_item.quest = quest
		$Sprite2D.position = teleport.position
		$CollisionShape2D.position = teleport.position



func _on_timer_timeout() -> void:
	retry = true
	timer.stop()
	quest.restart_quest()
	if quest.quest_status == quest.QuestStatus.started:
		new_item.queue_free()
	$Sprite2D.position = spawn_position.position
	$CollisionShape2D.position = spawn_position.position
	rep_label.visible = true
