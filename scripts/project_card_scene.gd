extends Control

var park_resource = preload("res://assets/cards/option_cards/data/GreenAreasParks.tres")
var basin_resource = preload("res://assets/cards/option_cards/data/StormwaterBasin.tres")
var water_resource = preload("res://assets/cards/option_cards/data/WaterTreatmentFacility.tres")
var wetland_resource = preload("res://assets/cards/option_cards/data/WetlandRestoration.tres")
var solar_resource = preload("res://assets/cards/option_cards/data/SolarPanelsEnergyStorage.tres")
var agro_resource = preload("res://assets/cards/option_cards/data/Agroecology.tres")
var flood_resource = preload("res://assets/cards/option_cards/data/FloodplainRestoration.tres")
var range_resource = preload("res://assets/cards/option_cards/data/Rangeland.tres")
@onready var projName = $SubViewportContainer/SubViewport/cardBase/MarginContainer/VBoxContainer/projectName #get_node("cardBase/projectName")
@onready var picture = $SubViewportContainer/SubViewport/cardBase/MarginContainer/VBoxContainer/picture #get_node("cardBase/pictureFrame/picture")
@onready var protBox = $SubViewportContainer/SubViewport/cardBase/MarginContainer/VBoxContainer/protectionBox #get_node("cardBase/protectionBox/protectionLabel")
@onready var prot = $SubViewportContainer/SubViewport/cardBase/MarginContainer/VBoxContainer/protectionBox/protectionLabel #get_node("cardBase/protectionBox/protectionLabel")
@onready var env = $SubViewportContainer/SubViewport/cardBase/MarginContainer/VBoxContainer/MetricContainer/metricsBoxes/envBox/MarginContainer/HBoxContainer/envLabel #get_node("cardBase/metricsContainer/envBox/Label")
@onready var comm = $SubViewportContainer/SubViewport/cardBase/MarginContainer/VBoxContainer/MetricContainer/metricsBoxes/commBox/MarginContainer/HBoxContainer/commLabel #get_node("cardBase/metricsContainer/commBox/Label")
@onready var econ = $SubViewportContainer/SubViewport/cardBase/MarginContainer/VBoxContainer/MetricContainer/metricsBoxes/econBox/MarginContainer/HBoxContainer/econLabel #get_node("cardBase/metricsContainer/econBox/Label")
@onready var land = $SubViewportContainer/SubViewport/cardBase/MarginContainer/VBoxContainer/MetricContainer/metricsBoxes/landBox/MarginContainer/HBoxContainer/landLabel #get_node("cardBase/metricsContainer/landBox/Label")
@onready var desc = $SubViewportContainer/SubViewport/cardBase/MarginContainer/VBoxContainer/desc #get_node("cardBase/desc")
@onready var cost = $SubViewportContainer/SubViewport/cardBase/MarginContainer/VBoxContainer/CostAndLink/costCircle/costLabel #get_node("cardBase/costCircle/costLabel")
@onready var link = $SubViewportContainer/SubViewport/cardBase/MarginContainer/VBoxContainer/CostAndLink/LinkButton #get_node("cardBase/LinkButton")
@onready var sizeLabel = $SubViewportContainer/SubViewport/cardBase/MarginContainer/VBoxContainer/picture/sizeBox/size
@onready var cardFront = $SubViewportContainer/SubViewport/cardBase/MarginContainer/VBoxContainer
@onready var cardBase = $SubViewportContainer/SubViewport/cardBase
# back of card nodes
@onready var cardBack = $SubViewportContainer/SubViewport/cardBase/MarginContainer/VBoxBack
@onready var projNameBack = $SubViewportContainer/SubViewport/cardBase/MarginContainer/VBoxBack/projectName
@onready var costBack = $SubViewportContainer/SubViewport/cardBase/MarginContainer/VBoxBack/CostAndLink/costCircle/costLabel
@onready var linkBack = $SubViewportContainer/SubViewport/cardBase/MarginContainer/VBoxBack/CostAndLink/LinkButton
@onready var perComm = $SubViewportContainer/SubViewport/cardBase/MarginContainer/VBoxBack/PerRoundMetricContainer/metricsBoxes/commBox/MarginContainer/HBoxContainer/commLabel
@onready var perEnv = $SubViewportContainer/SubViewport/cardBase/MarginContainer/VBoxBack/PerRoundMetricContainer/metricsBoxes/envBox/MarginContainer/HBoxContainer/envLabel
@onready var perEcon = $SubViewportContainer/SubViewport/cardBase/MarginContainer/VBoxBack/PerRoundMetricContainer/metricsBoxes/econBox/MarginContainer/HBoxContainer/econLabel
@onready var buildInfo = $SubViewportContainer/SubViewport/cardBase/MarginContainer/VBoxBack/buildingInfo

