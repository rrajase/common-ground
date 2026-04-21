extends Control

@onready var homePopup = $HomePopup
@onready var soundPopup = $SoundPopup
@onready var musicToggle = $SoundPopup/Panel/MarginContainer/VBoxContainer/Music/Button
@onready var musicToggleChecked = $SoundPopup/Panel/MarginContainer/VBoxContainer/Music/Button/Base/MarginContainer/Checked
@onready var soundToggle = $SoundPopup/Panel/MarginContainer/VBoxContainer/Sound/Button
@onready var soundToggleChecked = $SoundPopup/Panel/MarginContainer/VBoxContainer/Sound/Button/Base/MarginContainer/Checked
@onready var voiceoverToggle = $SoundPopup/Panel/MarginContainer/VBoxContainer/Voiceover/Button
@onready var voiceoverToggleChecked = $SoundPopup/Panel/MarginContainer/VBoxContainer/Voiceover/Button/Base/MarginContainer/Checked

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# set music toggles
	if AudioManager.MUSIC_ON == true:
		musicToggleChecked.visible = true
	else:
		musicToggleChecked.visible = false
	if AudioManager.SFX_ON == true:
		soundToggleChecked.visible = true
	else:
		soundToggleChecked.visible = false
	if AudioManager.VO_ON == true:
		voiceoverToggleChecked.visible = true
	else:
		voiceoverToggleChecked.visible = false


func _on_home_button_pressed() -> void:
	# show popup
	homePopup.visible = true
	# disable land hover highlighting
	# TODO DISABLE HIHGLIGHING
	# bouncing animation
	homePopup.pivot_offset = homePopup.size / 2
	homePopup.scale = Vector2(0.5, 0.5) # start smaller
	var tween = create_tween()
	tween.tween_property(homePopup, "scale", Vector2(1, 1), 0.3)\
		.set_trans(Tween.TRANS_BACK)\
		.set_ease(Tween.EASE_OUT)
func _on_home_cancel_pressed() -> void:
	# bouncing animation
	var tween = create_tween()
	tween.tween_property(homePopup, "scale", Vector2(0.5, 0.5), 0.3)\
		.set_trans(Tween.TRANS_BACK)\
		.set_ease(Tween.EASE_IN)
	# hide popup after animation
	tween.tween_callback(func():
		homePopup.visible = false
		homePopup.scale = Vector2(1, 1) # reset for next open
	)
	# enable land hover highlighting
	# TODO ENABLE HIHGLIGHING

func _on_go_home_pressed() -> void:
	# reset game globals
	Global.playAgain()
	#get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")


func _on_settings_button_pressed() -> void:
	soundPopup.visible = true
	# disable land hover highlighting
	# TODO DISABLE HIHGLIGHING
	# bounching animation
	soundPopup.pivot_offset = soundPopup.size / 2
	soundPopup.scale = Vector2(0.5, 0.5) # start smaller
	var tween = create_tween()
	tween.tween_property(soundPopup, "scale", Vector2(1, 1), 0.3)\
		.set_trans(Tween.TRANS_BACK)\
		.set_ease(Tween.EASE_OUT)
func _on_sound_exit_pressed() -> void:
	#soundPopup.visible = false
	# bouncing animation
	var tween = create_tween()
	tween.tween_property(soundPopup, "scale", Vector2(0.5, 0.5), 0.3)\
		.set_trans(Tween.TRANS_BACK)\
		.set_ease(Tween.EASE_IN)
	# hide popup after animation
	tween.tween_callback(func():
		soundPopup.visible = false
		soundPopup.scale = Vector2(1, 1) # reset for next open
	)
	# enable land hover highlighting
	# TODO ENABLE HIHGLIGHING

func _on_music_toggle_pressed() -> void:
	if AudioManager.MUSIC_ON == true:
		musicToggleChecked.visible = false
		AudioManager.MUSIC_ON = false
	else:
		musicToggleChecked.visible = true
		AudioManager.MUSIC_ON = true
		
func _on_sound_toggle_pressed() -> void:
	if AudioManager.SFX_ON == true:
		soundToggleChecked.visible = false
		AudioManager.SFX_ON = false
	else:
		soundToggleChecked.visible = true
		AudioManager.SFX_ON = true
	
func _on_voiceover_toggle_pressed() -> void:
	if AudioManager.VO_ON == true:
		voiceoverToggleChecked.visible = false
		AudioManager.VO_ON = false
	else:
		voiceoverToggleChecked.visible = true
		AudioManager.VO_ON = true
	
