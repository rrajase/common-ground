extends Control

@export var grid_scene : GridScene

@onready var homePopup = $HomePopup
@onready var soundPopup = $SoundPopup
@onready var musicToggle = $SoundPopup/Panel/MarginContainer/VBoxContainer/Music/Button
@onready var musicToggleChecked = $SoundPopup/Panel/MarginContainer/VBoxContainer/Music/Button/Base/MarginContainer/Checked
@onready var soundToggle = $SoundPopup/Panel/MarginContainer/VBoxContainer/Sound/Button
@onready var soundToggleChecked = $SoundPopup/Panel/MarginContainer/VBoxContainer/Sound/Button/Base/MarginContainer/Checked
@onready var voiceoverToggle = $SoundPopup/Panel/MarginContainer/VBoxContainer/Voiceover/Button
@onready var voiceoverToggleChecked = $SoundPopup/Panel/MarginContainer/VBoxContainer/Voiceover/Button/Base/MarginContainer/Checked
@onready var howToPopup = $HowTo

var layer_highlighter : LayerHighlighter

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

	mouse_filter = MOUSE_FILTER_IGNORE
	if not grid_scene:
		return
	layer_highlighter = grid_scene.get_node("LayerHighlighter")
	if not layer_highlighter:
		push_error("MenuButtons: No LayerHighlighter found")
		

# HOME BUTTON
func _on_home_button_pressed() -> void:
	mouse_filter = MOUSE_FILTER_STOP
	if layer_highlighter:
		layer_highlighter.set_hover_enabled(false)
	# show popup
	homePopup.visible = true
	homePopup.pivot_offset = homePopup.size / 2
	homePopup.scale = Vector2(0.5, 0.5) # start smaller
	var tween = create_tween()
	tween.tween_property(homePopup, "scale", Vector2(1, 1), 0.3)\
		.set_trans(Tween.TRANS_BACK)\
		.set_ease(Tween.EASE_OUT)

func _on_home_cancel_pressed() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	if layer_highlighter:
		layer_highlighter.set_hover_enabled(true)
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

func _on_go_home_pressed() -> void:
	# reset game globals
	if layer_highlighter:
		layer_highlighter.set_hover_enabled(false)
	if get_tree().current_scene.name == "MainMenu":
		_on_home_cancel_pressed()
		return
	Global.playAgain()
	#get_tree().change_scene_to_file("res://scenes/game_structure/MainMenu.tscn")


# HELP BUTTON

func _on_help_button_pressed() -> void:
	if layer_highlighter:
		layer_highlighter.set_hover_enabled(false)
	howToPopup.visible = true

func _on_how_to_back_button_pressed() -> void:
	if layer_highlighter:
		layer_highlighter.set_hover_enabled(true)
	howToPopup.visible = false


# SOUND SETTINGS BUTTON
func _on_settings_button_pressed() -> void:
	mouse_filter = MOUSE_FILTER_STOP
	if layer_highlighter:
		layer_highlighter.set_hover_enabled(false)
	soundPopup.visible = true
	soundPopup.pivot_offset = soundPopup.size / 2
	soundPopup.scale = Vector2(0.5, 0.5) # start smaller
	var tween = create_tween()
	tween.tween_property(soundPopup, "scale", Vector2(1, 1), 0.3)\
		.set_trans(Tween.TRANS_BACK)\
		.set_ease(Tween.EASE_OUT)

func _on_sound_exit_pressed() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	if layer_highlighter:
		layer_highlighter.set_hover_enabled(true)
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

func _on_music_toggle_pressed() -> void:
	if musicToggle.button_pressed == true:
		AudioManager.play("button_click")
		musicToggleChecked.visible = true
		if AudioManager.current_music:
			AudioManager.current_music.volume_db = 0
	else:
		AudioManager.play("button_click_back")
		musicToggleChecked.visible = false
		if AudioManager.current_music:
			AudioManager.current_music.volume_db = -80.0
	
	AudioManager.MUSIC_ON = musicToggle.button_pressed

func _on_sound_toggle_pressed() -> void:
	if soundToggle.button_pressed == true:
		AudioManager.play("button_click")
		soundToggleChecked.visible = true
	else:
		AudioManager.play("button_click_back")
		AudioManager.stop_sfx()
		soundToggleChecked.visible = false
		
	AudioManager.SFX_ON = soundToggle.button_pressed

func _on_voiceover_toggle_pressed() -> void:
	if voiceoverToggle.button_pressed == true:
		AudioManager.play("button_click")
		voiceoverToggleChecked.visible = true
		#AudioManager.MUSIC_ON = true
	else:
		AudioManager.play("button_click_back")
		AudioManager.stop_vo()
		voiceoverToggleChecked.visible = false
	
	AudioManager.VO_ON = voiceoverToggle.button_pressed
