extends Node2D
class_name GridScene

var card_scene = preload("res://scenes/grid/BoardIcon.tscn")
@onready var card_drag_controller: Node2D = $CardDragController

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# Re-spawn winning cards from previous rounds
	for placed in Global.placed_cards:
		var card_data: LandOptionCardData = placed["card_data"]
		var local_pos: Vector2 = placed["local_position"]
		var card_instance = card_scene.instantiate()
		$CardContainer.add_child(card_instance)
		card_instance.position = local_pos
		card_instance.z_index = 1000
		card_instance.set_card_for_grid(card_data.image, card_data.grid_size)
		card_instance.locked = true

# Spawn card in world space and add it to the container
func spawn_card(pos: Vector2, texture, grid_size: Vector2i = Vector2i(1, 1), river_required = false):
	var card_instance = card_scene.instantiate()
	card_drag_controller.grid_manager = $GridManager
	$CardContainer.add_child(card_instance)
	card_instance.global_position = pos
	# Perhaps change z-index eventually
	card_instance.z_index = 1000
	card_instance.river_required = river_required
	card_instance.set_card_for_grid(texture, grid_size)

# Wrapper for GridManager
func is_card_placement_valid(card_icon: Node2D) -> bool:
	var gm = $GridManager
	var layers = gm.get_layers_under_card(card_icon)
	return gm.is_card_placement_valid(layers, card_icon)
	
# Wrapper for GridManager
func get_land_type(card: Node2D) -> int:
	var gm = $GridManager
	var layers = gm.get_layers_under_card(card)
	return gm.get_land_type(layers)
	

func remove_last_card() -> void:
	var cards = $CardContainer.get_children()
	if cards.size() > 0:
		cards[-1].queue_free()
