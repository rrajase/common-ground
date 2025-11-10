extends Node
class_name GridManager

var layers: Array[TileMapLayer] = []

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for child in get_children():
		if child is TileMapLayer and not layers.has(child):
			layers.append(child)

# Returns a list of TileMapLayers that are under the corners of the card
func get_layers_under_card(card: Node2D):
	var layers_under_card: Array[TileMapLayer] = []
	
	# Get the CollisionShape2D for the Card
	var area = card.get_node_or_null("Area2D")
	if not area:
		push_error("Card missing Area2D")
		return layers_under_card
	
	var collision_shape = area.get_child(0)
	if not collision_shape:
		push_error("Area2D missing CollisionShape2D")
		return layers_under_card
	
	var shape = collision_shape.shape
	var half_size = shape.extents
	
	var corners = [
		card.global_position + Vector2(-half_size.x, -half_size.y),
		card.global_position + Vector2( half_size.x, -half_size.y),
		card.global_position + Vector2(-half_size.x,  half_size.y),
		card.global_position + Vector2( half_size.x,  half_size.y)]
		
	#See which layers the corners are over
	for corner in corners:
		for layer in layers:
			var local_pos = layer.to_local(corner)
			var cell = layer.local_to_map(local_pos)
			if layer.get_cell_source_id(cell) != -1:
				if not layers_under_card.has(layer):
					layers_under_card.append(layer)
	
	return layers_under_card

# Checks if the card placement is a valid placement
func is_card_placement_valid(card: Node2D):
	var card_layers = card.current_layers_under_card
	if card_layers.size() != 1:
		return false		# not on any layer OR too many layers
	else:
		var layer = card_layers[0]
		var meta = layer.get_meta("land_type")
		if meta:
			# when 'land_type' is 1, this corresponds to the background layer
			# the background layer cannot have cards on it
			if meta == 1:
				return false
		else:
			push_error("No 'land_type' metadata on TileMapLayer", layer.name)
	#TODO: check for card collisions
	return true

# Snap card to grid
func snap_to_layer_grid(layer: TileMapLayer, card: Node2D):
	var area = card.get_node_or_null("Area2D")
	if not area:
		push_error("Card missing Area2D")
	
	var collision_shape = area.get_child(0)
	if not collision_shape:
		push_error("Area2D missing CollisionShape2D")
		
	var local_pos = layer.to_local(card.global_position)
	var cell = layer.local_to_map(local_pos)
	var snapped_global = layer.to_global(layer.map_to_local(cell))
	card.global_position = snapped_global
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
