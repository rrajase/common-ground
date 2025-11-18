extends Control

@onready var card_container = $CardHolder
var card_scene = preload("res://assets/cards/option_cards/LandOptionCard.tscn")

func _ready():
	display_cards("res://assets/cards/option_cards/data")

func display_cards(path):
	var dir = DirAccess.open(path)
	for file in dir.get_files():
		if file.ends_with(".tres"):
			var data = load(path + "/" + file)
			var card = card_scene.instantiate()
			card.set_data(data)
			card_container.add_child(card)
