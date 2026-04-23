extends Node2D

@onready var gridscene = $GridScene
@onready var landOptionCardScene = $TestLandOptionCardScene

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	landOptionCardScene.spawn_ui_card(0, "res://assets/cards/option_cards/data", gridscene)
