extends Control

@onready var front := $Front
@onready var back := $Back

var showing_back := false

func _ready():
	back.visible = false
	$FlipButton.text = "Flip"

func set_data(data: LandOptionCardData) -> void:
	$Front/NameLabel.text = data.name
	$Front/ImageRect.texture = data.image

	$Front/Metrics/EnvPanel/EnvBox/EnvValue.text = metric_text(data.env, data.per_round_env)
	$Front/Metrics/CommPanel/CommBox/CommValue.text = metric_text(data.comm, data.per_round_comm)
	$Front/Metrics/EconPanel/EconBox/EconValue.text = metric_text(data.econ, data.per_round_econ)
	$Front/Metrics/LVPanel/LVBox/LVValue.text   = metric_text(data.land_value, 0)

	# ✅ Fixed cost display
	if data.cost > 0:
		$Front/CostLabel.text = "Cost: %d" % data.cost
	else:
		$Front/CostLabel.text = ""

	# ✅ Fixed protection display
	if data.protection != "":
		$Front/ProtectionLabel.text = "Protection: %s" % data.protection.capitalize()
	else:
		$Front/ProtectionLabel.text = ""

	$Back/Description.text = data.description

func metric_text(base:int, per:int) -> String:
	return "+%d (+%d)" % [base, per]

func _on_FlipButton_pressed():
	showing_back = !showing_back
	front.visible = !showing_back
	back.visible = showing_back
