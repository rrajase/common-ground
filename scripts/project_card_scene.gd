extends Control

var park_resource = preload("res://assets/cards/option_cards/data/GreenAreasParks.tres")
var basin_resource = preload("res://assets/cards/option_cards/data/StormwaterBasin.tres")
@onready var proj_name = get_node("cardBase/MarginContainer/VBoxContainer/projectName")
@onready var picture = get_node("cardBase/MarginContainer/VBoxContainer/picture")
@onready var prot = get_node("cardBase/MarginContainer/VBoxContainer/protectionBox/protectionLabel")
@onready var env = get_node("cardBase/MarginContainer/VBoxContainer/MetricContainer/metricsBoxes/envBox/MarginContainer/HBoxContainer/Label")
@onready var comm = get_node("cardBase/MarginContainer/VBoxContainer/MetricContainer/metricsBoxes/commBox/MarginContainer/HBoxContainer/Label2")
@onready var econ = get_node("cardBase/MarginContainer/VBoxContainer/MetricContainer/metricsBoxes/econBox/MarginContainer/HBoxContainer/Label")
@onready var land = get_node("cardBase/MarginContainer/VBoxContainer/MetricContainer/metricsBoxes/landBox/MarginContainer/HBoxContainer/Label2")
@onready var desc = get_node("cardBase/MarginContainer/VBoxContainer/desc")
@onready var cost = get_node("cardBase/MarginContainer/VBoxContainer/CostAndLink/costCircle/costLabel")
@onready var link = get_node("cardBase/MarginContainer/VBoxContainer/CostAndLink/LinkButton")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_link_button_pressed() -> void:
	OS.shell_open("https://sustainablestormwater.org/2009/05/28/stormwater-101-detention-and-retention-basins/") # Replace with function body.


func populate(card_data: LandOptionCardData) -> void:
	# Hide all other cardBase variants so only cardBase is visible
	for child in get_children():
		if child.name != "cardBase" and child.name.begins_with("cardBase"):
			child.visible = false
	get_node("cardBase").visible = true

	proj_name.text = card_data.name
	picture.texture = card_data.image
	if card_data.protection:
		prot.text = card_data.protection + " protection"
	else:
		prot.text = "no protection"
	env.text = str(card_data.env)
	comm.text = str(card_data.comm)
	econ.text = str(card_data.econ)
	land.text = str(card_data.land_value)
	desc.text = card_data.description
	cost.text = str(card_data.cost)

func _on_park_button_pressed() -> void:
	var resource = park_resource
	proj_name.text = resource.name
	picture.texture = resource.image
	prot.text = resource.protection + " protection"
	env.text = str(resource.env)
	comm.text = str(resource.comm)
	econ.text = str(resource.econ)
	land.text = str(resource.land_value)
	desc.text = resource.description
	cost.text = str(resource.cost)


func _on_basin_button_pressed() -> void:
	var resource = basin_resource
	proj_name.text = resource.name
	picture.texture = resource.image
	prot.text = resource.protection + " protection"
	env.text = str(resource.env)
	comm.text = str(resource.comm)
	econ.text = str(resource.econ)
	land.text = str(resource.land_value)
	desc.text = resource.description
	cost.text = str(resource.cost)
