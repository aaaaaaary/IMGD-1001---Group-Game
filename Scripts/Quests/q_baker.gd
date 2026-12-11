extends Area2D

@export var flower_quest: FetchQuest
@export var sugar_quest: FetchQuest
@export var milk_quest: TimedQuest
@onready var timer: Timer = $MilkTimer
@onready var rep_label: Label = $RepLabel
@onready var dialogue_manager: CanvasLayer = %DialogueManager
@onready var dialogue_choices: CanvasLayer = $DialogueChoices

var current_quest: QuestManager
var quest_stage: int = 0

var flower := load("res://Scenes/Items/flower.tscn")
var new_flower
var sugar := load("res://Scenes/Items/sugar.tscn")
var new_sugar
var milk := load("res://Scenes/Items/milk.tscn")
var new_milk

# flower quest dialogue
var flower_start: Array[String] = ["Meeow meow! Mew meow meeeow. Meow? (Hi there! I'm the town's baker. Think you can help me?)", "Meow! Meow meeoow mew. (Flower! I need flower for my cake.)"]
var flower_complete: Array[String] = ["Meeeeoooowww!! (Thank you!)", " MEwo, meow mew meow. (I'll need some more ingredients, come back later.)"]

# sugar dialogue
var sugar_start: Array[String] = ["Mew meoow! (Now for sugar!)", "Meow meooow meeeow. (I heard that the inside of trees are sugar.)", "Mew meew! (Go get me some!)"]
var sugar_complete: Array[String] = ["Meeeow! (Thanks!)", "Meeoow meooow, meeow. (Now I need one last thing.)"]

# milk dialogue
var milk_start: Array[String] = ["Mewo meeow meeeow meeow. (Last ingredient is milk.)", "Meeow mew meow. (I want it straight from the source.)", "MEWO! Mew meooew moew! (QUICK! Go get it before it expires!)"]
var milk_complete: Array[String] = ["MEOW! Meoow meow meeeeow! (YAY! I can bake my cake now!)"]


#var dialogue_start: Array[String] = ["placeholder"]
var choices: Array[String] = ["Help the baker.", "Walk away."]
var dialogue_accept: Array[String] = ["Meow! (:"]
var dialogue_decline: Array[String] = ["Meow. ):"]
#var dialogue_complete: Array[String] = ["placeholder"]

func _ready() -> void:
	current_quest = flower_quest
	quest_stage = 1;
	rep_label.text = str(current_quest.reputation_requirement)


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		if GameState.reputation >= current_quest.reputation_requirement:
			if current_quest.quest_status == current_quest.QuestStatus.available:
				if get_tree().get_node_count_in_group("CurrentQuest") == 0:
					if quest_stage == 1:
						dialogue_manager.start_dialogue(flower_start)
					if quest_stage == 2:
						dialogue_manager.start_dialogue(sugar_start)
					if quest_stage == 3:
						dialogue_manager.start_dialogue(milk_start)
					await dialogue_manager.get_node("DialogueBox").visibility_changed
					get_tree().paused = true;
					dialogue_choices.visible = true;
					dialogue_choices.set_choices(choices)
					
			if current_quest.quest_status == current_quest.QuestStatus.reached_goal:
				if quest_stage == 1:
						dialogue_manager.start_dialogue(flower_complete)
				if quest_stage == 2:
					dialogue_manager.start_dialogue(sugar_complete)
				if quest_stage == 3:
					timer.stop()
					dialogue_manager.start_dialogue(milk_complete)
				current_quest.finish_quest()
				update_current_quest()


func update_current_quest():
	quest_stage += 1
	
	if quest_stage == 2:
		current_quest = sugar_quest
		rep_label.text = str(current_quest.reputation_requirement)
	if quest_stage == 3:
		current_quest = milk_quest
		rep_label.text = str(current_quest.reputation_requirement)
	if quest_stage == 4:
		rep_label.queue_free()



func _on_dialogue_choices_selected(index: Variant) -> void:
	if(index == 0):
		dialogue_manager.start_dialogue(dialogue_accept);
		await dialogue_manager.get_node("DialogueBox").visibility_changed
		current_quest.start_quest()
		if quest_stage == 1:
			new_flower = flower.instantiate()
			add_child(new_flower)
			new_flower.position = $FlowerSpawnPoint.position
			new_flower.quest = current_quest
		if quest_stage == 2:
			new_sugar = sugar.instantiate()
			add_child(new_sugar)
			new_sugar.position = $SugarSpawnPoint.position
			new_sugar.quest = current_quest
		if quest_stage == 3:
			timer.start()
			new_milk = milk.instantiate()
			add_child(new_milk)
			new_milk.position = $MilkSpawnPoint.position
			new_milk.quest = current_quest
	if(index == 1):
		dialogue_manager.start_dialogue(dialogue_decline);


func _on_milk_timer_timeout() -> void:
	timer.stop()
	current_quest.restart_quest()
	if milk_quest.quest_status == milk_quest.QuestStatus.started:
		new_milk.queue_free()
