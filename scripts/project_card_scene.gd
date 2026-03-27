extends Control

var park_resource = preload("res://assets/cards/option_cards/data/GreenAreasParks.tres")
var basin_resource = preload("res://assets/cards/option_cards/data/StormwaterBasin.tres")
var water_resource = preload("res://assets/cards/option_cards/data/WaterTreatmentFacility.tres")
var wetland_resource = preload("res://assets/cards/option_cards/data/WetlandRestoration.tres")
var solar_resource = preload("res://assets/cards/option_cards/data/SolarPanelsEnergyStorage.tres")
@onready var proj_name = $cardBase/MarginContainer/VBoxContainer/projectName #get_node("cardBase/projectName")
@onready var picture = $cardBase/MarginContainer/VBoxContainer/picture #get_node("cardBase/pictureFrame/picture")
@onready var protBox = $cardBase/MarginContainer/VBoxContainer/protectionBox #get_node("cardBase/protectionBox/protectionLabel")
@onready var prot = $cardBase/MarginContainer/VBoxContainer/protectionBox/protectionLabel #get_node("cardBase/protectionBox/protectionLabel")
@onready var env = $cardBase/MarginContainer/VBoxContainer/MetricContainer/metricsBoxes/envBox/MarginContainer/HBoxContainer/envLabel #get_node("cardBase/metricsContainer/envBox/Label")
@onready var comm = $cardBase/MarginContainer/VBoxContainer/MetricContainer/metricsBoxes/commBox/MarginContainer/HBoxContainer/commLabel #get_node("cardBase/metricsContainer/commBox/Label")
@onready var econ = $cardBase/MarginContainer/VBoxContainer/MetricContainer/metricsBoxes/econBox/MarginContainer/HBoxContainer/econLabel #get_node("cardBase/metricsContainer/econBox/Label")
@onready var land = $cardBase/MarginContainer/VBoxContainer/MetricContainer/metricsBoxes/landBox/MarginContainer/HBoxContainer/landLabel #get_node("cardBase/metricsContainer/landBox/Label")
@onready var desc = $cardBase/MarginContainer/VBoxContainer/desc #get_node("cardBase/desc")
@onready var cost = $cardBase/MarginContainer/VBoxContainer/CostAndLink/costCircle/costLabel #get_node("cardBase/costCircle/costLabel")
@onready var link = $cardBase/MarginContainer/VBoxContainer/CostAndLink/LinkButton #get_node("cardBase/LinkButton")
@onready var sizeLabel = $cardBase/MarginContainer/VBoxContainer/picture/sizeBox/size

var current_card_data: LandOptionCardData

func _on_link_button_pressed() -> void:
	OS.shell_open("https://sustainablestormwater.org/2009/05/28/stormwater-101-detention-and-retention-basins/") # Replace with function body.

func populate(card_data: LandOptionCardData) -> void:
	current_card_data = card_data
	# Populate the ProjectCard display
	proj_name.text = card_data.name
	picture.texture = card_data.image
	highlight_image(picture)
	if card_data.grid_size == Vector2i(2,2):
		sizeLabel.text = "2x2"
	elif card_data.grid_size == Vector2i(2,1):
		sizeLabel.text = "2x1"
	elif card_data.grid_size == Vector2i(1,1):
		sizeLabel.text = "1x1"
	else:
		sizeLabel.text = "?x?"
	if card_data.protection:
		prot.text = card_data.protection + " protection"
		protBox.modulate.a = 1
	else:
		protBox.modulate.a = 0
	comm.text = str(card_data.comm)
	env.text = str(card_data.env)
	econ.text = str(card_data.econ)
	land.text = str(card_data.land_value)
	desc.text = card_data.description
	cost.text = str(card_data.cost)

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
