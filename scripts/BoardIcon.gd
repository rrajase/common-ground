extends Node2D

@onready var area = $Area2D
@onready var sprite = $CardImage

var grid_size: Vector2i = Vector2i(1, 1)
var locked: bool = false
var river_required = false
const TILE_SIZE: int = 128

func set_card_for_grid(texture: Texture2D, p_grid_size: Vector2i = Vector2i(1, 1)) -> void:
	grid_size = p_grid_size
	if not texture:
		return
	sprite.texture = texture
	# Scale sprite to fill exactly grid_size * TILE_SIZE pixels
	var target_size = Vector2(grid_size.x * TILE_SIZE, grid_size.y * TILE_SIZE)
	var tex_size = texture.get_size()
	sprite.scale = target_size / tex_size
	# Set collision shape to match (inset 2px to avoid boundary issues)
	var collision_shape = area.get_child(0)
	if collision_shape:
		collision_shape.shape = RectangleShape2D.new()
		collision_shape.shape.extents = (target_size / 2.0) - Vector2(2, 2)

func set_card_texture_collshape(texture: Texture2D):
	if not texture:
		return
	sprite.texture = texture

	var collision_shape = area.get_child(0)
	if collision_shape:
		collision_shape.shape = RectangleShape2D.new()
		collision_shape.shape.extents = (texture.get_size() * sprite.scale) / 2

#func _draw():
	#var collision_shape = area.get_child(0)
	#if not collision_shape:
		#return
	#var shape = collision_shape.shape
	#var half_size = shape.extents
	#
	#draw_rect(Rect2(-shape.extents, shape.extents*2), Color.ORANGE, false, 10.0)
	#
	#var corners = [
		#Vector2(-half_size.x, -half_size.y),
		#Vector2( half_size.x, -half_size.y),
		#Vector2(-half_size.x,  half_size.y),
		#Vector2( half_size.x,  half_size.y)]
	#
	#for corner in corners:
		#draw_circle(corner, 6.0, Color.WHITE)
#
#func _process(delta):
	#queue_redraw()
