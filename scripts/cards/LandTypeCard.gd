extends Control

@onready var land_name = get_node("cardBase/MarginContainer/VBoxContainer/landName")
@onready var picture = get_node("cardBase/MarginContainer/VBoxContainer/picture")
@onready var env = get_node("cardBase/MarginContainer/VBoxContainer/metricsBoxes/envBox/MarginContainer/HBoxContainer/envLabel")
@onready var comm = get_node("cardBase/MarginContainer/VBoxContainer/metricsBoxes/commBox/MarginContainer/HBoxContainer/commLabel")
@onready var econ = get_node("cardBase/MarginContainer/VBoxContainer/metricsBoxes/econBox/MarginContainer/HBoxContainer/econLabel")
@onready var land = get_node("cardBase/MarginContainer/VBoxContainer/metricsBoxes/landBox/MarginContainer/HBoxContainer/landLabel")
@onready var desc = get_node("cardBase/MarginContainer/VBoxContainer/desc")
@onready var crop = get_node("cardBase/MarginContainer/VBoxContainer/cropName")
@onready var land_specifics = get_node("cardBase/MarginContainer/VBoxContainer/landSpecifics")
#@onready var link = get_node("cardBase/LinkButton")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass

# Fills the card scene with the relevant card data
func populate(card_data: LandTypeCardData) -> void:
	land_name.text = card_data.name
	picture.texture = card_data.image
	highlight_image(picture)
	env.text = str(card_data.env)
	comm.text = str(card_data.comm)
	econ.text = str(card_data.econ)
	land.text = str(card_data.land_value)
	desc.text = card_data.description
	crop.text = card_data.cropName
	land_specifics.text = card_data.landSpecifics

# draw a brown border around input image
func highlight_image(img: TextureRect) -> void:
	img.queue_redraw()
	img.draw.connect(func():
		var rect = Rect2(Vector2.ZERO, img.size)
		img.draw_rect(rect, "#810E0E", false, 3))
