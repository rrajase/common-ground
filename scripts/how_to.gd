'''
Script for the How to Play Section: HowTo.tscn
Controls which instructions show up depending on which button is clicked
'''
extends Control

# Get the nodes of each individual information panel
@onready var Title = $Label
@onready var Panel1 = $Panel/Panel
@onready var Panel2 = $Panel/Panel2
@onready var Panel3 = $Panel/Panel3
@onready var Panel4 = $Panel/Panel4
@onready var Panel5 = $Panel/Panel5
@onready var Panel6 = $Panel/Panel6
@onready var Panel7 = $Panel/Panel7

# Set the introduction as visible and everything else as invisible when first entering scene
func _ready() -> void:
	Title.visible = true
	Panel1.visible = true
	Panel2.visible = false
	Panel3.visible = false
	Panel4.visible = false
	Panel5.visible = false
	Panel6.visible = false
	Panel7.visible = false

# Go back to Main Menu
func _on_menu_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")

# Go to UI How To Scene, learn more about Game Screen
func _on_screen_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/HowTo-UI.tscn")

# Show the Objective panel, make others invisible
func _on_obj_pressed() -> void:
	Title.visible = false
	Panel1.visible = false
	Panel2.visible = true
	Panel3.visible = false
	Panel4.visible = false
	Panel5.visible = false
	Panel6.visible = false
	Panel7.visible = false

# Show the Setup panel, make others invisible
func _on_setup_pressed() -> void:
	Title.visible = false
	Panel1.visible = false
	Panel2.visible = false
	Panel3.visible = true
	Panel4.visible = false
	Panel5.visible = false
	Panel6.visible = false
	Panel7.visible = false

# Show the Round Start panel, make others invisible
func _on_start_pressed() -> void:
	Title.visible = false
	Panel1.visible = false
	Panel2.visible = false
	Panel3.visible = false
	Panel4.visible = true
	Panel5.visible = false
	Panel6.visible = false
	Panel7.visible = false

# Show the Discussion + Voting panel, make others invisible
func _on_dis_vote_pressed() -> void:
	Title.visible = false
	Panel1.visible = false
	Panel2.visible = false
	Panel3.visible = false
	Panel4.visible = false
	Panel5.visible = true
	Panel6.visible = false
	Panel7.visible = false

# Show the Building Projects panel, make others invisible
func _on_build_pressed() -> void:
	Title.visible = false
	Panel1.visible = false
	Panel2.visible = false
	Panel3.visible = false
	Panel4.visible = false
	Panel5.visible = false
	Panel6.visible = true
	Panel7.visible = false

# Show the Round End panel, make others invisible
func _on_end_pressed() -> void:
	Title.visible = false
	Panel1.visible = false
	Panel2.visible = false
	Panel3.visible = false
	Panel4.visible = false
	Panel5.visible = false
	Panel6.visible = false
	Panel7.visible = true
