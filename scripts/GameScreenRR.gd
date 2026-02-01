extends Node2D

@onready var cardbox = get_node("Background/cardbox")
@onready var cardbox_tab = get_node("Background/cardbox/NinePatchRect/cardBoxTab")
@onready var gameboardBox = get_node("GridAnchor/GridScene")
@onready var projectCard = get_node("Background/cardBase2")
@onready var finalizeButton = get_node("Background/Button")
@onready var cancelButton = get_node("Background/Button2")
var cardbox_shown = false
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	projectCard.visible = false
	finalizeButton.visible = false
	cancelButton.visible = false

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_card_box_tab_pressed() -> void:
	projectCard.visible = false
	finalizeButton.visible = false
	cancelButton.visible = false
	
	if cardbox_shown == false: # show card panel
		var cardbox_tween = create_tween()
		var game_pos_tween = create_tween()
		var game_size_tween = create_tween()
		cardbox_tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN_OUT)
		game_pos_tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN_OUT)
		game_size_tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN_OUT)
		cardbox_tween.tween_property(cardbox, "position", Vector2(0, 500), 0.5)
		game_pos_tween.tween_property(gameboardBox, "size", Vector2(350,350), 0.5)
		game_size_tween.tween_property(gameboardBox, "position", Vector2(401,133), 0.5)
		cardbox_shown = true
	else: # hide card panel
		var cardbox_tween = create_tween()
		var game_pos_tween = create_tween()
		var game_size_tween = create_tween()
		cardbox_tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN_OUT)
		game_pos_tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN_OUT)
		game_size_tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN_OUT)
		cardbox_tween.tween_property(cardbox, "position", Vector2(0, 625), 0.5)
		game_pos_tween.tween_property(gameboardBox, "size", Vector2(475,475), 0.5)
		game_size_tween.tween_property(gameboardBox, "position", Vector2(338.5,134.5), 0.5)
		cardbox_shown = false
		


func onPress() -> void:
	_on_card_box_tab_pressed() # close the tab
	projectCard.visible = true
	finalizeButton.visible = true
	cancelButton.visible = true


func onCancel() -> void:
	_on_card_box_tab_pressed() # close the tab


func onFinalize() -> void:
	get_node("GameManager/RoundManager").start_next_turn()
	_on_card_box_tab_pressed() # close the tab
