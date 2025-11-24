extends Control

@onready var card_container = $CardHolder
var card_ui_scene = preload("res://scenes/LandOptionCard.tscn")

func _ready():
	#display_cards("res://assets/cards/option_cards/data")
	card_container.global_position = Vector2(-950, -500)

func display_cards(path):
	var dir = DirAccess.open(path)
	for file in dir.get_files():
		if file.ends_with(".tres"):
			var data = load(path + "/" + file)
			var card = card_ui_scene.instantiate()
			card.set_data(data)
			card.z_index = 1000
			card_container.add_child(card)

func spawn_ui_card(index, path, grid_scene = null):
	#TODO: add index check and null checking
	var dir = DirAccess.open(path)
	var file = dir.get_files()[index]
	if file.ends_with(".tres"):
		var data = load(path + "/" + file)
		var card = card_ui_scene.instantiate()
		card.set_data(data, grid_scene)
		card.z_index = 1000
		card_container.add_child(card)
