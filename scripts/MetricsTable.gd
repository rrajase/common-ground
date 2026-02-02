extends Control

# -------------------------------------------------------------------
# EXPORTED GOAL VARIABLES (custom goals per metric)
# -------------------------------------------------------------------

@export var community_goal: int = 100:
	set(value):
		community_goal = value
		if is_node_ready():
			community_goal_label.text = "/" + str(value)

@export var economy_goal: int = 100:
	set(value):
		economy_goal = value
		if is_node_ready():
			economy_goal_label.text = "/" + str(value)

@export var environment_goal: int = 100:
	set(value):
		environment_goal = value
		if is_node_ready():
			environment_goal_label.text = "/" + str(value)

@export var land_value_goal: int = 100:
	set(value):
		land_value_goal = value
		if is_node_ready():
			land_value_goal_label.text = "/" + str(value)

@export var fund_goal: int = 1000

# -------------------------------------------------------------------
# NODE REFERENCES
# -------------------------------------------------------------------

# Title (for compact mode)
@onready var title_label: Label = $PanelBackground/MarginContainer/VBoxContainer/TitleLabel

# Community metric nodes
@onready var community_cell: Panel = $PanelBackground/MarginContainer/VBoxContainer/MetricsGrid/CommunityCell
@onready var community_value: Label = $PanelBackground/MarginContainer/VBoxContainer/MetricsGrid/CommunityCell/HBoxContainer/ValueContainer/ValueRow/ValueLabel
@onready var community_goal_label: Label = $PanelBackground/MarginContainer/VBoxContainer/MetricsGrid/CommunityCell/HBoxContainer/ValueContainer/ValueRow/GoalLabel
@onready var community_bar: ProgressBar = $PanelBackground/MarginContainer/VBoxContainer/MetricsGrid/CommunityCell/HBoxContainer/ValueContainer/ProgressBar
@onready var community_name: Label = $PanelBackground/MarginContainer/VBoxContainer/MetricsGrid/CommunityCell/HBoxContainer/ValueContainer/NameLabel

# Economy metric nodes
@onready var economy_cell: Panel = $PanelBackground/MarginContainer/VBoxContainer/MetricsGrid/EconomyCell
@onready var economy_value: Label = $PanelBackground/MarginContainer/VBoxContainer/MetricsGrid/EconomyCell/HBoxContainer/ValueContainer/ValueRow/ValueLabel
@onready var economy_goal_label: Label = $PanelBackground/MarginContainer/VBoxContainer/MetricsGrid/EconomyCell/HBoxContainer/ValueContainer/ValueRow/GoalLabel
@onready var economy_bar: ProgressBar = $PanelBackground/MarginContainer/VBoxContainer/MetricsGrid/EconomyCell/HBoxContainer/ValueContainer/ProgressBar
@onready var economy_name: Label = $PanelBackground/MarginContainer/VBoxContainer/MetricsGrid/EconomyCell/HBoxContainer/ValueContainer/NameLabel

# Environment metric nodes
@onready var environment_cell: Panel = $PanelBackground/MarginContainer/VBoxContainer/MetricsGrid/EnvironmentCell
@onready var environment_value: Label = $PanelBackground/MarginContainer/VBoxContainer/MetricsGrid/EnvironmentCell/HBoxContainer/ValueContainer/ValueRow/ValueLabel
@onready var environment_goal_label: Label = $PanelBackground/MarginContainer/VBoxContainer/MetricsGrid/EnvironmentCell/HBoxContainer/ValueContainer/ValueRow/GoalLabel
@onready var environment_bar: ProgressBar = $PanelBackground/MarginContainer/VBoxContainer/MetricsGrid/EnvironmentCell/HBoxContainer/ValueContainer/ProgressBar
@onready var environment_name: Label = $PanelBackground/MarginContainer/VBoxContainer/MetricsGrid/EnvironmentCell/HBoxContainer/ValueContainer/NameLabel

# Land value metric nodes
@onready var land_value_cell: Panel = $PanelBackground/MarginContainer/VBoxContainer/MetricsGrid/LandValueCell
@onready var land_value_value: Label = $PanelBackground/MarginContainer/VBoxContainer/MetricsGrid/LandValueCell/HBoxContainer/ValueContainer/ValueRow/ValueLabel
@onready var land_value_goal_label: Label = $PanelBackground/MarginContainer/VBoxContainer/MetricsGrid/LandValueCell/HBoxContainer/ValueContainer/ValueRow/GoalLabel
@onready var land_value_bar: ProgressBar = $PanelBackground/MarginContainer/VBoxContainer/MetricsGrid/LandValueCell/HBoxContainer/ValueContainer/ProgressBar
@onready var land_value_name: Label = $PanelBackground/MarginContainer/VBoxContainer/MetricsGrid/LandValueCell/HBoxContainer/ValueContainer/NameLabel

