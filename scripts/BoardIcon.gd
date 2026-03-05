extends Node2D

@onready var area = $Area2D
@onready var sprite = $CardImage

var grid_size: Vector2i = Vector2i(1, 1)
var locked: bool = false
var river_required = false
const TILE_SIZE: int = 128

# Glow state
var _glow_active: bool = false
var _glow_color: Color = Color(1.0, 0.84, 0.0, 1.0)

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

func show_glow(color: Color = Color(1.0, 0.84, 0.0, 1.0), glow_only: bool = false) -> void:
	visible = true  # ensure _draw() runs even if node was hidden
	_glow_active = true
	_glow_color = color
	z_index = 1001  # render above locked board icons from previous rounds (z=1000)
	sprite.visible = not glow_only
	queue_redraw()

func hide_glow() -> void:
	_glow_active = false
	z_index = 1000  # restore to spawn baseline (GridScene sets z=1000)
	queue_redraw()

func _draw() -> void:
	if not _glow_active:
		return
	var half = Vector2(grid_size) * TILE_SIZE * 0.5
	var pulse = 1.0
	# Draw layered glow rings from outside in (soft outer glow -> sharp inner border)
	var layers = [
		{ "pad": 4.0, "width": 3.0, "alpha": 0.4 },
		{ "pad": 2.5, "width": 3.0, "alpha": 0.65 },
		{ "pad": 1.0, "width": 2.5, "alpha": 0.9 },
		{ "pad": 0.0, "width": 3.0, "alpha": 1.0 },
	]
	for layer in layers:
		var pad = layer["pad"]
		var rect = Rect2(-half.x - pad, -half.y - pad, half.x * 2 + pad * 2, half.y * 2 + pad * 2)
		var c = _glow_color
		c.a = layer["alpha"] * pulse
		draw_rect(rect, c, false, layer["width"])
