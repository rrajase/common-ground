extends Resource
class_name LandOptionCardData

@export var name : String
@export var description : String
@export var story : String
@export var image : Texture2D

# Metrics
@export var env : int
@export var comm : int
@export var econ : int
@export var land_value : int

# Extra game info
@export var grid_size: Vector2i = Vector2i(1, 1)
@export var cost : int = 0
@export var protection : String = ""         # e.g. "flood", "drought", "heatwave", or ""
@export var per_round_env : int = 0          # optional: passive tick effects
@export var per_round_comm : int = 0
@export var per_round_econ : int = 0
@export var combos: Array[String] = []
@export var addons: Array[String] = []
@export var build_info: String # can be either land, river, or both
