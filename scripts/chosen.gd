'''
Script for scenes/chosen.tscn
The initial screen showing assigned roles, with options to procede or reassign
'''
extends Control


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	## Getting the font for text
	var font = load("res://assets/fonts/Tomorrow/Tomorrow-Bold.ttf")
	
	## Generate a random number 1-24 to randomly assign each 4 roles
	var n = randi_range(0,23)
	
	## Get the node of each player's icon and name
	var player1 = get_node("Panel/Panel/Panel2/Panel5/Sprite2D")
	var player1Lab = get_node("Panel/Panel/Panel2/Panel5/Label")
	var player2 = get_node("Panel/Panel/Panel2/Panel4/Sprite2D")
	var player2Lab = get_node("Panel/Panel/Panel2/Panel4/Label")
	var player3 = get_node("Panel/Panel/Panel2/Panel3/Sprite2D")
	var player3Lab = get_node("Panel/Panel/Panel2/Panel3/Label")
	var player4 = get_node("Panel/Panel/Panel2/Panel2/Sprite2D")
	var player4Lab = get_node("Panel/Panel/Panel2/Panel2/Label")
	
	# Set fonts
	player1Lab.add_theme_font_override("font", font)
	player2Lab.add_theme_font_override("font", font)
	player3Lab.add_theme_font_override("font", font)
	player4Lab.add_theme_font_override("font", font)
	
	# Based on RNG results, Assign Player 1
	if n < 6:
<<<<<<< HEAD
		Global.player1 = "Comm" # Set Player 1's role globally
		player1.texture = preload("res://assets/cards/role_cards/comm.svg") # Set Player 1's icon
		player1Lab.text = "Community Leader" # Set the text of Player 1's name
=======
		Global.player1 = "Comm"
		player1.texture = preload("res://assets/v1-pixel-art/player-comm.png")
		player1Lab.text = "Community Leader"	
>>>>>>> 5f40d3d3ac6236fa84aae33a427a872eab26058e
	elif n < 12:
		Global.player1 = "Econ"
		player1.texture = preload("res://assets/v1-pixel-art/player-econ.png")
		player1Lab.text = "Green Economist"
	elif n < 18:
		Global.player1 = "Env"
		player1.texture = preload("res://assets/v1-pixel-art/player-env.png")
		player1Lab.text = "Environmentalist"
	else:
		Global.player1 = "Farm"
		player1.texture = preload("res://assets/v1-pixel-art/player-farmer.png")
		player1Lab.text = "Local Farmer"
		
	# Based on RNG results, Assign Player 2
	if n in [0,1,14,15,20,21]:
<<<<<<< HEAD
		Global.player2 = "Econ" # Set Player 2's role globally
		player2.texture = preload("res://assets/cards/role_cards/econ.svg")  # Set Player 2's icon
		player2Lab.text = "Green Economist" # Set the text of Player 2's name
=======
		Global.player2 = "Econ"
		player2.texture = preload("res://assets/v1-pixel-art/player-econ.png")
		player2Lab.text = "Green Economist"
>>>>>>> 5f40d3d3ac6236fa84aae33a427a872eab26058e
	elif n in [2,3,8,9,22,23]:
		Global.player2 = "Env"
		player2.texture = preload("res://assets/v1-pixel-art/player-env.png")
		player2Lab.text = "Environmentalist"
	elif n in [4,5,10,11,16,17]:
		Global.player2 = "Farm"
		player2.texture = preload("res://assets/v1-pixel-art/player-farmer.png")
		player2Lab.text = "Local Farmer"
	else:
		Global.player2 = "Comm"
		player2.texture = preload("res://assets/v1-pixel-art/player-comm.png")
		player2Lab.text = "Community Leader"
		
	# Based on RNG results, Assign Player 3
	if n in [0,5,6,11,19,21]:
<<<<<<< HEAD
		Global.player3 = "Env" # Set Player 3's role globally
		player3.texture = preload("res://assets/cards/role_cards/env.svg") # Set Player 3's icon
		player3Lab.text = "Environmentalist" # Set the text of Player 3's name
=======
		Global.player3 = "Env"
		player3.texture = preload("res://assets/v1-pixel-art/player-env.png")
		player3Lab.text = "Environmentalist"
>>>>>>> 5f40d3d3ac6236fa84aae33a427a872eab26058e
	elif n in [1,3,7,9,13,15]:
		Global.player3 = "Farm"
		player3.texture = preload("res://assets/v1-pixel-art/player-farmer.png")
		player3Lab.text = "Local Farmer"
	elif n in [8,10,14,16,20,22]:
		Global.player3 = "Comm"
		player3.texture = preload("res://assets/v1-pixel-art/player-comm.png")
		player3Lab.text = "Community Leader"
	else:
		Global.player3 = "Econ"
		player3.texture = preload("res://assets/v1-pixel-art/player-econ.png")
		player3Lab.text = "Green Economist"
		
	# Based on RNG results, Assign Player 4
	if n in [0,2,6,8,12,14]:
<<<<<<< HEAD
		Global.player4 = "Farm" # Set Player 4's role globally
		player4.texture = preload("res://assets/cards/role_cards/farm.svg") # Set Player 4's icon
		player4Lab.text = "Local Farmer" # Set the text of Player 3's name
=======
		Global.player4 = "Farm"
		player4.texture = preload("res://assets/v1-pixel-art/player-farmer.png")
		player4Lab.text = "Local Farmer"
>>>>>>> 5f40d3d3ac6236fa84aae33a427a872eab26058e
	elif n in [9,11,15,17,21,23]:
		Global.player4 = "Comm"
		player4.texture = preload("res://assets/v1-pixel-art/player-comm.png")
		player4Lab.text = "Community Leader"
	elif n in [3,5,13,16,19,22]:
		Global.player4 = "Econ"
		player4.texture = preload("res://assets/v1-pixel-art/player-econ.png")
		player4Lab.text = "Green Economist"
	else:
		Global.player4 = "Env"
		player4.texture = preload("res://assets/v1-pixel-art/player-env.png")
		player4Lab.text = "Environmentalist"


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_roll_again() -> void:
	# If player's choose to roll again, change to previous scene
	get_tree().change_scene_to_file("res://scenes/rolling.tscn")

func on_play() -> void:
	# Otherwise, proceed to role description scene
	get_tree().change_scene_to_file("res://scenes/description.tscn")
