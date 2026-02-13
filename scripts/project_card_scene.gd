extends Control

var park_resource = preload("res://assets/cards/option_cards/data/GreenAreasParks.tres")
var basin_resource = preload("res://assets/cards/option_cards/data/StormwaterBasin.tres")
@onready var proj_name = get_node("cardBase/projectName")
@onready var picture = get_node("cardBase/pictureFrame/picture")
@onready var prot = get_node("cardBase/protectionBox/protectionLabel")
@onready var env = get_node("cardBase/metricsContainer/envBox/Label")
@onready var comm = get_node("cardBase/metricsContainer/commBox/Label")
@onready var econ = get_node("cardBase/metricsContainer/econBox/Label")
@onready var land = get_node("cardBase/metricsContainer/landBox/Label")
@onready var desc = get_node("cardBase/desc")
@onready var cost = get_node("cardBase/costCircle/costLabel")
@onready var link = get_node("cardBase/LinkButton")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_link_button_pressed() -> void:
	OS.shell_open("https://sustainablestormwater.org/2009/05/28/stormwater-101-detention-and-retention-basins/") # Replace with function body.


func populate(card_data: LandOptionCardData) -> void:
	#var card = extended_cards[i]
	#var card_data: LandOptionCardData = card_resources[i]
	#var link = card.get_node("cardBase/LinkButton")
	# Populate the ProjectCard display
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
