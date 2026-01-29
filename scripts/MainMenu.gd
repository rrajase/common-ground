extends Control


func _on_start_game_pressed() -> void:
	# TODO: Change to picking roles scene
	get_tree().change_scene_to_file("res://scenes/chooseRoles.tscn")


func _on_how_to_play_pressed() -> void:
	#TODO: Change to tutorial
	pass


func _on_quit_pressed() -> void:
	get_tree().quit()
