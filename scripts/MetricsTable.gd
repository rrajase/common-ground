extends Control

# -------------------------------------------------------------------
# EXPORTED GOAL VARIABLES (custom goals per metric)
# -------------------------------------------------------------------

@export var community_goal: int = Global.community_goal
@export var economy_goal: int = Global.economy_goal
@export var environment_goal: int = Global.environment_goal
@export var land_value_goal: int = Global.landvalue_goal

@export var fund_goal: int = 100

# Role goals (bar extends to these values)
var community_role_goal: int = Global.ROLES["comm"]["goal_value"]
var economy_role_goal: int = Global.ROLES["econ"]["goal_value"]
var environment_role_goal: int = Global.ROLES["env"]["goal_value"]
var land_value_role_goal: int = Global.ROLES["farm"]["goal_value"]

# Bonus zone overlays (semi-transparent dark over bonus portion)
var community_overlay: Panel
var economy_overlay: Panel
var environment_overlay: Panel
var land_value_overlay: Panel

# Goal icon labels (on bar) and number labels (above bar)
# Each goal marker is [icon_label, number_label]
var community_check_marker: Array[Label]
var community_crown_marker: Array[Label]
var economy_check_marker: Array[Label]
var economy_crown_marker: Array[Label]
var environment_check_marker: Array[Label]
var environment_crown_marker: Array[Label]
var land_value_check_marker: Array[Label]
var land_value_crown_marker: Array[Label]

# -------------------------------------------------------------------
# NODE REFERENCES
# -------------------------------------------------------------------

# Community metric nodes
@onready var community_cell: Panel = $PanelBackground/MarginContainer/VBoxContainer/MetricsGrid/CommunityCell
@onready var community_value: Label = $PanelBackground/MarginContainer/VBoxContainer/MetricsGrid/CommunityCell/HBoxContainer/ValueContainer/ValueRow/ValueLabel
@onready var community_bar: ProgressBar = $PanelBackground/MarginContainer/VBoxContainer/MetricsGrid/CommunityCell/HBoxContainer/ValueContainer/ProgressBar
@onready var community_name: Label = $PanelBackground/MarginContainer/VBoxContainer/MetricsGrid/CommunityCell/HBoxContainer/ValueContainer/NameLabel

# Economy metric nodes
@onready var economy_cell: Panel = $PanelBackground/MarginContainer/VBoxContainer/MetricsGrid/EconomyCell
@onready var economy_value: Label = $PanelBackground/MarginContainer/VBoxContainer/MetricsGrid/EconomyCell/HBoxContainer/ValueContainer/ValueRow/ValueLabel
@onready var economy_bar: ProgressBar = $PanelBackground/MarginContainer/VBoxContainer/MetricsGrid/EconomyCell/HBoxContainer/ValueContainer/ProgressBar
@onready var economy_name: Label = $PanelBackground/MarginContainer/VBoxContainer/MetricsGrid/EconomyCell/HBoxContainer/ValueContainer/NameLabel

# Environment metric nodes
@onready var environment_cell: Panel = $PanelBackground/MarginContainer/VBoxContainer/MetricsGrid/EnvironmentCell
@onready var environment_value: Label = $PanelBackground/MarginContainer/VBoxContainer/MetricsGrid/EnvironmentCell/HBoxContainer/ValueContainer/ValueRow/ValueLabel
@onready var environment_bar: ProgressBar = $PanelBackground/MarginContainer/VBoxContainer/MetricsGrid/EnvironmentCell/HBoxContainer/ValueContainer/ProgressBar
@onready var environment_name: Label = $PanelBackground/MarginContainer/VBoxContainer/MetricsGrid/EnvironmentCell/HBoxContainer/ValueContainer/NameLabel

# Land value metric nodes
@onready var land_value_cell: Panel = $PanelBackground/MarginContainer/VBoxContainer/MetricsGrid/LandValueCell
@onready var land_value_value: Label = $PanelBackground/MarginContainer/VBoxContainer/MetricsGrid/LandValueCell/HBoxContainer/ValueContainer/ValueRow/ValueLabel
@onready var land_value_bar: ProgressBar = $PanelBackground/MarginContainer/VBoxContainer/MetricsGrid/LandValueCell/HBoxContainer/ValueContainer/ProgressBar
@onready var land_value_name: Label = $PanelBackground/MarginContainer/VBoxContainer/MetricsGrid/LandValueCell/HBoxContainer/ValueContainer/NameLabel

