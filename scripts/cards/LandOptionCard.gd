extends Control

@onready var front := $Front
@onready var back := $Back
@onready var image_rect := $Front/ImageRect

var card_scene = preload("res://scenes/grid/BoardIcon.tscn")
var has_spawned_board_card = false
var showing_back := false

var grid_scene = null

func _ready():
	back.visible = false
	$FlipButton.text = "Flip"
	
	image_rect.mouse_filter = Control.MOUSE_FILTER_PASS

func set_data(data: LandOptionCardData, gridscene = null) -> void:
	$Front/NameLabel.text = data.name
	$Front/ImageRect.texture = data.image

	$Front/Metrics/EnvPanel/EnvBox/EnvValue.text = metric_text(data.env, data.per_round_env)
	$Front/Metrics/CommPanel/CommBox/CommValue.text = metric_text(data.comm, data.per_round_comm)
	$Front/Metrics/EconPanel/EconBox/EconValue.text = metric_text(data.econ, data.per_round_econ)
	$Front/Metrics/LVPanel/LVBox/LVValue.text = metric_text(data.land_value, 0)

	# Fixed cost display
	if data.cost > 0:
		$Front/CostLabel.text = "Cost: %d" % data.cost
	else:
		$Front/CostLabel.text = ""

	# Fixed protection display
	if data.protection != "":
		$Front/ProtectionLabel.text = "Protection: %s" % data.protection.capitalize()
	else:
		$Front/ProtectionLabel.text = ""

	$Back/Description.text = data.description
	
	if gridscene:
		grid_scene = gridscene
	else:
		push_error("No grid scene. Check where set_data() is called")

func metric_text(base: int, per: int) -> String:
	return "+%d (+%d)" % [base, per]

func _on_FlipButton_pressed():
	showing_back = !showing_back
	front.visible = !showing_back
	back.visible = showing_back

func _gui_input(event: InputEvent):
	if has_spawned_board_card:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			if not grid_scene:
				push_error("No grid scene found")
			else:
				grid_scene.spawn_card(Vector2(-190, -60), preload("res://assets/map/tiles/Temp_SWBasin.png"))
				has_spawned_board_card = true

## -----------------------------
## DRAG AND DROP HANDLING
## -----------------------------
#
#func _get_drag_data(position: Vector2):
	## Called automatically when the user starts dragging this Control
	#print("hello")
	#var mouse_pos = get_local_mouse_position()
	#if image_rect.get_rect().has_point(mouse_pos):
		#var drag_data := {"texture": image_rect.texture}
		#var preview := make_drag_preview(image_rect.texture)
		#set_drag_preview(preview)
		#return drag_data
	#return null
#
#func make_drag_preview(tex: Texture2D) -> TextureRect:
	#var preview := TextureRect.new()
	#preview.texture = tex
	#preview.modulate = Color(1, 1, 1, 0.7)
	#preview.z_index = 1000
	#preview.custom_minimum_size = Vector2(100, 100)
	#return preview
#
#func _can_drop_data(_pos: Vector2, data) -> bool:
	#return typeof(data) == TYPE_DICTIONARY and data.has("texture")
#
#func _drop_data(_pos: Vector2, data) -> void:
	#if data.has("texture"):
		#image_rect.texture = data.texture
