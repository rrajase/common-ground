extends Node2D

@onready var grid_manager = get_parent().get_node("GridManager")
@onready var layer_highlighter = get_parent().get_node("LayerHighlighter")

var current_layers_under_card
var initial_pos = Vector2.ZERO
var last_snapped_pos = Vector2.ZERO
var dragged_card = null
var _original_scale = Vector2.ONE
var _lift_tween: Tween = null

signal current_land_type(land_type)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if not dragged_card or not grid_manager:
		return
	
	var mouse_pos = get_global_mouse_position()
	dragged_card.global_position = mouse_pos
	
	# check grid layers below the dragged card
	current_layers_under_card = grid_manager.get_layers_under_card(dragged_card)
	var valid = false
	var snapped_pos = mouse_pos
	
	if current_layers_under_card.size() == 1:
		var layer = current_layers_under_card[0]
		# see if snapped position is valid
		snapped_pos = grid_manager._get_snapped_global_position(layer, dragged_card)
		
		# swap position with snapped position to see if snapped position is valid
		var original_pos = dragged_card.global_position
		dragged_card.global_position = snapped_pos
		valid = grid_manager.is_card_placement_valid(current_layers_under_card, dragged_card)
		dragged_card.global_position = original_pos
	
	# Change color based on dragging validity
	if valid:
		last_snapped_pos = snapped_pos
		dragged_card.global_position = snapped_pos
		if dragged_card.sprite:
			dragged_card.sprite.modulate = Color(1,1,1)
	else:
		dragged_card.global_position = mouse_pos
		if dragged_card.sprite:
			dragged_card.sprite.modulate = Color(1, 0.5, 0.5)

# Upon input, see if mouse is clicking on a BoardIcon		
func _input(event: InputEvent):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			var card = raycast_check_for_card()
			if card:
				layer_highlighter.set_hover_enabled(false)
				dragged_card = card
				initial_pos = card.global_position
				# Lift effect — scale up slightly
				_original_scale = card.scale
				_lift_tween = card.create_tween()
				_lift_tween.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
				_lift_tween.tween_property(card, "scale", _original_scale * 1.1, 0.15)
		elif dragged_card:
			try_drop_card()

func try_drop_card():
	if not grid_manager:
		print("Grid Manager invalid")
		return
	# Kill lift tween so it doesn't fight the drop animation
	if _lift_tween and _lift_tween.is_valid():
		_lift_tween.kill()
	_lift_tween = null
	
	if not grid_manager.is_card_placement_valid(current_layers_under_card, dragged_card):
		# Invalid — rubber-band snap-back
		var card = dragged_card
		
		card.locked = true  # prevent re-grab during animation
		var tween = card.create_tween()
		tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tween.set_parallel(true)
		tween.tween_property(card, "global_position", initial_pos, 0.3)
		tween.tween_property(card, "scale", _original_scale, 0.2)
		if card.sprite:
			tween.tween_property(card.sprite, "modulate", Color(1, 1, 1), 0.15)
		tween.set_parallel(false)
		tween.tween_callback(func(): card.locked = false)
	else:
		layer_highlighter.first_highlight = true
		# change color and snap to grid
		var card = dragged_card
		
		# snap to grid on previous position
		card.global_position = last_snapped_pos
		
		if card.sprite:
			dragged_card.sprite.modulate = Color(1,1,1)
		#grid_manager.snap_to_layer_grid(current_layers_under_card[0], card)
			
		# emit land type to be caught by game screen
		var land_type = grid_manager.get_land_type(current_layers_under_card)
		current_land_type.emit(land_type)
		# Valid placement — play bounce
		card.scale = _original_scale * 0.8
		var tween = card.create_tween()
		tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tween.tween_property(card, "scale", _original_scale, 0.3)
	
	# reset card being dragged
	dragged_card = null
	# enable highlighting now that we dropped the card
	layer_highlighter.set_hover_enabled(true)
	AudioManager.play("boardicon_drop")
			
#  Raycast logic found in the documentation and Barry's Dev Hell video
func raycast_check_for_card():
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
