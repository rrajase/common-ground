extends Button

@onready var proj_name = $cardBase/MarginContainer/VBoxContainer/projectName
@onready var picture = $cardBase/MarginContainer/VBoxContainer/picture
@onready var cost = $cardBase/MarginContainer/VBoxContainer/costCircle/cost
var park_resource = preload("res://assets/cards/option_cards/data/GreenAreasParks.tres")
var basin_resource = preload("res://assets/cards/option_cards/data/StormwaterBasin.tres")
var water_resource = preload("res://assets/cards/option_cards/data/WaterTreatmentFacility.tres")
var wetland_resource = preload("res://assets/cards/option_cards/data/WetlandRestoration.tres")
var solar_resource = preload("res://assets/cards/option_cards/data/SolarPanelsEnergyStorage.tres")


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

func populate(card_data: LandOptionCardData) -> void:
	if proj_name:
		proj_name.text = card_data.name
	if cost:
		cost.text = str(card_data.cost)
	if picture and card_data.image:
		picture.texture = card_data.image
	if card_data.grid_size == Vector2i(2,2):
		picture.size = Vector2(62,62)
		picture.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		picture.size_flags_vertical = Control.SIZE_EXPAND | Control.SIZE_FILL
		#picture.position = Vector2(-5,-5)
	elif card_data.grid_size == Vector2i(2,1):
		picture.size = Vector2(100,48)
		picture.size_flags_horizontal = Control.SIZE_FILL
		picture.size_flags_vertical = Control.SIZE_EXPAND | Control.SIZE_SHRINK_CENTER
		#picture.position = Vector2(-20,5)
	else:
		picture.size = Vector2(48,48)
		picture.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		picture.size_flags_vertical = Control.SIZE_EXPAND | Control.SIZE_SHRINK_CENTER
		#picture.position = Vector2(5,5)
	highlight_image(picture)

# draw a brown border around input image
func highlight_image(img: TextureRect) -> void:
	img.queue_redraw()
	img.draw.connect(func():
		var rect = Rect2(Vector2.ZERO, img.size)
		img.draw_rect(rect, "#810E0E", false, 3))


func _on_park_button_pressed() -> void:
	populate(park_resource)
func _on_basin_button_pressed() -> void:
	populate(basin_resource)
func _on_water_button_pressed() -> void:
	populate(water_resource)
func _on_wetland_button_pressed() -> void:
	populate(wetland_resource)
func _on_solar_button_pressed() -> void:
	populate(solar_resource)
