extends Node2D
class_name ExploreScene

# Exported variables tied to the GameScreen nodes
@export var background : Panel
@export var grid_scene : GridScene

@onready var card_container = $CardContainer

# Children of grid_scene, also tied to GameScreen nodes
var grid_manager: GridManager   
var layer_highlighter : LayerHighlighter

# LandTypeCardData resource for layers (assigned in inspector)
@export var corp_land_data:      LandTypeCardData
@export var corp_river_data:     LandTypeCardData
@export var local_land_data:     LandTypeCardData
@export var local_river_data:    LandTypeCardData
@export var abandoned_land_data: LandTypeCardData
@export var townsville_land_data: LandTypeCardData

const LAND_TYPE_CARD_SCENE = preload("res://scenes/cards/LandTypeCard.tscn")

var card_instance = null
var layer_data_map = {}

var explore_active = true

# Called once node enters the scene for the first time
func _ready() -> void:

	grid_manager = grid_scene.get_node("GridManager")
	layer_highlighter = grid_scene.get_node("LayerHighlighter")
	
	if not grid_manager:
		push_error("Explore: grid_manager is not assigned.")
		return
		
	if not layer_highlighter:
		push_error("Explore: layer_highlighter is not assigned.")
		return
	
	# Make sure highlighting is enbaled when exploring
	layer_highlighter.set_hover_enabled(true)
	
	layer_data_map = {
		"CorpLandLayer":      corp_land_data,
		"CorpLandRiver":      corp_river_data,
		"LocalLandLayer":     local_land_data,
		"LocalLandRiver":     local_river_data,
		"AbandonedLandLayer": abandoned_land_data,
		"BackgroundLayer": townsville_land_data,
	}

	card_instance = LAND_TYPE_CARD_SCENE.instantiate()
	card_container.add_child(card_instance)
	card_container.visible = false

# Public access to setting explore actvity
func set_explore_active(active):
	explore_active = active
	if not active:
		close_popup()

# Display land type card when clicked on
func _input(event: InputEvent) -> void:
	if not grid_manager or not explore_active:
		return

	if not (event is InputEventMouseButton and event.pressed):
		return
		
	# If the click is on anything other than the background, ignore it
	if get_viewport().gui_get_hovered_control() != background:
		return
		
	# Find the layer clicked
	var mouse_pos = get_global_mouse_position()
	var clicked_layer = get_clicked_layer(mouse_pos)

	if clicked_layer:
		AudioManager.play("button_click")
		open_popup(clicked_layer)
	else:
		# weirdness with next button
		#AudioManager.play("button_click_back")
		close_popup()

# Track mouse position to find out which layer is clicked
func get_clicked_layer(mouse_pos: Vector2) -> TileMapLayer:
	# Iterate through all layers
	for i in range(grid_manager.layers.size()):
		var layer = grid_manager.layers[i]
		var tile_pos = layer.local_to_map(layer.to_local(mouse_pos))
		# -1 -> no layer detected
		if layer.get_cell_source_id(tile_pos) != -1:
			return layer
	return null


func open_popup(layer):
	var data = layer_data_map.get(layer.name, null)
	if not data:
		push_warning("Explore: no LandTypeCardData assigned for layer: " + layer.name)
		return
	card_instance.populate(data)
	card_container.visible = true

func close_popup():
	card_container.visible = false