# Fund metric nodes
@onready var fund_cell: Panel = $PanelBackground/MarginContainer/VBoxContainer/FundRow/FundCell
@onready var fund_value: Label = $PanelBackground/MarginContainer/VBoxContainer/FundRow/FundCell/HBoxContainer/ValueContainer/ValueLabel
@onready var fund_bar: ProgressBar = $PanelBackground/MarginContainer/VBoxContainer/FundRow/FundCell/HBoxContainer/ValueContainer/ProgressBar
@onready var fund_name: Label = $PanelBackground/MarginContainer/VBoxContainer/FundRow/FundCell/HBoxContainer/ValueContainer/NameLabel

# Store original cell sizes for restoring from compact mode
const FULL_CELL_SIZE := Vector2(155, 48)
const COMPACT_CELL_SIZE := Vector2(50, 32)

# References for compact mode styling
@onready var metrics_grid: GridContainer = $PanelBackground/MarginContainer/VBoxContainer/MetricsGrid
var _original_cell_style: StyleBox

# -------------------------------------------------------------------
# COLOR CONSTANTS
# -------------------------------------------------------------------

const COLOR_RED := Color("#E74C3C")
const COLOR_YELLOW := Color("#F1C40F")
const COLOR_GREEN := Color("#27AE60")

# -------------------------------------------------------------------
# READY
# -------------------------------------------------------------------

func _ready() -> void:
	# Store original cell style for compact mode toggling
	_original_cell_style = community_cell.get_theme_stylebox("panel")

	# Set goals from Global
	community_goal = Global.community_goal
	economy_goal = Global.economy_goal
	environment_goal = Global.environment_goal
	land_value_goal = Global.landvalue_goal

	# Set initial goal labels
	community_goal_label.text = "/" + str(community_goal)
	economy_goal_label.text = "/" + str(economy_goal)
	environment_goal_label.text = "/" + str(environment_goal)
	land_value_goal_label.text = "/" + str(land_value_goal)

	# Initialize with Global values
	_refresh_from_global()

	# Connect to changes
	Global.metrics_changed.connect(_refresh_from_global)

func _refresh_from_global() -> void:
	update_all_metrics(
		Global.community,
		Global.economy,
		Global.environment,
		Global.landvalue,
		Global.fund
	)

# -------------------------------------------------------------------
# PUBLIC UPDATE FUNCTIONS
# -------------------------------------------------------------------

func update_community(value: int) -> void:
	_update_metric(community_value, community_bar, value, community_goal)

func update_economy(value: int) -> void:
	_update_metric(economy_value, economy_bar, value, economy_goal)

func update_environment(value: int) -> void:
	_update_metric(environment_value, environment_bar, value, environment_goal)

func update_land_value(value: int) -> void:
	_update_metric(land_value_value, land_value_bar, value, land_value_goal)

func update_fund(value: int) -> void:
	_update_fund_metric(fund_value, fund_bar, value, fund_goal)

func update_all_metrics(community: int, economy: int, environment: int, land_value: int, fund: int) -> void:
	update_community(community)
	update_economy(economy)
	update_environment(environment)
	update_land_value(land_value)
	update_fund(fund)

# -------------------------------------------------------------------
# ANIMATED UPDATE
# -------------------------------------------------------------------

func animate_metric_change(metric_name: String, new_value: int, duration: float = 0.5) -> void:
	var label: Label
	var bar: ProgressBar
	var goal: int
	var is_fund := false

	match metric_name.to_lower():
		"community":
			label = community_value
			bar = community_bar
			goal = community_goal
		"economy":
			label = economy_value
			bar = economy_bar
			goal = economy_goal
		"environment":
			label = environment_value
			bar = environment_bar
			goal = environment_goal
		"land_value", "landvalue":
			label = land_value_value
			bar = land_value_bar
			goal = land_value_goal
		"fund":
			label = fund_value
			bar = fund_bar
			goal = fund_goal
			is_fund = true
		_:
			push_warning("Unknown metric name: " + metric_name)
			return

	var old_text := label.text.replace("$", "")
	var old_value := int(old_text) if old_text.is_valid_int() else 0
	var tw := create_tween()

	if is_fund:
		tw.tween_method(
			func(v: int): _update_fund_metric(label, bar, v, goal),
			old_value,
			new_value,
			duration
		)
	else:
		tw.tween_method(
			func(v: int): _update_metric(label, bar, v, goal),
			old_value,
			new_value,
			duration
		)

