'''
Script for the Main Menu Scene: MainMenu.tscn
Adds functionality for each button
'''
extends Control

func _ready() -> void:
	AudioManager.play_music(AudioManager.MENU_MUSIC, false)

# Starts the game by moving to the Exposition scene
func _on_start_game_pressed() -> void:
	AudioManager.play("button_click")
	AudioManager.turn_music_down()
	AudioManager.play_music(AudioManager.SUMMARY_MUSIC)
	get_tree().change_scene_to_file("res://scenes/exposition/Exposition.tscn")

# Moves to the How To Play Scene
func _on_how_to_play_pressed() -> void:
	AudioManager.play("button_click")
	get_tree().change_scene_to_file("res://scenes/ui/HowTo.tscn")

# Closes the game window
func _on_quit_pressed() -> void:
	get_tree().quit()

# open link to UCS MLRP landing page
func _on_learn_more_pressed() -> void:
	OS.shell_open("https://www.ucs.org/resources/guiding-californias-land-transitions-toward-justice-and-equity")
