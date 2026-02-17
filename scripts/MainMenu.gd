extends Control


func _on_start_game_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/Exposition.tscn")


func _on_how_to_play_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/HowTo.tscn")


func _on_quit_pressed() -> void:
	get_tree().quit()