# -------------------------------------------------------------------
# INTERNAL HELPERS
# -------------------------------------------------------------------

func _update_metric(label: Label, bar: ProgressBar, value: int, goal: int) -> void:
	label.text = str(value)

	var percent := clampf(float(value) / float(goal), 0.0, 1.0) if goal > 0 else 0.0
	bar.value = percent * 100.0

	_update_bar_color(bar, percent)

func _update_fund_metric(label: Label, bar: ProgressBar, value: int, goal: int) -> void:
	label.text = "$" + str(value)

	var percent := clampf(float(value) / float(goal), 0.0, 1.0) if goal > 0 else 0.0
	bar.value = percent * 100.0

	_update_bar_color(bar, percent)

func _update_bar_color(bar: ProgressBar, percent: float) -> void:
	var color: Color

	if percent <= 0.5:
		# Red to Yellow (0% to 50%)
		var t := percent * 2.0  # 0.0 to 1.0
		color = COLOR_RED.lerp(COLOR_YELLOW, t)
	else:
		# Yellow to Green (50% to 100%)
		var t := (percent - 0.5) * 2.0  # 0.0 to 1.0
		color = COLOR_YELLOW.lerp(COLOR_GREEN, t)

	# Create and apply the fill stylebox
	var fill_style := StyleBoxFlat.new()
	fill_style.bg_color = color
	fill_style.corner_radius_top_left = 5
	fill_style.corner_radius_top_right = 5
	fill_style.corner_radius_bottom_left = 5
	fill_style.corner_radius_bottom_right = 5
	bar.add_theme_stylebox_override("fill", fill_style)

# -------------------------------------------------------------------
# COMPACT MODE
# -------------------------------------------------------------------

func set_compact_mode(compact: bool) -> void:
	# Hide/show title
	title_label.visible = !compact

	# Resize cells for compact/full mode
	var cell_size = COMPACT_CELL_SIZE if compact else FULL_CELL_SIZE
	community_cell.custom_minimum_size = cell_size
	economy_cell.custom_minimum_size = cell_size
	environment_cell.custom_minimum_size = cell_size
	land_value_cell.custom_minimum_size = cell_size

	# Hide/show cell panel backgrounds in compact mode
	var empty_style = StyleBoxEmpty.new()
	if compact:
		community_cell.add_theme_stylebox_override("panel", empty_style)
		economy_cell.add_theme_stylebox_override("panel", empty_style)
		environment_cell.add_theme_stylebox_override("panel", empty_style)
		land_value_cell.add_theme_stylebox_override("panel", empty_style)
	else:
		community_cell.add_theme_stylebox_override("panel", _original_cell_style)
		economy_cell.add_theme_stylebox_override("panel", _original_cell_style)
		environment_cell.add_theme_stylebox_override("panel", _original_cell_style)
		land_value_cell.add_theme_stylebox_override("panel", _original_cell_style)

	# Adjust spacing between metrics (more space in compact mode)
	metrics_grid.add_theme_constant_override("v_separation", 8 if compact else 4)

	# Hide/show name labels, goal labels, and progress bars for each metric
	community_name.visible = !compact
	community_goal_label.visible = !compact
	community_bar.visible = !compact

	economy_name.visible = !compact
	economy_goal_label.visible = !compact
	economy_bar.visible = !compact

	environment_name.visible = !compact
	environment_goal_label.visible = !compact
	environment_bar.visible = !compact

	land_value_name.visible = !compact
	land_value_goal_label.visible = !compact
	land_value_bar.visible = !compact

	# Fund - hide name and bar but keep icon and value visible
	fund_cell.custom_minimum_size = cell_size
	if compact:
		fund_cell.add_theme_stylebox_override("panel", empty_style)
	else:
		fund_cell.add_theme_stylebox_override("panel", _original_cell_style)
	fund_name.visible = !compact
	fund_bar.visible = !compact
