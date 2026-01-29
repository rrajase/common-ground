extends Node2D

var card_scene = preload("res://scenes/BoardIcon.tscn")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	#spawn_card(Vector2(500,300))
	#spawn_card(Vector2(-500,300))
	#spawn_ui_card(Vector2(500,300))
	#spawn_card(Vector2(500,300), preload("res://assets/map/tiles/Temp_SWBasin.png"))
	#spawn_card(Vector2(-700,200), preload("res://assets/map/tiles/Temp_Rangeland.png"))
	pass
			
func spawn_card(pos: Vector2, texture):
	var card_instance = card_scene.instantiate()
	$CardDragController.grid_manager = $GridManager
	$CardContainer.add_child(card_instance)
	card_instance.global_position = pos
	card_instance.z_index = 1000
	card_instance.set_card_texture_collshape(texture)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
