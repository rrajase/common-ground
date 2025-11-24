extends Node2D

@onready var area = $Area2D
@onready var sprite = $CardImage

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
