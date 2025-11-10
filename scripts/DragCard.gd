extends Node2D

var grid_manager: GridManager
var current_layers_under_card
var initial_pos = Vector2.ZERO
var drag_offset = Vector2.ZERO
var is_dragging = false

@onready var area = $Area2D
@onready var sprite = $CardImage

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	area.connect("input_event", Callable(self, "_on_input_event"))

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if is_dragging and grid_manager:
		var mouse_pos = get_global_mouse_position()
		self.global_position = mouse_pos - drag_offset
		
		current_layers_under_card = grid_manager.get_layers_under_card(self)
		if grid_manager.is_card_placement_valid(self):
			if sprite:
				sprite.modulate = Color(1,1,1)
		else:
			if sprite:
				sprite.modulate = Color(1, 0.5, 0.5)
			
func _on_input_event(_viewport, event: InputEvent, _shape_idx):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			var card = raycast_check_for_card()
			if card == self:
				is_dragging = true
				initial_pos = card.global_position
				drag_offset = get_global_mouse_position() - global_position
		
		elif is_dragging:
			is_dragging = false
			if grid_manager:
				if grid_manager.is_card_placement_valid(self):
					var layer = current_layers_under_card[0]
					grid_manager.snap_to_layer_grid(layer, self)
					print("Card placed on ", layer.name)
				else:
					self.global_position = initial_pos
					#reset color now that we're back at the original position
					if sprite:
						sprite.modulate = Color(1,1,1)
					print("Invalid placement")
			else:
				print("Grid Manager invalid")
			
func raycast_check_for_card():
	# Raycast logic found in the documentation and Barry's Dev Hell video
	var space_state = get_world_2d().direct_space_state
	var parameters = PhysicsPointQueryParameters2D.new()
	parameters.position = get_global_mouse_position()
	parameters.collide_with_areas = true
	parameters.collision_mask = 1
	var result = space_state.intersect_point(parameters)
	# result is a size-one array with dictionary, if collision detected
	if result.size() > 0:
		return result[0].collider.get_parent()
	return null	
