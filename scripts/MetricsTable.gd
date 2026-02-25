extends Control

# -------------------------------------------------------------------
# EXPORTED GOAL VARIABLES (custom goals per metric)
# -------------------------------------------------------------------

@export var community_goal: int = 100:
	set(value):
		community_goal = value
		if is_node_ready():
			community_goal_label.text = "/%d (%d)" % [value, community_role_goal]

@export var economy_goal: int = 100:
	set(value):
		economy_goal = value
		if is_node_ready():
			economy_goal_label.text = "/%d (%d)" % [value, economy_role_goal]

@export var environment_goal: int = 100:
	set(value):
		environment_goal = value
		if is_node_ready():
			environment_goal_label.text = "/%d (%d)" % [value, environment_role_goal]

@export var land_value_goal: int = 100:
	set(value):
		land_value_goal = value
		if is_node_ready():
			land_value_goal_label.text = "/%d (%d)" % [value, land_value_role_goal]

@export var fund_goal: int = 100

# Role goals (bar extends to these values)
var community_role_goal: int = 125
var economy_role_goal: int = 125
var environment_role_goal: int = 125
var land_value_role_goal: int = 175

# Marker node references (white line at general goal)
var community_marker: ColorRect
var economy_marker: ColorRect
var environment_marker: ColorRect
var land_value_marker: ColorRect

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

# Preview state
var _previewing: bool = false
var _preview_card: LandOptionCardData = null
var _original_value_settings: LabelSettings
var _original_goal_settings: LabelSettings
var _original_fund_settings: LabelSettings

# Store original cell sizes for restoring from compact mode
const FULL_CELL_SIZE := Vector2(155, 58)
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
const COLOR_DEFAULT_LABEL := Color(0.2, 0.2, 0.2)

# -------------------------------------------------------------------
# READY
# -------------------------------------------------------------------

func _ready() -> void:
	# Store original cell style for compact mode toggling
	_original_cell_style = community_cell.get_theme_stylebox("panel")

	# Store original LabelSettings for preview restore
	_original_value_settings = community_value.label_settings
	_original_goal_settings = community_goal_label.label_settings
	_original_fund_settings = fund_value.label_settings

	# Load role goals from Global
	community_role_goal = Global.communityLeader_goal
	economy_role_goal = Global.greenEconomist_goal
	environment_role_goal = Global.environmentalist_goal
	land_value_role_goal = Global.localFarmer_goal

	# Set goals from Global (setters update goal labels using role goals above)
	community_goal = Global.community_goal
	economy_goal = Global.economy_goal
	environment_goal = Global.environment_goal
	land_value_goal = Global.landvalue_goal

	# Set initial goal labels (show both general and role goal)
	community_goal_label.text = "/%d (%d)" % [community_goal, community_role_goal]
	economy_goal_label.text = "/%d (%d)" % [economy_goal, economy_role_goal]
	environment_goal_label.text = "/%d (%d)" % [environment_goal, environment_role_goal]
	land_value_goal_label.text = "/%d (%d)" % [land_value_goal, land_value_role_goal]

	# Create markers (white line at general goal position)
	community_marker = _create_marker(community_bar, community_goal, community_role_goal)
	economy_marker = _create_marker(economy_bar, economy_goal, economy_role_goal)
	environment_marker = _create_marker(environment_bar, environment_goal, environment_role_goal)
	land_value_marker = _create_marker(land_value_bar, land_value_goal, land_value_role_goal)

	# Position markers after layout is ready
	_position_all_markers.call_deferred()

	# Reposition markers on bar resize
	community_bar.resized.connect(_position_all_markers)
	economy_bar.resized.connect(_position_all_markers)
	environment_bar.resized.connect(_position_all_markers)
	land_value_bar.resized.connect(_position_all_markers)

	# Initialize with Global values
	_refresh_from_global()

	# Connect to changes
	Global.metrics_changed.connect(_refresh_from_global)

func _refresh_from_global() -> void:
	if _previewing:
		return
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
	_update_metric(community_value, community_bar, value, community_goal, community_role_goal)

