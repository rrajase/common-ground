extends Node2D

var card_ui_scene = preload("res://assets/cards/option_cards/LandOptionCard.tscn")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	#spawn_card(Vector2(500,300))
	#spawn_card(Vector2(-500,300))
	spawn_ui_card(Vector2(500,300))
	#spawn_card(Vector2(500,300), preload("res://assets/map/tiles/Temp_SWBasin.png"))
	#spawn_card(Vector2(-700,200), preload("res://assets/map/tiles/Temp_Rangeland.png"))

func spawn_ui_card(pos):
	var path = "res://assets/cards/option_cards/data"
	var dir = DirAccess.open(path)
	var file = dir.get_files()[0]
	if file.ends_with(".tres"):
		var data = load(path + "/" + file)
		var card = card_ui_scene.instantiate()
		card.set_data(data)
		card.global_position = pos
		card.z_index = 1000
			
