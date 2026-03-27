extends Control

var current_card_data: LandOptionCardData

@onready var project_name_label: Label = $cardBase/projectName
@onready var picture: TextureRect = $cardBase/pictureFrame/picture
@onready var protection_label: Label = $cardBase/protectionBox/protectionLabel
@onready var env_label: Label = $cardBase/metricsContainer/envBox/Label
@onready var comm_label: Label = $cardBase/metricsContainer/commBox/Label
@onready var econ_label: Label = $cardBase/metricsContainer/econBox/Label
@onready var land_label: Label = $cardBase/metricsContainer/landBox/Label
@onready var desc_label: Label = $cardBase/desc
@onready var cost_label: Label = $cardBase/costCircle/costLabel

#func populate(card_data: LandOptionCardData) -> void:
	#current_card_data = card_data
	#project_name_label.text = card_data.name
	#if card_data.image:
		#picture.texture = card_data.image
	#desc_label.text = card_data.description
	#cost_label.text = str(card_data.cost)
	#env_label.text = str(card_data.env)
	#comm_label.text = str(card_data.comm)
	#econ_label.text = str(card_data.econ)
	#land_label.text = str(card_data.land_value)
	#if card_data.protection != "":
		#protection_label.text = card_data.protection.capitalize()
		#$cardBase/protectionBox.visible = true
	#else:
		#$cardBase/protectionBox.visible = false
