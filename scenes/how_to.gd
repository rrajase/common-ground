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
		get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")