# Fund metric nodes
@onready var fund_cell: Panel = $PanelBackground/MarginContainer/VBoxContainer/MetricsGrid/FundCell
@onready var fund_value: Label = $PanelBackground/MarginContainer/VBoxContainer/MetricsGrid/FundCell/HBoxContainer/ValueContainer/ValueLabel
@onready var fund_bar: ProgressBar = $PanelBackground/MarginContainer/VBoxContainer/MetricsGrid/FundCell/HBoxContainer/ValueContainer/ProgressBar
@onready var fund_name: Label = $PanelBackground/MarginContainer/VBoxContainer/MetricsGrid/FundCell/HBoxContainer/ValueContainer/NameLabel

# Preview state
var _previewing: bool = false
var _preview_card: LandOptionCardData = null
var _original_value_settings: LabelSettings
var _original_fund_settings: LabelSettings

const FULL_CELL_SIZE := Vector2(250, 40)

# -------------------------------------------------------------------
# COLOR CONSTANTS
# -------------------------------------------------------------------

const COLOR_RED := Color("#E74C3C")
const COLOR_YELLOW := Color("#F1C40F")
const COLOR_GREEN := Color("#27AE60")
const COLOR_DEFAULT_LABEL := Color(0.2, 0.2, 0.2)

# Visual position of the general goal check on the bar (0-1).
# All metrics use the same ratio so check-to-crown distance is consistent.
const GOAL_BAR_RATIO := 0.75

# -------------------------------------------------------------------
# READY
# -------------------------------------------------------------------

func _ready() -> void:
	# Store original LabelSettings for preview restore
	_original_value_settings = community_value.label_settings
	_original_fund_settings = fund_value.label_settings

	# Load role goals from Global
	community_role_goal = Global.ROLES["comm"]["goal_value"]
	economy_role_goal = Global.ROLES["econ"]["goal_value"]
	environment_role_goal = Global.ROLES["env"]["goal_value"]
	land_value_role_goal = Global.ROLES["farm"]["goal_value"]

	# Set goals from Global
	community_goal = Global.community_goal
	economy_goal = Global.economy_goal
	environment_goal = Global.environment_goal
	land_value_goal = Global.landvalue_goal

	# Create bonus zone overlays and goal dividers
	community_overlay = _create_bonus_overlay(community_bar)
	economy_overlay = _create_bonus_overlay(economy_bar)
	environment_overlay = _create_bonus_overlay(environment_bar)
	land_value_overlay = _create_bonus_overlay(land_value_bar)

	# Create goal markers (icon on bar + number above)
	var check_color := COLOR_RED
	var crown_color := Color("#B8860B")

	community_check_marker = _create_goal_marker(community_bar, "✓", str(community_goal), check_color)
	community_crown_marker = _create_goal_marker(community_bar, "♛", str(community_role_goal), crown_color, 18)
	economy_check_marker = _create_goal_marker(economy_bar, "✓", str(economy_goal), check_color)
	economy_crown_marker = _create_goal_marker(economy_bar, "♛", str(economy_role_goal), crown_color, 18)
	environment_check_marker = _create_goal_marker(environment_bar, "✓", str(environment_goal), check_color)
	environment_crown_marker = _create_goal_marker(environment_bar, "♛", str(environment_role_goal), crown_color, 18)
	land_value_check_marker = _create_goal_marker(land_value_bar, "✓", str(land_value_goal), check_color)
	land_value_crown_marker = _create_goal_marker(land_value_bar, "♛", str(land_value_role_goal), crown_color, 18)

	# Position overlays/dividers/callouts after layout is ready
	_position_all_overlays.call_deferred()

	# Reposition on bar resize
	community_bar.resized.connect(_position_all_overlays)
	economy_bar.resized.connect(_position_all_overlays)
	environment_bar.resized.connect(_position_all_overlays)
	land_value_bar.resized.connect(_position_all_overlays)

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

