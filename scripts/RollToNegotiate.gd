extends Control

var dice_roll = RandomNumberGenerator.new()

func _ready() -> void:
	$Result.visible = false
	$Build.visible = false
	$NextRound.visible = false

func _on_button_pressed() -> void:
	$RollButton.visible = false
	$GameText.text = "Rolling..."
	await get_tree().create_timer(2).timeout
	dice_roll.randomize()
	var roll = dice_roll.randi_range(1, 12)
	$GameText.text="You rolled a: " + str(roll)
	#TODO: Add votes
	
	
	if roll < 8:
		$Result.text = "You unfortunately do not succeed in negotiations,
		so you cannot build on the land right now :("
		$NextRound.visible = true
	else:
		$Result.text = "You succeed in your negotiations and 
		can build on the land!"
		$Build.visible = true
	
	$Result.visible = true
