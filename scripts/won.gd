extends Control

@onready var winning_card = $Container/ProposalDetailCard

func _ready() -> void:
	var card_data = Global.winning_card_data
	winning_card.populate(card_data)

	#get_tree().change_scene_to_file("res://scenes/Summary.tscn")


func _on_summary_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/events/EventScene.tscn")
