extends Control

var card_scene = preload("res://scenes/grid/BoardIcon.tscn")
@onready var grid_scene = $GridScene

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# very temp location spawning. when the card ui is in, we will just spawn it on top of the card
	#grid_scene.spawn_card(Vector2(200, 400), preload("res://assets/lv-art/basin-120x120.JPG"))
	pass
