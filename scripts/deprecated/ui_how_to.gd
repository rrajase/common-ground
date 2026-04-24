'''
Script for the Game Screen Explanation Scene: UIHowTo.tscn
Proceeds through different panels using the Next button
'''
extends Node2D

# Get nodes of each individual information panel
@onready var uiPanel1 = $Panel7
@onready var uiPanel2 = $Panel8
@onready var uiPanel3 = $Panel9
@onready var uiPanel4 = $Panel10
@onready var uiPanel5 = $Panel11
@onready var uiPanel6 = $Panel12
@onready var uiPanel7 = $Panel13
@onready var uiPanel8 = $Panel14
@onready var uiPanel9 = $Panel15
@onready var uiPanel10 = $Panel16
@onready var uiPanel11 = $Panel17
@onready var card = $ProjectCardScene
@onready var uiPanel12 = $Panel18
@onready var uiPanel13 = $Panel19
@onready var uiPanel14 = $Panel20

# Keep track of how many times we have hit Next
var ui_page = 1

# Start by making every panel invisible expect the first
func _ready() -> void:
	uiPanel1.visible = true
	uiPanel2.visible = false
	uiPanel3.visible = false
	uiPanel4.visible = false
	uiPanel5.visible = false
	uiPanel6.visible = false
	uiPanel7.visible = false
	uiPanel7.visible = false
	uiPanel7.visible = false
	uiPanel8.visible = false
	uiPanel9.visible = false
	uiPanel10.visible = false
	uiPanel11.visible = false
	card.visible = false
	uiPanel12.visible = false
	uiPanel13.visible = false
	uiPanel14.visible = false
		
# When Next is pressed, make proper panel visible
func _on_ui_pressed() -> void:
	# First make every panel invisible
	uiPanel1.visible = false
	uiPanel2.visible = false
	uiPanel3.visible = false
	uiPanel4.visible = false
	uiPanel5.visible = false
	uiPanel6.visible = false
	uiPanel7.visible = false
	uiPanel8.visible = false
	uiPanel9.visible = false
	uiPanel10.visible = false
	uiPanel11.visible = false
	card.visible = false
	uiPanel12.visible = false
	uiPanel13.visible = false
	uiPanel14.visible = false
	
	# Move on to next panel
	ui_page += 1
	
	# Display correct panel based on number of times Next has been pressed
	if ui_page == 2:
		uiPanel2.visible = true
	elif ui_page == 3:
		uiPanel3.visible = true
	elif ui_page == 4:
		uiPanel4.visible = true
	elif ui_page == 5:
		uiPanel5.visible = true
	elif ui_page == 6:
		uiPanel6.visible = true
	elif ui_page == 7:
		uiPanel7.visible = true
	elif ui_page == 8:
		uiPanel8.visible = true
		card.visible = true
	elif ui_page == 9:
		uiPanel9.visible = true
		card.visible = true
	elif ui_page == 10:
		uiPanel10.visible = true
		card.visible = true
	elif ui_page == 11:
		uiPanel11.visible = true
		card.visible = true
	elif ui_page == 12:
		uiPanel12.visible = true
	elif ui_page == 13:
		uiPanel13.visible = true
	elif ui_page == 14:
		uiPanel14.visible = true
	# On last click, go back to How To Play Scene
	elif ui_page == 15:
		get_tree().change_scene_to_file("res://scenes/ui/HowTo.tscn")

# If the player clicks the "Read More" link, takes you to Game Instructions Google Document
func _on_link_pressed() -> void:
	OS.shell_open("https://docs.google.com/document/d/1f232gqxmmTmEvZ2wbfLgvkZtvo_-07R5fRLP-cGMDP8/edit?usp=sharing") 