func update_economy(value: int) -> void:
	_update_metric(economy_value, economy_bar, value, economy_goal, economy_role_goal)

func update_environment(value: int) -> void:
	_update_metric(environment_value, environment_bar, value, environment_goal, environment_role_goal)

func update_land_value(value: int) -> void:
	_update_metric(land_value_value, land_value_bar, value, land_value_goal, land_value_role_goal)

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
	var role_goal: int = 0
	var is_fund := false

	match metric_name.to_lower():
		"community":
			label = community_value
			bar = community_bar
			goal = community_goal
			role_goal = community_role_goal
		"economy":
			label = economy_value
			bar = economy_bar
			goal = economy_goal
			role_goal = economy_role_goal
		"environment":
			label = environment_value
			bar = environment_bar
			goal = environment_goal
			role_goal = environment_role_goal
		"land_value", "landvalue":
			label = land_value_value
			bar = land_value_bar
			goal = land_value_goal
			role_goal = land_value_role_goal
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
			func(v: int): _update_metric(label, bar, v, goal, role_goal),
			old_value,
			new_value,
			duration
		)

# -------------------------------------------------------------------
# INTERNAL HELPERS
# -------------------------------------------------------------------

func _update_metric(label: Label, bar: ProgressBar, value: int, goal: int, role_goal: int) -> void:
	label.text = str(value)

	var percent := clampf(float(value) / float(role_goal), 0.0, 1.0) if role_goal > 0 else 0.0
	bar.value = percent * 100.0

	_update_bar_color(bar, value, goal)

func _update_fund_metric(label: Label, bar: ProgressBar, value: int, goal: int) -> void:
	label.text = "$" + str(value)

	var percent := clampf(float(value) / float(goal), 0.0, 1.0) if goal > 0 else 0.0
	bar.value = percent * 100.0

	_update_bar_color_percent(bar, percent)

func _update_bar_color(bar: ProgressBar, value: int, goal: int) -> void:
	var percent := clampf(float(value) / float(goal), 0.0, 1.0) if goal > 0 else 0.0
	_update_bar_color_percent(bar, percent)

func _update_bar_color_percent(bar: ProgressBar, percent: float) -> void:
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
# MARKER HELPERS
# -------------------------------------------------------------------

func _create_marker(bar: ProgressBar, general_goal: int, role_goal: int) -> ColorRect:
	var marker := ColorRect.new()
	marker.color = Color.WHITE
	marker.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.add_child(marker)
	return marker

func _position_marker(marker: ColorRect, bar: ProgressBar, general_goal: int, role_goal: int) -> void:
	var ratio := float(general_goal) / float(role_goal)
	var x_pos := ratio * bar.size.x
	marker.position = Vector2(x_pos - 1.0, 0.0)
	marker.size = Vector2(2.0, bar.size.y)

func _position_all_markers() -> void:
	_position_marker(community_marker, community_bar, community_goal, community_role_goal)
	_position_marker(economy_marker, economy_bar, economy_goal, economy_role_goal)
	_position_marker(environment_marker, environment_bar, environment_goal, environment_role_goal)
	_position_marker(land_value_marker, land_value_bar, land_value_goal, land_value_role_goal)

# -------------------------------------------------------------------
# COMPACT MODE
# -------------------------------------------------------------------

func set_compact_mode(compact: bool) -> void:
	if compact and _previewing:
		var saved_card := _preview_card
		clear_preview()
		_preview_card = saved_card
	elif not compact and _preview_card != null:
		show_preview(_preview_card)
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

	# Hide/show markers in compact mode
	community_marker.visible = !compact
	economy_marker.visible = !compact
	environment_marker.visible = !compact
	land_value_marker.visible = !compact

	# Fund - hide name and bar but keep icon and value visible, never show panel
	fund_cell.custom_minimum_size = cell_size
	fund_cell.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	fund_name.visible = !compact
	fund_bar.visible = !compact

# -------------------------------------------------------------------
# METRIC PREVIEW
# -------------------------------------------------------------------

