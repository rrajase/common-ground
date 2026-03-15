extends Button
class_name BoardTile

@export var land_owner: String
@export var land_use: String
@export var project: String = ""

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# connect board tile pressing to the _on_tile_pressed function
	pressed.connect(_on_tile_pressed)


func _on_tile_pressed() -> void:
	print(icon.resource_path)
	print(tooltip_text)
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass
