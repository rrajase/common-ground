extends Control

func _on_back_to_voting_pressed() -> void:
	Global.winning_card_data = null
	get_tree().change_scene_to_file("res://scenes/events/EventScene.tscn")
