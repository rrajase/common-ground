extends Control

const DATA_PATH := "res://assets/cards/event_cards/data/"
const EVENT_CARD_SCENE := preload("res://assets/cards/event_cards/EventCard.tscn")

func _ready():
	# Create a container to hold all the cards
	var grid := GridContainer.new()
	grid.columns = 3
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(grid)
	# Get all .tres files in the data folder
	var dir := DirAccess.open(DATA_PATH)
	if dir:
		dir.list_dir_begin()
		var file_name = dir.get_next()
		while file_name != "":
			if file_name.ends_with(".tres"):
				var data = load(DATA_PATH + file_name)
				if data:
					var card_instance = EVENT_CARD_SCENE.instantiate()
					grid.add_child(card_instance)
					card_instance.set_data(data)
			file_name = dir.get_next()
		dir.list_dir_end()
	else:
		push_error("Could not open directory: " + DATA_PATH)