static func _update_metric(label: Label, bar: ProgressBar, value: int, goal: int, role_goal: int) -> void:
	label.text = str(value)

	# Piecewise fill: 0→goal maps to 0→GOAL_BAR_RATIO, goal→role_goal maps to GOAL_BAR_RATIO→1.0
	var bar_fill: float
	if goal <= 0 or role_goal <= 0:
		bar_fill = 0.0
	elif value <= goal:
		bar_fill = (float(value) / float(goal)) * GOAL_BAR_RATIO
	else:
		var bonus_frac := clampf(float(value - goal) / float(role_goal - goal), 0.0, 1.0)
		bar_fill = GOAL_BAR_RATIO + bonus_frac * (1.0 - GOAL_BAR_RATIO)
	bar.value = clampf(bar_fill, 0.0, 1.0) * 100.0

	_update_bar_color(bar, value, goal)

static func _update_fund_metric(label: Label, bar: ProgressBar, value: int, goal: int) -> void:
	label.text = "$" + str(value)

	var percent := clampf(float(value) / float(goal), 0.0, 1.0) if goal > 0 else 0.0
	bar.value = percent * 100.0

	_update_bar_color_percent(bar, percent)

static func _update_bar_color(bar: ProgressBar, value: int, goal: int) -> void:
	var percent := clampf(float(value) / float(goal), 0.0, 1.0) if goal > 0 else 0.0
	_update_bar_color_percent(bar, percent)

static func _update_bar_color_percent(bar: ProgressBar, percent: float) -> void:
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
# SEGMENTED BAR HELPERS
# -------------------------------------------------------------------

func _create_bonus_overlay(bar: ProgressBar) -> Panel:
	var overlay := Panel.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0, 0, 0, 0.15)
	style.corner_radius_top_right = 5
	style.corner_radius_bottom_right = 5
	style.corner_radius_top_left = 0
	style.corner_radius_bottom_left = 0
	overlay.add_theme_stylebox_override("panel", style)
	overlay.z_index = 1
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.add_child(overlay)
	return overlay


func _create_goal_marker(bar: ProgressBar, icon: String, number: String, color: Color, icon_font_size: int = 14) -> Array[Label]:
	# Icon label — sits on the bar
	var icon_label := Label.new()
	icon_label.text = icon
	icon_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	icon_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	icon_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon_label.z_index = 3
	var icon_settings := LabelSettings.new()
	icon_settings.font_size = icon_font_size
	icon_settings.font_color = color
	icon_settings.outline_size = 3
	icon_settings.outline_color = Color(0, 0, 0, 0.7)
	icon_label.label_settings = icon_settings
	bar.add_child(icon_label)

	# Number label — sits above the bar
	var num_label := Label.new()
	num_label.text = number
	num_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	num_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	num_label.z_index = 3
	var num_settings := LabelSettings.new()
	num_settings.font_size = 12
	num_settings.font_color = color
	num_settings.outline_size = 2
	num_settings.outline_color = Color(0, 0, 0, 0.6)
	num_label.label_settings = num_settings
	bar.add_child(num_label)

	bar.clip_contents = false
	return [icon_label, num_label]

func _position_overlay(overlay: Panel, bar: ProgressBar, _general_goal: int, _role_goal: int) -> void:
	# Overlay starts at the normalized goal position (consistent across all metrics)
	var x_start := GOAL_BAR_RATIO * bar.size.x
	overlay.position = Vector2(x_start, 0)
	overlay.size = Vector2(bar.size.x - x_start, bar.size.y)

