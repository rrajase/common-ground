extends Control


@onready var button = $Next
@onready var Panel1 = $Panel/Panel
@onready var Panel2 = $Panel/Panel2
@onready var Panel3 = $Panel/Panel3
@onready var Panel4 = $Panel/Panel4
@onready var Panel5 = $Panel/Panel5
@onready var Panel6 = $Panel/Panel6
@onready var Panel7 = $Panel/Panel7

var text_page = 1

func _ready() -> void:
	Panel1.visible = true
	Panel2.visible = false
	Panel3.visible = false
	Panel4.visible = false
	Panel5.visible = false
	Panel6.visible = false
	Panel7.visible = false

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
		button.text = "Back to Menu"
	else:
		get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")
