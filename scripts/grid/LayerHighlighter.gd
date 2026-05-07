extends Node2D
class_name LayerHighlighter

@export var grid_manager: GridManager

const LAYER_COLORS = {
	"BackgroundLayer":    Color(0.755, 0.988, 0.512, 0.85),
	"CorpLandLayer":      Color(0.085, 0.442, 0.664, 0.85),
	"CorpLandRiver":      Color(0.085, 0.442, 0.664, 0.85),
	"LocalLandLayer":     Color(0.595, 0.128, 0.158, 0.85),
	"LocalLandRiver":     Color(0.595, 0.128, 0.158, 0.85),
	"AbandonedLandLayer": Color(0.487, 0.319, 0.065, 0.85),
}

var first_highlight = true

var LAYER_LABELS = {}

const BORDER_WIDTH = 8.0
const TILE_HALF = 64.0  # 128px tile size

var highlighted_layer = null
var hover_enabled = false
var border_segments = []
var border_color = Color(0.955, 0.798, 0.274, 0.85)

# Public access for highlighting
func set_hover_enabled(enabled):
	hover_enabled = enabled
	if not enabled:
		clear_highlight()

# Called once node enters the scene for the first time
func _ready() -> void:
	if not grid_manager:
		push_error("LayerHighlighter: GridManager is not assigned")
		return
	
	LAYER_LABELS = {
	"BackgroundLayer":    $BackgroundLabel,
	"CorpLandLayer":      $CorpLandLabel,
	"CorpLandRiver":      $CorpLandRiverLabel,
	"LocalLandLayer":     $LocalLandLabel,
	"LocalLandRiver":     $LocalLandRiverLabel,
	"AbandonedLandLayer": $AbandonedLandLabel,
}

# Border drawing
# ##################################

# Draws the highlight around layer for every frame
func _draw() -> void:
	if not highlighted_layer:
		return
	for seg in border_segments:
		var start = to_local(highlighted_layer.to_global(seg[0]))
		var end   = to_local(highlighted_layer.to_global(seg[1]))
		draw_line(start, end, border_color, BORDER_WIDTH, true)

# Finds the dimensions of the cells that need to be drawn around
func compute_border_segments(layer):
	# all occupied cells
	var used = {}
	for cell in layer.get_used_cells():
		used[cell] = true
	
	var segments = []

	for cell in layer.get_used_cells():
		var center = layer.map_to_local(cell)

		# [neigbor offest, segment start, segment end]
		# each entry is an edge of the tile in LOCAL SPACE (see above)
		# neighbor offset is the direction to move to access the cell that shares the edge with the current cell
		var edges = [
			[Vector2i( 0, -1), center + Vector2(-TILE_HALF, -TILE_HALF), center + Vector2( TILE_HALF, -TILE_HALF)],  # top
			[Vector2i( 1,  0), center + Vector2( TILE_HALF, -TILE_HALF), center + Vector2( TILE_HALF,  TILE_HALF)],  # right
			[Vector2i( 0,  1), center + Vector2( TILE_HALF,  TILE_HALF), center + Vector2(-TILE_HALF,  TILE_HALF)],  # bottom
			[Vector2i(-1,  0), center + Vector2(-TILE_HALF,  TILE_HALF), center + Vector2(-TILE_HALF, -TILE_HALF)],  # left
		]

		# 
		for edge in edges:
			if not used.has(cell + edge[0]):
				segments.append([edge[1], edge[2]])

	return segments

# Hover detection
# #########################

func _process(_delta: float):
	if not grid_manager:
		return
	if not hover_enabled:
		return
	update_hover()

# Finds where the mouse is and assigns it to a layer
func update_hover():
	var mouse_pos = get_global_mouse_position()
	var hovered = get_hovered_layer(mouse_pos)

	if hovered == highlighted_layer:
		return

	clear_highlight()
	
	# Redraw if different hovering over different layer
	if hovered:
		border_color = LAYER_COLORS.get(hovered.name)
		border_segments = compute_border_segments(hovered)
		LAYER_LABELS.get(hovered.name).visible = true
		queue_redraw()

	highlighted_layer = hovered
	if first_highlight:
		first_highlight = false
	else:
		AudioManager.stop_sfx()
		AudioManager.play("button_hover")

func get_hovered_layer(mouse_pos):
	for i in range(grid_manager.layers.size() - 1, -1, -1):
		var layer := grid_manager.layers[i]
		var tile_pos := layer.local_to_map(layer.to_local(mouse_pos))
		if layer.get_cell_source_id(tile_pos) != -1:
			return layer
	return null

func clear_highlight():
	if highlighted_layer:
		LAYER_LABELS.get(highlighted_layer.name).visible = false
	
	highlighted_layer = null
	border_segments = []
	queue_redraw()
