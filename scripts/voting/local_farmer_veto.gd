extends Control


func _on_veto_pressed() -> void:
	Global.winning_card_data = null
	get_tree().change_scene_to_file("res://scenes/events/EventScene.tscn")


func _on_build_project_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/voting/Won.tscn")
