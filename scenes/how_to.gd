extends Control


@onready var button = $Next
@onready var Panel1 = $Panel/Panel
@onready var Panel2 = $Panel/Panel2
@onready var Panel3 = $Panel/Panel3
@onready var Panel4 = $Panel/Panel4
@onready var Panel5 = $Panel/Panel5
@onready var Panel6 = $Panel/Panel6
@onready var Panel7 = $Panel/Panel7
@onready var ui = $GameScreen2
@onready var uiPanel1 = $GameScreen2/Panel7
@onready var uiPanel2 = $GameScreen2/Panel8
@onready var uiPanel3 = $GameScreen2/Panel9
@onready var uiPanel4 = $GameScreen2/Panel10
@onready var uiPanel5 = $GameScreen2/Panel11
@onready var uiPanel6 = $GameScreen2/Panel12
@onready var uiPanel7 = $GameScreen2/Panel13
@onready var uiPanel8 = $GameScreen2/Panel14
@onready var uiPanel9 = $GameScreen2/Panel15
@onready var uiPanel10 = $GameScreen2/Panel16
@onready var uiPanel11 = $GameScreen2/Panel17
@onready var card = $GameScreen2/ProjectCardScene
@onready var uiPanel12 = $GameScreen2/Panel18
@onready var uiPanel13 = $GameScreen2/Panel19
@onready var uiPanel14 = $GameScreen2/Panel20

var text_page = 1
var ui_page = 0

func _ready() -> void:
	Panel1.visible = true
	Panel2.visible = false
	Panel3.visible = false
	Panel4.visible = false
	Panel5.visible = false
	Panel6.visible = false
	Panel7.visible = false
	ui.visible = false
	uiPanel1.visible = false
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

func _on_next_pressed() -> void:
	Panel1.visible = false
	Panel2.visible = false
	Panel3.visible = false
	Panel4.visible = false
	Panel5.visible = false
	Panel6.visible = false
	Panel7.visible = false
	
	text_page += 1
	
	if text_page == 2:
		Panel2.visible = true
	elif text_page == 3:
		Panel3.visible = true
	elif text_page == 4:
		Panel4.visible = true
	elif text_page == 5:
		Panel5.visible = true
	elif text_page == 6:
		Panel6.visible = true
	elif text_page == 7:
		Panel7.visible = true
		button.text = "See Game Screen"
	else:
		ui.visible = true
		uiPanel1.visible = true
		ui_page += 1
		
func _on_ui_pressed() -> void:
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
	
	ui_page += 1
	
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
	elif ui_page == 15:
		get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")


func _on_link_pressed() -> void:
	OS.shell_open("https://docs.google.com/document/d/1f232gqxmmTmEvZ2wbfLgvkZtvo_-07R5fRLP-cGMDP8/edit?usp=sharing") 