var current_card_data: LandOptionCardData

var buildInfoTypes = {
	"land": "Building Requirements: \nThis project may only be built on dry land. It cannot be built on top of rivers",
	"river": "Building Requirements: \nThis project may only be built on rivers. It cannot be built on top of dry land",
	"both": "Building Requirements: \nThis project may be built on both dry land and rivers.",
}


func _on_link_button_pressed() -> void:
	OS.shell_open("https://sustainablestormwater.org/2009/05/28/stormwater-101-detention-and-retention-basins/") # Replace with function body.

func populate(card_data: LandOptionCardData) -> void:
	current_card_data = card_data
	# Populate the ProjectCard display
	projName.text = card_data.name
	projNameBack.text = card_data.name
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
	# metrics
	comm.text = str(card_data.comm)
	env.text = str(card_data.env)
	econ.text = str(card_data.econ)
	land.text = str(card_data.land_value)
	# description and cost
	desc.text = card_data.description
	cost.text = str(card_data.cost)
	costBack.text = str(card_data.cost)
	# per round effects
	perComm.text = str(card_data.per_round_comm)
	perEnv.text = str(card_data.per_round_env)
	perEcon.text = str(card_data.per_round_econ)
	# building info
	buildInfo.text = buildInfoTypes[card_data.build_info]

func _ready() -> void:
	cardFront.visible = true
	cardBack.visible = false
	# set pivot to center so the flipping animation is centered
	cardBase.pivot_offset = size / 2

# draw a brown border around input image
func highlight_image(img: TextureRect) -> void:
	img.queue_redraw()
	img.draw.connect(func():
		var rect = Rect2(Vector2.ZERO, img.size)
		img.draw_rect(rect, "#810E0E", false, 3))


func flip_card() -> void:
	var tween = create_tween()
	# scale x to 0 to look like flipping 
	tween.tween_property(cardBase, "scale:x", 0.0, 0.15)\
		.set_trans(Tween.TRANS_SINE)\
		.set_ease(Tween.EASE_IN)
	# change front/back visibility 
	tween.tween_callback(func():
		cardFront.visible = !cardFront.visible
		cardBack.visible = !cardBack.visible
		cardBase.scale.x = 0.0 )
	# scale x back to 1 
	tween.tween_property(cardBase, "scale:x", 1.0, 0.15)\
		.set_trans(Tween.TRANS_SINE)\
		.set_ease(Tween.EASE_OUT)

func save_card_png() -> void:
	var viewport = $SubViewportContainer/SubViewport
	
	await get_tree().process_frame  # ensure it rendered
	
	var texture = viewport.get_texture()
	var image = texture.get_image()
	#image.flip_y()  # required in Godot 4
	
	print(OS.get_user_data_dir())
	#DirAccess.make_dir_recursive_absolute("user://export_bw_cards")
	image.save_png("user://export_bw_cards/card.png")# % projName.text)

# testing different card resources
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
func _on_agro_button_pressed() -> void:
	populate(agro_resource)
func _on_flood_button_pressed() -> void:
	populate(flood_resource)
func _on_range_button_pressed() -> void:
	populate(range_resource)
