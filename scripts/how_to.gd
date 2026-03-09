'''
Script for the How to Play Section: HowTo.tscn
Controls which instructions show up depending on which button is clicked
'''
extends Control

# Get the nodes of each individual information panel
@onready var Title = $Label
@onready var panels_control = $Panel/PanelsControl
@onready var main_panel = $Panel/PanelsControl/MainPanel
@onready var main_text = $Panel/PanelsControl/MainPanel/Story
@onready var objective_panel = $Panel/PanelsControl/ObjectivePanel
@onready var objective_text = $Panel/PanelsControl/ObjectivePanel/ObjectiveText
@onready var game_setup_panel = $Panel/PanelsControl/GameSetupPanel
@onready var game_setup_text = $Panel/PanelsControl/GameSetupPanel/GameSetupText
@onready var round_start_panel = $Panel/PanelsControl/RoundStartPanel
@onready var round_start_text = $Panel/PanelsControl/RoundStartPanel/RoundStartText
@onready var discussion_panel = $Panel/PanelsControl/DiscussionPanel
@onready var discussion_text = $Panel/PanelsControl/DiscussionPanel/DiscussionText
@onready var build_project_panel = $Panel/PanelsControl/BuildProjectPanel
@onready var build_project_text = $Panel/PanelsControl/BuildProjectPanel/BuildProjectText
@onready var round_end_panel = $Panel/PanelsControl/RoundEndPanel
@onready var round_end_text = $Panel/PanelsControl/RoundEndPanel/RoundEndText

@onready var text_reader = main_text.create_tween()
# Set the introduction as visible and everything else as invisible when first entering scene
func _ready() -> void:
	#reset_tween
	if text_reader:
		text_reader.kill()
	main_text.visible_characters = 0
	text_reader = main_text.create_tween()
	Title.visible = true
	for child in panels_control.get_children(): 
		if child == main_panel:
			child.visible = true
		else:
			child.visible = false
	text_reader.tween_property(main_text, "visible_characters", main_text.get_total_character_count(), main_text.text.length()*Global.CHAR_READ_RATE)

# Go back to Main Menu
func _on_menu_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")

# Go to UI How To Scene, learn more about Game Screen
func _on_screen_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/HowTo-UI.tscn")

 # Show the Objective panel, make others invisible
func _on_obj_pressed() -> void:
	#reset_tween
	if text_reader:
		text_reader.kill()
	objective_text.visible_characters = 0
	text_reader = objective_text.create_tween()
	Title.visible = false
	for child in panels_control.get_children(): 
		if child == objective_panel:
			child.visible = true
		else:
			child.visible = false
	text_reader.tween_property(objective_text, "visible_characters", objective_text.get_total_character_count(), objective_text.text.length()*Global.CHAR_READ_RATE)

# Show the Setup panel, make others invisible
func _on_setup_pressed() -> void:
	#reset_tween
	if text_reader:
		text_reader.kill()
	game_setup_text.visible_characters = 0
	text_reader = game_setup_text.create_tween()
	Title.visible = false
	for child in panels_control.get_children(): 
		if child == game_setup_panel:
			child.visible = true
		else:
			child.visible = false
	text_reader.tween_property(game_setup_text, "visible_characters", game_setup_text.get_total_character_count(), game_setup_text.text.length()*Global.CHAR_READ_RATE)

# Show the Round Start panel, make others invisible
func _on_start_pressed() -> void:
	#reset_tween
	if text_reader:
		text_reader.kill()
	round_start_text.visible_characters = 0
	text_reader = round_start_text.create_tween()
	Title.visible = false
	for child in panels_control.get_children(): 
		if child == round_start_panel:
			child.visible = true
		else:
			child.visible = false
	text_reader.tween_property(round_start_text, "visible_characters", round_start_text.get_total_character_count(), round_start_text.text.length()*Global.CHAR_READ_RATE)

# Show the Discussion + Voting panel, make others invisible
func _on_dis_vote_pressed() -> void:
	#reset_tween
	if text_reader:
		text_reader.kill()
	discussion_text.visible_characters = 0
	text_reader = discussion_text.create_tween()
	Title.visible = false
	for child in panels_control.get_children(): 
		if child == discussion_panel:
			child.visible = true
		else:
			child.visible = false
	text_reader.tween_property(discussion_text, "visible_characters", discussion_text.get_total_character_count(), discussion_text.text.length()*Global.CHAR_READ_RATE)

# Show the Building Projects panel, make others invisible
func _on_build_pressed() -> void:
	#reset_tween
	if text_reader:
		text_reader.kill()
	build_project_text.visible_characters = 0
	text_reader = build_project_text.create_tween()
	Title.visible = false
	for child in panels_control.get_children(): 
		if child == build_project_panel:
			child.visible = true
		else:
			child.visible = false
	text_reader.tween_property(build_project_text, "visible_characters", build_project_text.get_total_character_count(), build_project_text.text.length()*Global.CHAR_READ_RATE)

# Show the Round End panel, make others invisible
func _on_end_pressed() -> void:
	#reset_tween
	if text_reader:
		text_reader.kill()
	round_end_text.visible_characters = 0
	text_reader = round_end_text.create_tween()
	Title.visible = false
	for child in panels_control.get_children(): 
		if child == round_end_panel:
			child.visible = true
		else:
			child.visible = false
	text_reader.tween_property(round_end_text, "visible_characters", round_end_text.get_total_character_count(), round_end_text.text.length()*Global.CHAR_READ_RATE)