func _position_marker(marker: Array[Label], bar: ProgressBar, ratio: float) -> void:
	var icon_label := marker[0]
	var num_label := marker[1]

	# Ensure label sizes are computed even before first layout
	var icon_size := icon_label.get_minimum_size()
	if icon_label.size.length() > 0:
		icon_size = icon_label.size
	var num_size := num_label.get_minimum_size()
	if num_label.size.length() > 0:
		num_size = num_label.size

	var bar_center_y := bar.size.y * 0.5
	var x := ratio * bar.size.x

	# Icon: centered on bar at the ratio position
	icon_label.position = Vector2(x - icon_size.x * 0.5, bar_center_y - icon_size.y * 0.5)
	icon_label.position.x = clampf(icon_label.position.x, 0, bar.size.x - icon_size.x)

	# Number: centered above the icon
	var num_x := icon_label.position.x + icon_size.x * 0.5 - num_size.x * 0.5
	num_x = clampf(num_x, 0, bar.size.x - num_size.x)
	num_label.position = Vector2(num_x, -num_size.y)

func _position_all_overlays() -> void:
	_position_overlay(community_overlay, community_bar, community_goal, community_role_goal)
	_position_overlay(economy_overlay, economy_bar, economy_goal, economy_role_goal)
	_position_overlay(environment_overlay, environment_bar, environment_goal, environment_role_goal)
	_position_overlay(land_value_overlay, land_value_bar, land_value_goal, land_value_role_goal)

	# Check markers at GOAL_BAR_RATIO, crown markers at end (1.0) — consistent across all metrics
	_position_marker(community_check_marker, community_bar, GOAL_BAR_RATIO)
	_position_marker(community_crown_marker, community_bar, 1.0)
	community_crown_marker[0].position.y -= 2
	_position_marker(economy_check_marker, economy_bar, GOAL_BAR_RATIO)
	_position_marker(economy_crown_marker, economy_bar, 1.0)
	economy_crown_marker[0].position.y -= 2
	_position_marker(environment_check_marker, environment_bar, GOAL_BAR_RATIO)
	_position_marker(environment_crown_marker, environment_bar, 1.0)
	environment_crown_marker[0].position.y -= 2
	_position_marker(land_value_check_marker, land_value_bar, GOAL_BAR_RATIO)
	_position_marker(land_value_crown_marker, land_value_bar, 1.0)
	land_value_crown_marker[0].position.y -= 2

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
		community_value, community_bar,
		Global.community, comm_proj, community_goal, community_role_goal
	)
	_apply_metric_preview(
		economy_value, economy_bar,
		Global.economy, econ_proj, economy_goal, economy_role_goal
	)
	_apply_metric_preview(
		environment_value, environment_bar,
		Global.environment, env_proj, environment_goal, environment_role_goal
	)
	_apply_metric_preview(
		land_value_value, land_value_bar,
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
	value_label: Label, bar: ProgressBar,
	current: int, projected: int, goal: int, role_goal: int
) -> void:
	var delta := projected - current
	var color := COLOR_GREEN if delta > 0 else (COLOR_RED if delta < 0 else COLOR_DEFAULT_LABEL)

	# Show current → projected (delta) in value label
	var sign_str := "+" if delta > 0 else ""
	value_label.text = "%d → %d (%s%d)" % [current, projected, sign_str, delta]
	var val_settings := _original_value_settings.duplicate() as LabelSettings
	val_settings.font_color = color
	value_label.label_settings = val_settings

	# Bar fill using piecewise mapping (same as _update_metric)
	var bar_fill: float
	if goal <= 0 or role_goal <= 0:
		bar_fill = 0.0
	elif projected <= goal:
		bar_fill = (float(projected) / float(goal)) * GOAL_BAR_RATIO
	else:
		var bonus_frac := clampf(float(projected - goal) / float(role_goal - goal), 0.0, 1.0)
		bar_fill = GOAL_BAR_RATIO + bonus_frac * (1.0 - GOAL_BAR_RATIO)
	bar.value = clampf(bar_fill, 0.0, 1.0) * 100.0
	_update_bar_color(bar, projected, goal)


func clear_preview() -> void:
	_previewing = false
	_preview_card = null

	# Restore original shared LabelSettings (resets font colors)
	community_value.label_settings = _original_value_settings
	economy_value.label_settings = _original_value_settings
	environment_value.label_settings = _original_value_settings
	land_value_value.label_settings = _original_value_settings
	fund_value.label_settings = _original_fund_settings

	# Restore real values + progress bars
	_refresh_from_global()
