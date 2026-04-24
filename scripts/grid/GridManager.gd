extends Node2D
class_name GridManager

# Constant variables identifying each land type's metadata
const BG_META = 1
const CORP_META = 2
const LOCAL_META = 3
const ABANDONED_META = 4

var layers: Array[TileMapLayer] = []
@onready var corp_river_layer = get_node("CorpLandRiver")
@onready var local_river_layer = get_node("LocalLandRiver")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for child in get_children():
		if child is TileMapLayer and not layers.has(child):
			layers.append(child)
	initialize_grid_globals()
			
func initialize_grid_globals():
	# If this isn't the first round, then we've already set the grid globals
	if Global.current_round != 1:
		return
	#Initialze the open tiles in global
	Global.open_corp_tiles = 0
	Global.open_local_tiles = 0
	Global.open_abandoned_tiles = 0
	for layer in layers:
		match layer.get_meta("land_type"):
			CORP_META:
				Global.open_corp_tiles += layer.get_used_cells().size()
			LOCAL_META:
				Global.open_local_tiles += layer.get_used_cells().size()
			ABANDONED_META:
				Global.open_abandoned_tiles += layer.get_used_cells().size()
			_:
				pass
	
# Returns a list of TileMapLayers that are under the card's footprint
func get_layers_under_card(card: Node2D):
	var layers_under_card: Array[TileMapLayer] = []
	var card_grid_size = card.grid_size if "grid_size" in card else Vector2i(1, 1)
	var half_extent = Vector2(card_grid_size) * 128.0 / 2.0

	# Check center of each cell the card occupies
	for dx in range(card_grid_size.x):
		for dy in range(card_grid_size.y):
			var cell_center = card.global_position - half_extent + Vector2(dx * 128 + 64, dy * 128 + 64)
			for layer in layers:
				var local_pos = layer.to_local(cell_center)
				var cell = layer.local_to_map(local_pos)
				if layer.get_cell_source_id(cell) != -1:
					if not layers_under_card.has(layer):
						layers_under_card.append(layer)

	return layers_under_card

# Checks if the card placement is a valid placement
func is_card_placement_valid(layers_under_card, card_icon: Node2D = null):
	if layers_under_card.size() != 1 || not card_icon:
		return false		# not on any layer OR too many layers
	
	var layer = layers_under_card[0]
	var meta = layer.get_meta("land_type")
	if meta:
		# when 'land_type' is 1, this corresponds to the background layer
		# the background layer cannot have cards on it
		if meta == 1:
			return false
	else:
		push_error("No 'land_type' metadata on TileMapLayer", layer.name)
		
	# invalid if non floodplain on river 
	# invalid if floodplain not on river
	if card_icon.river_required:
		if layer != local_river_layer and layer != corp_river_layer:
			return false
	else: 
		if layer == local_river_layer or layer == corp_river_layer:
			return false

	# For multi-cell cards, verify every cell in footprint is on this layer
	if "grid_size" in card_icon:
		var gs = card_icon.grid_size
		if gs.x > 1 or gs.y > 1:
			var target_layer = layers_under_card[0]
			var half_extent = Vector2(gs) * 128.0 / 2.0
			for dx in range(gs.x):
				for dy in range(gs.y):
					var cell_center = card_icon.global_position - half_extent + Vector2(dx * 128 + 64, dy * 128 + 64)
					var lp = target_layer.to_local(cell_center)
					var mc = target_layer.local_to_map(lp)
					if target_layer.get_cell_source_id(mc) == -1:
						return false
	
	# Check for collisions with existing cards
	if card_icon:
		var snap_layer = layers_under_card[0]
		var snapped_pos = _get_snapped_global_position(snap_layer, card_icon)
		var card_gs = card_icon.grid_size if "grid_size" in card_icon else Vector2i(1, 1)
		var new_cells = _get_occupied_cells_at(snapped_pos, card_gs)

		var card_container = get_parent().get_node_or_null("CardContainer")
		if not card_container:
			push_warning("GridManager: CardContainer not found; skipping collision check")
		else:
			for existing in card_container.get_children():
				if existing == card_icon or not is_instance_valid(existing):
					continue
				var egs = existing.grid_size if "grid_size" in existing else Vector2i(1, 1)
				var existing_cells = _get_occupied_cells_at(existing.global_position, egs)
				for cell in new_cells:
					if cell in existing_cells:
						return false
	return true

# When card is placed, snap it to the closest tile
func snap_to_layer_grid(layer: TileMapLayer, card: Node2D):
	var card_grid_size = card.grid_size if "grid_size" in card else Vector2i(1, 1)
	var local_pos = layer.to_local(card.global_position)
	var offset = Vector2.ZERO
	if card_grid_size.x % 2 == 0:
		offset.x = 64.0  # half of 128
	if card_grid_size.y % 2 == 0:
		offset.y = 64.0
	var cell = layer.local_to_map(local_pos - offset)
	var snapped_local = layer.map_to_local(cell)
	card.global_position = layer.to_global(snapped_local + offset)

func _get_snapped_global_position(layer: TileMapLayer, card: Node2D) -> Vector2:
	var gs = card.grid_size if "grid_size" in card else Vector2i(1, 1)
	var local_pos = layer.to_local(card.global_position)
	var offset = Vector2.ZERO
	if gs.x % 2 == 0:
		offset.x = 64.0
	if gs.y % 2 == 0:
		offset.y = 64.0
	var cell = layer.local_to_map(local_pos - offset)
	var snapped_local = layer.map_to_local(cell)
	return layer.to_global(snapped_local + offset)

# Return the cells occupied by cards
func _get_occupied_cells_at(global_pos: Vector2, grid_size: Vector2i) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	if layers.size() == 0:
		return cells
	# All layers share the same grid origin and tile size, so any layer works as reference
	var ref_layer = layers[0]
	var half_extent = Vector2(grid_size) * 128.0 / 2.0
	for dx in range(grid_size.x):
		for dy in range(grid_size.y):
			var cell_center = global_pos - half_extent + Vector2(dx * 128 + 64, dy * 128 + 64)
			var lp = ref_layer.to_local(cell_center)
			cells.append(ref_layer.local_to_map(lp))
	return cells

# Land type is encoded in the metatada for each TileMapLayer
func get_land_type(layers_under_card) -> int:
	if layers_under_card.size() != 1:
		return -1		# not on any layer OR too many layers
	else:
		var layer = layers_under_card[0]
		var meta = layer.get_meta("land_type")
		return meta

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
		
