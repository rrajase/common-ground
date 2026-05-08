extends Control

# create references for the text
@onready var top_text: Label = $TopText
@onready var game_text_panel: Panel = $GameTextPanel
@onready var game_text: Label = $GameTextPanel/GameText
@onready var roll_button: Button = $RollButton
@onready var next_button: Button = $NextButton
@onready var addition_text: Label = $GameTextPanel/AdditionText

# create references for the dice
@onready var dice1: StaticBody2D = $dice1
@onready var dice2: StaticBody2D = $dice2
@onready var faces1: Node2D = $dice1/faces
@onready var faces2: Node2D = $dice2/faces

var is_rolling = false
var current_index1 = 0
var current_index2 = 0
var roll1 = 0
var roll2 = 0

var success

func _ready() -> void:
	var text_reader = game_text.create_tween()
	text_reader.tween_property(game_text, "visible_characters", game_text.get_total_character_count(), game_text.text.length()*Global.CHAR_READ_RATE)
	dice1.visible = false
	dice2.visible = false
	addition_text.visible = false
	_set_start_face()


func _on_roll_button_pressed() -> void:
	game_text_panel.visible = false
	roll_button.visible = false
	top_text.text = "Rolling..."
	dice1.visible = true
	dice2.visible = true
	_roll_dice()

func _set_start_face():
	for face in faces1.get_children():
		face.hide()
	for face in faces2.get_children():
		face.hide()
	faces1.get_child(0).show()
	faces2.get_child(0).show()

func _roll_dice():
	var duration := 2.0
	
	is_rolling = true
	
	while duration > 0:
		var new_index1 = faces1.get_children().pick_random().get_index()
		faces1.get_child(current_index1).hide()
		faces1.get_child(new_index1).show()
		
		var new_index2 = faces2.get_children().pick_random().get_index()
		faces2.get_child(current_index2).hide()
		faces2.get_child(new_index2).show()
		
		await get_tree().create_timer(0.1).timeout
		
		current_index1 = new_index1
		current_index2 = new_index2
		duration -= 0.1
		
	is_rolling = false
	roll1 = current_index1 + 1
	roll2 = current_index2 + 1
	
	# small animation when dice are done rolling
	var current_face_1 = faces1.get_child(current_index1)
	var scale_up1 = current_face_1.create_tween()
	scale_up1.set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_CUBIC)
	scale_up1.tween_property(current_face_1, "scale", Vector2(6, 6), 1)
	scale_up1.tween_property(current_face_1, "scale", Vector2(5, 5), 1)
	
	var current_face_2 = faces2.get_child(current_index2)
	var scale_up2 = current_face_2.create_tween()
	scale_up2.set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_CUBIC)
	scale_up2.tween_property(current_face_2, "scale", Vector2(6, 6), 1)
	scale_up2.tween_property(current_face_2, "scale", Vector2(5, 5), 1)
	
	
	await get_tree().create_timer(2.0).timeout
	dice1.visible = false
	dice2.visible = false
	finished_rolling()

func finished_rolling() -> void:
	var text_reader = game_text.create_tween()
	
	var roll = roll1 + roll2
	var total = roll + Global.votes
	
	if total < 7:
		top_text.text = "Oh no!"
	else:
		top_text.text = "Success!"
	
	game_text_panel.visible = true
	game_text.visible_characters = 0
	game_text.text="You rolled a " + str(roll) + " and you had " + str(Global.votes) + " votes \n\n"
	
	# read top text
	text_reader.tween_property(game_text, "visible_characters", game_text.get_total_character_count(), game_text.text.length()*Global.CHAR_READ_RATE)
	await text_reader.finished
	
	# read the addition
	var addition_reader = addition_text.create_tween()
	addition_text.visible = true
	addition_text.visible_characters = 0
	addition_text.text = str(roll) + " + " + str(Global.votes) + " = " + str(total)
	addition_reader.tween_property(addition_text, "visible_characters", addition_text.get_total_character_count(), addition_text.text.length()*Global.CHAR_READ_RATE)
	
	text_reader.kill()
	text_reader = game_text.create_tween()
	
	if total < 7:
		success = false;
		game_text.text += "\n\nYou unfortunately do not succeed in negotiations, so you cannot build on the land right now :("
		Global.winning_card_data = null
		Global.winning_card_land = -1
		text_reader.tween_property(game_text, "visible_characters", game_text.get_total_character_count(), game_text.text.length()*Global.CHAR_READ_RATE)
		
		# remove the placed card from the grid
		# It was placed last, so we access the last item
		Global.placed_cards.remove_at(-1)
		next_button.text = "Event"
		
		
	else:
		success = true;
		game_text.text += "\n\nYou succeed in your negotiations and can build on the land!"
		text_reader.tween_property(game_text, "visible_characters", game_text.get_total_character_count(), game_text.text.length()*Global.CHAR_READ_RATE)
		next_button.text = "Build Project"
	
	
	next_button.visible = true
		
	
	


func _on_next_button_pressed() -> void:
	if success == false:
		get_tree().change_scene_to_file("res://scenes/events/EventScene.tscn")
	else:
		get_tree().change_scene_to_file("res://scenes/voting/Won.tscn")
