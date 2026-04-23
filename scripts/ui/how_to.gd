'''
Script for the How to Play Section: HowTo.tscn
Controls which instructions show up depending on which button is clicked
'''
extends Control

# Get the nodes of each individual information panel
@onready var Title = $Panel/Panel/MarginContainer/VBoxContainer/Title
@onready var Text = $Panel/Panel/MarginContainer/VBoxContainer/Text

var text_reader

# Set the introduction as visible and everything else as invisible when first entering scene
func _ready() -> void:
	text_reader = Text.create_tween()
	Title.visible = true
	Text.visible_characters = 0
	Text.visible = true
	text_reader.tween_property(Text, "visible_characters", Text.get_total_character_count(), Text.text.length()*Global.CHAR_READ_RATE)

# Go back to Main Menu
func _on_menu_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/game_structure/MainMenu.tscn")

# Go to UI How To Scene, learn more about Game Screen
#func _on_screen_pressed() -> void:
#	get_tree().change_scene_to_file("res://scenes/HowTo-UI.tscn")

# Change text to show Objective
func _on_obj_pressed() -> void:
	if text_reader:
		text_reader.kill()
		text_reader = Text.create_tween()
	Text.visible_characters = 0
	Title.text = "Objective"
	Text.text = "Build projects to beat your fellow players by the end of 4 rounds. However, if any of the four metrics (environment, economy, community wellbeing, farmer land value) are below their threshold  by the end of the game...\nEVERYBODY LOSES!"
	#Text.add_theme_font_size_override("font_size", 40)
	text_reader.tween_property(Text, "visible_characters", Text.get_total_character_count(), Text.text.length()*Global.CHAR_READ_RATE)

# Change text to show Setup
func _on_setup_pressed() -> void:
	if text_reader:
		text_reader.kill()
		text_reader = Text.create_tween()
	Text.visible_characters = 0
	Title.text = "Game Setup"
	Text.text = "Assign one player to be the Facilitator to control and click on the game device.\n\nOnce you begin the game, each player will be assigned a role: Environmentalist, Community Leader, Local Farmer, or Green Economist."
	#Text.add_theme_font_size_override("font_size", 40)
	text_reader.tween_property(Text, "visible_characters", Text.get_total_character_count(), Text.text.length()*Global.CHAR_READ_RATE)

# Change text to Round Start
func _on_start_pressed() -> void:
	if text_reader:
		text_reader.kill()
		text_reader = Text.create_tween()
	Text.visible_characters = 0
	Title.text = "Round Start"
	Text.text = "The players start the game with a collective fund of 100 coins.\nEach round begins with every player taking a turn to propose a project. Players do this by selecting a project card and dragging it to the plot of land they want to place it on.\nA player may also choose to abstain rather than propose. Note that only projects built on the Local Farmer's Land effect the land value metric."
	#Text.add_theme_font_size_override("font_size", 34)
	text_reader.tween_property(Text, "visible_characters", Text.get_total_character_count(), Text.text.length()*Global.CHAR_READ_RATE)

# Change text to Discussion + Voting
func _on_dis_vote_pressed() -> void:
	if text_reader:
		text_reader.kill()
		text_reader = Text.create_tween()
	Text.visible_characters = 0
	Title.text = "Discussion and Voting"
	Text.text = "Once everyone has made a proposal, the players are given two minutes to discuss. This is the time for each player to defend their choice or negotiate.\n\nAfterwards, a vote is held.\nWhichever project has the most votes wins and is subsequentially built."
	#Text.add_theme_font_size_override("font_size", 36)
	text_reader.tween_property(Text, "visible_characters", Text.get_total_character_count(), Text.text.length()*Global.CHAR_READ_RATE)

# Change text to Building Projects
func _on_build_pressed() -> void:
	if text_reader:
		text_reader.kill()
		text_reader = Text.create_tween()
	Text.visible_characters = 0
	Title.text = "Building a Project"
	Text.text = "If the winning project is placed on Big Agriculture and Co. land, it requires negotiations to build.\nNegotiations are held via summing up the votes and the roll of 2 dice. If negotiations fail (i.e. the sum is less than 7), the option cannot be built and the round continues without building.\n\nFor example: If 3 people voted for the project, a dice roll of at least 4 would be needed to built it."
	#Text.add_theme_font_size_override("font_size", 30)
	text_reader.tween_property(Text, "visible_characters", Text.get_total_character_count(), Text.text.length()*Global.CHAR_READ_RATE)

# Change text to Events
func _on_end_pressed() -> void:
	if text_reader:
		text_reader.kill()
		text_reader = Text.create_tween()
	Text.visible_characters = 0
	Title.text = "Round End"
	Text.text = "The round ends with a random natural event: drought, flood, or heatwave.\nAfter that, the effects from the unrepurposed land, built projects, and latest event are added up. Each round, previously built projects will provide a metric boost, as well. The collective fund and metrics are then updated accordingly.\n\nNow the next round can begin!"
	#Text.add_theme_font_size_override("font_size", 30)
	text_reader.tween_property(Text, "visible_characters", Text.get_total_character_count(), Text.text.length()*Global.CHAR_READ_RATE)

# Open link to UCS MLRP page 
func _on_learn_pressed() -> void:
	OS.shell_open("https://www.ucs.org/resources/guiding-californias-land-transitions-toward-justice-and-equity")
