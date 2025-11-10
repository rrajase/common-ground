extends Node2D

var card_scene = preload("res://scenes/Card.tscn")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	spawn_card(Vector2(500,300))

func spawn_card(pos: Vector2):
	var card_instance = card_scene.instantiate()
	card_instance.grid_manager = $GridManager
	$CardContainer.add_child(card_instance)
	card_instance.global_position = pos
	card_instance.z_index = 1000

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
