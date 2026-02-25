extends Node2D

@onready var top_text: Label = $Background/textbox/top_text
@onready var explore_card = $exploreCard

@onready var local_farm_highlight = $GridAnchor/Grid2/localfarmhighlight
@onready var aband_land_highlight = $GridAnchor/Grid2/abandlandhighlight
@onready var bigag_highlight = $GridAnchor/Grid2/bigaghighlight
@onready var town_highlight = $GridAnchor/Grid2/townhighlight
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	local_farm_highlight.visible = false
	aband_land_highlight.visible = false
	bigag_highlight.visible = false
	town_highlight.visible = false
	explore_card.visible = false
	
	top_text.text = "Explore your community and the land surrounding it!"
	top_text.visible = true
	


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

# highlighting of land areas
func _on_localfarmarea_mouse_entered() -> void:
	local_farm_highlight.visible = true

func _on_localfarmarea_mouse_exited() -> void:
	local_farm_highlight.visible = false

func _on_abandlandarea_mouse_entered() -> void:
	aband_land_highlight.visible = true

func _on_abandlandarea_mouse_exited() -> void:
	aband_land_highlight.visible = false

func _on_bigagarea_mouse_entered() -> void:
	bigag_highlight.visible = true

func _on_bigagarea_mouse_exited() -> void:
	bigag_highlight.visible = false


func _on_townarea_mouse_entered() -> void:
	town_highlight.visible = true

func _on_townarea_mouse_exited() -> void:
	town_highlight.visible = false
