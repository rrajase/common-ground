extends Node2D

@onready var grid_manager = get_parent().get_node("GridManager")

var current_layers_under_card
var initial_pos = Vector2.ZERO
var dragged_card = null

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if dragged_card and grid_manager:
		var mouse_pos = get_global_mouse_position()
		dragged_card.global_position = mouse_pos
		
		# check grid layers below the dragged card
		current_layers_under_card = grid_manager.get_layers_under_card(dragged_card)
		
		# snap the card to the nearest grid cell if possible
		if grid_manager.is_card_placement_valid(current_layers_under_card, dragged_card):
			var layer = current_layers_under_card[0]
			grid_manager.snap_to_layer_grid(layer, dragged_card)
			
			# Tint card color based on validity
			if dragged_card.sprite:
				dragged_card.sprite.modulate = Color(1,1,1)
		else:
			if dragged_card.sprite:
				dragged_card.sprite.modulate = Color(1, 0.5, 0.5)
			
func _input(event: InputEvent):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			var card = raycast_check_for_card()
			if card:
				dragged_card = card
				initial_pos = card.global_position
		elif dragged_card:
			try_drop_card()

func try_drop_card():
	if not grid_manager:
		print("Grid Manager invalid")
		return
	if not grid_manager.is_card_placement_valid(current_layers_under_card, dragged_card):
		dragged_card.global_position = initial_pos
		#reset color now that we're back at the original position
		if dragged_card.sprite:
			dragged_card.sprite.modulate = Color(1,1,1)
			print("Invalid placement")
	# reset card being dragged
	dragged_card = null
			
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
		var card = result[0].collider.get_parent()
		if card.locked:
			return null
		return card
	return null
