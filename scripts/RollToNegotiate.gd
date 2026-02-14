extends Control

var dice_roll = RandomNumberGenerator.new()

func _ready() -> void:
	dice_roll = RandomNumberGenerator.new()
	$Result.visible = false
	$Build.visible = false
	
func _on_button_pressed() -> void:
	$RollButton.visible = false
	$GameText.text = "Rolling..."
	await get_tree().create_timer(2).timeout
	dice_roll.randomize()
	var roll = dice_roll.randi_range(1, 12)
	var total = roll + Global.votes
	$GameText.text="You rolled a: " + str(roll) + " and you had " + str(Global.votes) + " votes \n" + str(roll) + " + " + str(Global.votes) + " = " + str(total) 
	
	
	if total < 8:
		$Result.text = "You unfortunately do not succeed in negotiations,
		so you cannot build on the land right now :("
		$NextRound.visible = true
		Global.winning_card_data = null
		Global.winning_card_land = -1
		
	else:
		$Result.text = "You succeed in your negotiations and 
		can build on the land!"
		$Build.visible = true
		
	
	$Result.visible = true


func _on_build_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/Won.tscn")


func _on_next_round_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/events/EventScene.tscn")
