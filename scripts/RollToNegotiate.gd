extends Control

@onready var faces1: Node2D = $dice1/faces
@onready var faces2: Node2D = $dice2/faces

var is_rolling = false
var current_index1 = 0
var current_index2 = 0
var roll1 = 0
var roll2 = 0

func _ready() -> void:
	# dice_roll = RandomNumberGenerator.new()
	$Result.visible = false
	$Build.visible = false
	$dice1.visible = false
	$dice2.visible = false
	
	_set_start_face()
	
func _on_button_pressed() -> void:
	$RollButton.visible = false
	$GameText.text = "Rolling..."
	$dice1.visible = true
	$dice2.visible = true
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
	finished_rolling()

func finished_rolling() -> void:
	var roll = roll1 + roll2
	var total = roll + Global.votes
	$GameText.text="You rolled a: " + str(roll) + " and you had " + str(Global.votes) + " votes \n" + str(roll) + " + " + str(Global.votes) + " = " + str(total) 
	
	
	if total < 8:
		$Result.text = "You unfortunately do not succeed in negotiations,
		so you cannot build on the land right now :("
		$NextRound.visible = true
		Global.winning_card_data = null
		Global.winning_card_land = -1
		
		# remove the placed card from the grid
		# It was placed last, so we access the last item
		Global.placed_cards.remove_at(-1)
		
		
	else:
		$Result.text = "You succeed in your negotiations and 
		can build on the land!"
		$Build.visible = true
		
	
	$Result.visible = true

func _on_build_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/Won.tscn")


func _on_next_round_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/events/EventScene.tscn")
	
