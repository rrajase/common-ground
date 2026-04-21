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
