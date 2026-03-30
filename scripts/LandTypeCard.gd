extends Control

@onready var land_name = get_node("cardBase/landName")
@onready var picture = get_node("cardBase/pictureFrame/picture")
@onready var env = get_node("cardBase/metricsContainer/envBox/Label")
@onready var comm = get_node("cardBase/metricsContainer/commBox/Label")
@onready var econ = get_node("cardBase/metricsContainer/econBox/Label")
@onready var land = get_node("cardBase/metricsContainer/landBox/Label")
@onready var desc = get_node("cardBase/desc")
@onready var link = get_node("cardBase/LinkButton")
@onready var crop = get_node("cardBase/cropName")
@onready var land_specifics = get_node("cardBase/landSpecifics")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


#func _on_link_button_pressed() -> void:
	#OS.shell_open("https://sustainablestormwater.org/2009/05/28/stormwater-101-detention-and-retention-basins/") # Replace with function body.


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