func show_preview(card_data: LandOptionCardData) -> void:
	_previewing = true
	_preview_card = card_data

	# Compute projected values
	var comm_proj := Global.community + card_data.comm
	var econ_proj := Global.economy + card_data.econ
	var env_proj := Global.environment + card_data.env
	var lv_proj := Global.landvalue + card_data.land_value
	var fund_proj := Global.fund - card_data.cost

	# Update the 4 main metrics
	_apply_metric_preview(
		community_value, community_goal_label, community_bar,
		Global.community, comm_proj, community_goal, community_role_goal
	)
	_apply_metric_preview(
		economy_value, economy_goal_label, economy_bar,
		Global.economy, econ_proj, economy_goal, economy_role_goal
	)
	_apply_metric_preview(
		environment_value, environment_goal_label, environment_bar,
		Global.environment, env_proj, environment_goal, environment_role_goal
	)
	_apply_metric_preview(
		land_value_value, land_value_goal_label, land_value_bar,
		Global.landvalue, lv_proj, land_value_goal, land_value_role_goal
	)

	# Update fund (no goal label — delta is inline)
	var fund_delta := -card_data.cost
	var delta_str := "(-$%d)" % card_data.cost if fund_delta < 0 else "(+$%d)" % abs(fund_delta)
	var fund_settings := _original_fund_settings.duplicate() as LabelSettings
	if fund_delta == 0:
		fund_value.text = "$%d" % Global.fund
	else:
		fund_value.text = "$%d → $%d %s" % [Global.fund, fund_proj, delta_str]
		fund_settings.font_color = COLOR_RED if fund_delta < 0 else COLOR_GREEN
	fund_value.label_settings = fund_settings

	var fund_percent := clampf(float(fund_proj) / float(fund_goal), 0.0, 1.0) if fund_goal > 0 else 0.0
	fund_bar.value = fund_percent * 100.0
	_update_bar_color_percent(fund_bar, fund_percent)


func _apply_metric_preview(
	value_label: Label, goal_label: Label, bar: ProgressBar,
	current: int, projected: int, goal: int, role_goal: int
) -> void:
	var delta := projected - current
	var color := COLOR_GREEN if delta > 0 else (COLOR_RED if delta < 0 else COLOR_DEFAULT_LABEL)

	# ValueLabel keeps default color, shows only the current value
	value_label.text = str(current)

	# GoalLabel gets the colored arrow + projected + delta
	var sign_str := "+" if delta > 0 else ""
	goal_label.text = "→ %d (%s%d)" % [projected, sign_str, delta]
	var goal_settings := _original_value_settings.duplicate() as LabelSettings
	goal_settings.font_color = color
	goal_label.label_settings = goal_settings

	# Bar fill based on role_goal, color based on general goal
	var percent := clampf(float(projected) / float(role_goal), 0.0, 1.0) if role_goal > 0 else 0.0
	bar.value = percent * 100.0
	_update_bar_color(bar, projected, goal)


func clear_preview() -> void:
	_previewing = false
	_preview_card = null

	# Restore goal labels to "/goal (role_goal)" format
	community_goal_label.text = "/%d (%d)" % [community_goal, community_role_goal]
	economy_goal_label.text = "/%d (%d)" % [economy_goal, economy_role_goal]
	environment_goal_label.text = "/%d (%d)" % [environment_goal, environment_role_goal]
	land_value_goal_label.text = "/%d (%d)" % [land_value_goal, land_value_role_goal]

	# Restore original shared LabelSettings (resets font colors)
	community_value.label_settings = _original_value_settings
	economy_value.label_settings = _original_value_settings
	environment_value.label_settings = _original_value_settings
	land_value_value.label_settings = _original_value_settings
	fund_value.label_settings = _original_fund_settings

	community_goal_label.label_settings = _original_goal_settings
	economy_goal_label.label_settings = _original_goal_settings
	environment_goal_label.label_settings = _original_goal_settings
	land_value_goal_label.label_settings = _original_goal_settings

	# Restore real values + progress bars
	_refresh_from_global()
