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

# Goal icon labels (on bar)
var community_check_marker: Label
var community_crown_marker: Label
var economy_check_marker: Label
var economy_crown_marker: Label
var environment_check_marker: Label
var environment_crown_marker: Label
var land_value_check_marker: Label
var land_value_crown_marker: Label

# -------------------------------------------------------------------
# NODE REFERENCES
# -------------------------------------------------------------------

# Community metric nodes
@onready var community_cell: Panel = $PanelBackground/MarginContainer/VBoxContainer/MetricsGrid/CommunityCell
@onready var community_value: Label = $PanelBackground/MarginContainer/VBoxContainer/MetricsGrid/CommunityCell/HBoxContainer/ValueContainer/NameValueRow/ValueLabel
@onready var community_bar: ProgressBar = $PanelBackground/MarginContainer/VBoxContainer/MetricsGrid/CommunityCell/HBoxContainer/ValueContainer/ProgressBar
@onready var community_name: Label = $PanelBackground/MarginContainer/VBoxContainer/MetricsGrid/CommunityCell/HBoxContainer/ValueContainer/NameValueRow/NameLabel

# Economy metric nodes
@onready var economy_cell: Panel = $PanelBackground/MarginContainer/VBoxContainer/MetricsGrid/EconomyCell
@onready var economy_value: Label = $PanelBackground/MarginContainer/VBoxContainer/MetricsGrid/EconomyCell/HBoxContainer/ValueContainer/NameValueRow/ValueLabel
@onready var economy_bar: ProgressBar = $PanelBackground/MarginContainer/VBoxContainer/MetricsGrid/EconomyCell/HBoxContainer/ValueContainer/ProgressBar
@onready var economy_name: Label = $PanelBackground/MarginContainer/VBoxContainer/MetricsGrid/EconomyCell/HBoxContainer/ValueContainer/NameValueRow/NameLabel

# Environment metric nodes
@onready var environment_cell: Panel = $PanelBackground/MarginContainer/VBoxContainer/MetricsGrid/EnvironmentCell
@onready var environment_value: Label = $PanelBackground/MarginContainer/VBoxContainer/MetricsGrid/EnvironmentCell/HBoxContainer/ValueContainer/NameValueRow/ValueLabel
@onready var environment_bar: ProgressBar = $PanelBackground/MarginContainer/VBoxContainer/MetricsGrid/EnvironmentCell/HBoxContainer/ValueContainer/ProgressBar
@onready var environment_name: Label = $PanelBackground/MarginContainer/VBoxContainer/MetricsGrid/EnvironmentCell/HBoxContainer/ValueContainer/NameValueRow/NameLabel

# Land value metric nodes
@onready var land_value_cell: Panel = $PanelBackground/MarginContainer/VBoxContainer/MetricsGrid/LandValueCell
@onready var land_value_value: Label = $PanelBackground/MarginContainer/VBoxContainer/MetricsGrid/LandValueCell/HBoxContainer/ValueContainer/NameValueRow/ValueLabel
@onready var land_value_bar: ProgressBar = $PanelBackground/MarginContainer/VBoxContainer/MetricsGrid/LandValueCell/HBoxContainer/ValueContainer/ProgressBar
@onready var land_value_name: Label = $PanelBackground/MarginContainer/VBoxContainer/MetricsGrid/LandValueCell/HBoxContainer/ValueContainer/NameValueRow/NameLabel

# Fund metric nodes
@onready var fund_cell: Panel = $PanelBackground/MarginContainer/VBoxContainer/MetricsGrid/FundCell
@onready var fund_value: Label = $PanelBackground/MarginContainer/VBoxContainer/MetricsGrid/FundCell/HBoxContainer/ValueContainer/NameValueRow/ValueLabel
@onready var fund_bar: ProgressBar = $PanelBackground/MarginContainer/VBoxContainer/MetricsGrid/FundCell/HBoxContainer/ValueContainer/ProgressBar
@onready var fund_name: Label = $PanelBackground/MarginContainer/VBoxContainer/MetricsGrid/FundCell/HBoxContainer/ValueContainer/NameValueRow/NameLabel
@onready var fund_coins_label: Label = $PanelBackground/MarginContainer/VBoxContainer/MetricsGrid/FundCell/HBoxContainer/ValueContainer/NameValueRow/CoinsLabel

# Preview state
var _previewing: bool = false
var _preview_card: LandOptionCardData = null
var _original_value_settings: LabelSettings
var _original_fund_settings: LabelSettings
var _preview_value_settings: LabelSettings
var _preview_tween: Tween

const FULL_CELL_SIZE := Vector2(250, 36)

# -------------------------------------------------------------------
# COLOR CONSTANTS
# -------------------------------------------------------------------

const COLOR_RED := Color("#E74C3C")
const COLOR_YELLOW := Color("#F1C40F")
const COLOR_GREEN := Color("#27AE60")
const COLOR_DEFAULT_LABEL := Color(0.2, 0.2, 0.2)

# Visual position of the general goal check on the bar (0-1).
# All metrics use the same ratio so check-to-crown distance is consistent.
const GOAL_BAR_RATIO := 0.60
# Crown (role goal) sits at 90%, leaving 10% overflow room beyond it.
const ROLE_GOAL_BAR_RATIO := 0.90

# -------------------------------------------------------------------
# READY
# -------------------------------------------------------------------

func _ready() -> void:
	# Store original LabelSettings for preview restore
	_original_value_settings = community_value.label_settings
	_original_fund_settings = fund_value.label_settings

	# Smaller font for preview text so it fits inline
	_preview_value_settings = _original_value_settings.duplicate() as LabelSettings
	_preview_value_settings.font_size = 14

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

	# Create goal markers (icon on bar)
	var check_color := COLOR_RED
	var crown_color := Color("#B8860B")

	community_check_marker = _create_goal_marker(community_bar, "✓", check_color)
	community_crown_marker = _create_goal_marker(community_bar, "♛", crown_color, 18)
	economy_check_marker = _create_goal_marker(economy_bar, "✓", check_color)
	economy_crown_marker = _create_goal_marker(economy_bar, "♛", crown_color, 18)
	environment_check_marker = _create_goal_marker(environment_bar, "✓", check_color)
	environment_crown_marker = _create_goal_marker(environment_bar, "♛", crown_color, 18)
	land_value_check_marker = _create_goal_marker(land_value_bar, "✓", check_color)
	land_value_crown_marker = _create_goal_marker(land_value_bar, "♛", crown_color, 18)

	# Position overlays/dividers/callouts after layout is ready
	_position_all_overlays.call_deferred()

	# Reposition on bar resize
	community_bar.resized.connect(_position_all_overlays)
	economy_bar.resized.connect(_position_all_overlays)
	environment_bar.resized.connect(_position_all_overlays)
	land_value_bar.resized.connect(_position_all_overlays)

	# Divider above fund cell
	var metrics_grid = fund_cell.get_parent()
	var fund_idx = fund_cell.get_index()
	# Top spacer above divider
	var top_spacer := Control.new()
	top_spacer.custom_minimum_size = Vector2(0, 4)
	top_spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	metrics_grid.add_child(top_spacer)
	metrics_grid.move_child(top_spacer, fund_idx)

	# Divider line
	var gold_divider := ColorRect.new()
	gold_divider.custom_minimum_size = Vector2(0, 3)
	gold_divider.color = Color(0.506, 0.055, 0.055, 0.8)
	gold_divider.mouse_filter = Control.MOUSE_FILTER_IGNORE
	metrics_grid.add_child(gold_divider)
	metrics_grid.move_child(gold_divider, fund_idx + 1)

	# Bottom spacer below divider
	var bottom_spacer := Control.new()
	bottom_spacer.custom_minimum_size = Vector2(0, 4)
	bottom_spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	metrics_grid.add_child(bottom_spacer)
	metrics_grid.move_child(bottom_spacer, fund_idx + 2)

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


func animate_metrics_with_delta(from_values: Dictionary, to_values: Dictionary, duration: float = 0.5) -> void:
	# Reuses _apply_metric_preview (label formatting + bar tween) and the
	# existing fund preview pattern from show_preview().
	_preview_tween = create_tween()

	# 4 main metrics — delegate to _apply_metric_preview
	_apply_metric_preview(
		community_value, community_bar,
		from_values["comm"], to_values["comm"], community_goal, community_role_goal
	)
	_apply_metric_preview(
		economy_value, economy_bar,
		from_values["econ"], to_values["econ"], economy_goal, economy_role_goal
	)
	_apply_metric_preview(
		environment_value, environment_bar,
		from_values["env"], to_values["env"], environment_goal, environment_role_goal
	)
	_apply_metric_preview(
		land_value_value, land_value_bar,
		from_values["lv"], to_values["lv"], land_value_goal, land_value_role_goal
	)

	# Fund — same pattern as show_preview()
	var fund_from: int = from_values["fund"]
	var fund_to: int = to_values["fund"]
	var fund_delta := fund_to - fund_from
	var sign_str := "+" if fund_delta >= 0 else ""
	fund_coins_label.visible = false
	var fund_settings := _original_fund_settings.duplicate() as LabelSettings
	fund_value.text = "%d → %d (%s%d)" % [fund_from, fund_to, sign_str, fund_delta]
	if fund_delta < 0:
		fund_settings.font_color = COLOR_RED
	elif fund_delta > 0:
		fund_settings.font_color = COLOR_GREEN
	fund_value.label_settings = fund_settings

	var fund_percent := clampf(float(fund_to) / float(fund_goal), 0.0, 1.0) if fund_goal > 0 else 0.0
	_apply_fund_bar_color(fund_bar)
	_preview_tween.set_parallel(true).tween_property(fund_bar, "value", fund_percent * 100.0, duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

# -------------------------------------------------------------------
# INTERNAL HELPERS
# -------------------------------------------------------------------

static func _update_metric(label: Label, bar: ProgressBar, value: int, goal: int, role_goal: int) -> void:
	label.text = str(value)

	# Piecewise fill:
	#   0→goal       = 0→GOAL_BAR_RATIO (0.75)
	#   goal→role_goal = GOAL_BAR_RATIO→ROLE_GOAL_BAR_RATIO (0.90)
	#   role_goal→(role_goal*1.25) = ROLE_GOAL_BAR_RATIO→1.0 (overflow)
	var bar_fill: float
	if goal <= 0 or role_goal <= 0:
		bar_fill = 0.0
	elif value <= goal:
		bar_fill = (float(value) / float(goal)) * GOAL_BAR_RATIO
	elif value <= role_goal:
		var bonus_frac := float(value - goal) / float(role_goal - goal)
		bar_fill = GOAL_BAR_RATIO + bonus_frac * (ROLE_GOAL_BAR_RATIO - GOAL_BAR_RATIO)
	else:
		var overflow_max := role_goal + int(float(role_goal - goal) * 0.5)
		var overflow_frac := clampf(float(value - role_goal) / float(overflow_max - role_goal), 0.0, 1.0)
		bar_fill = ROLE_GOAL_BAR_RATIO + overflow_frac * (1.0 - ROLE_GOAL_BAR_RATIO)
	bar.value = clampf(bar_fill, 0.0, 1.0) * 100.0

	_update_bar_color(bar, value, goal)

static func _update_fund_metric(label: Label, bar: ProgressBar, value: int, goal: int) -> void:
	label.text = str(value)

	var percent := clampf(float(value) / float(goal), 0.0, 1.0) if goal > 0 else 0.0
	bar.value = percent * 100.0
	_apply_fund_bar_color(bar)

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

static func _apply_fund_bar_color(bar: ProgressBar) -> void:
	var fill_style := StyleBoxFlat.new()
	fill_style.bg_color = Color(0.522, 0.035, 0.035, 1)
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


func _create_goal_marker(bar: ProgressBar, icon: String, color: Color, icon_font_size: int = 14) -> Label:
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
	return icon_label

func _position_overlay(overlay: Panel, bar: ProgressBar, _general_goal: int, _role_goal: int) -> void:
	# Overlay spans from general goal to end of bar (bonus + overflow zone)
	var x_start := GOAL_BAR_RATIO * bar.size.x
	overlay.position = Vector2(x_start, 0)
	overlay.size = Vector2(bar.size.x - x_start, bar.size.y)

func _position_marker(marker: Label, bar: ProgressBar, ratio: float) -> void:
	var icon_size := marker.get_minimum_size()
	if marker.size.length() > 0:
		icon_size = marker.size

	var bar_center_y := bar.size.y * 0.5
	var x := ratio * bar.size.x

	marker.position = Vector2(x - icon_size.x * 0.5, bar_center_y - icon_size.y * 0.5)
	marker.position.x = clampf(marker.position.x, 0, bar.size.x - icon_size.x)

func _position_all_overlays() -> void:
	_position_overlay(community_overlay, community_bar, community_goal, community_role_goal)
	_position_overlay(economy_overlay, economy_bar, economy_goal, economy_role_goal)
	_position_overlay(environment_overlay, environment_bar, environment_goal, environment_role_goal)
	_position_overlay(land_value_overlay, land_value_bar, land_value_goal, land_value_role_goal)

	# Check markers at GOAL_BAR_RATIO, crown markers at ROLE_GOAL_BAR_RATIO
	_position_marker(community_check_marker, community_bar, GOAL_BAR_RATIO)
	_position_marker(community_crown_marker, community_bar, ROLE_GOAL_BAR_RATIO)
	community_crown_marker.position.y -= 2
	_position_marker(economy_check_marker, economy_bar, GOAL_BAR_RATIO)
	_position_marker(economy_crown_marker, economy_bar, ROLE_GOAL_BAR_RATIO)
	economy_crown_marker.position.y -= 2
	_position_marker(environment_check_marker, environment_bar, GOAL_BAR_RATIO)
	_position_marker(environment_crown_marker, environment_bar, ROLE_GOAL_BAR_RATIO)
	environment_crown_marker.position.y -= 2
	_position_marker(land_value_check_marker, land_value_bar, GOAL_BAR_RATIO)
	_position_marker(land_value_crown_marker, land_value_bar, ROLE_GOAL_BAR_RATIO)
	land_value_crown_marker.position.y -= 2

# -------------------------------------------------------------------
# METRIC PREVIEW
# -------------------------------------------------------------------

func show_preview(card_data: LandOptionCardData, land_type: int) -> void:
	# Kill any in-flight preview tween
	if _preview_tween and _preview_tween.is_valid():
		_preview_tween.kill()

	_previewing = true
	_preview_card = card_data

	# Create a single tween for all 5 bar animations in parallel
	_preview_tween = create_tween()

	# Compute projected values
	var comm_proj := Global.community + card_data.comm
	var econ_proj := Global.economy + card_data.econ
	var env_proj := Global.environment + card_data.env
	var lv_proj := Global.landvalue
	if land_type == 3:
		lv_proj += card_data.land_value
	var fund_proj := Global.fund - card_data.cost

	# Update the 4 main metrics (labels + colors instantly, bars tweened)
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
	fund_coins_label.visible = false
	var fund_delta := -card_data.cost
	var delta_str := "(-%d)" % card_data.cost if fund_delta < 0 else "(+%d)" % abs(fund_delta)
	var fund_settings := _original_fund_settings.duplicate() as LabelSettings
	fund_value.text = "%d → %d %s" % [Global.fund, fund_proj, delta_str]
	if fund_delta < 0:
		fund_settings.font_color = COLOR_RED
	elif fund_delta > 0:
		fund_settings.font_color = COLOR_GREEN
	fund_value.label_settings = fund_settings

	var fund_percent := clampf(float(fund_proj) / float(fund_goal), 0.0, 1.0) if fund_goal > 0 else 0.0
	_apply_fund_bar_color(fund_bar)
	_preview_tween.set_parallel(true).tween_property(fund_bar, "value", fund_percent * 100.0, 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _apply_metric_preview(
	value_label: Label, bar: ProgressBar,
	current: int, projected: int, goal: int, role_goal: int
) -> void:
	var delta := projected - current
	var color := COLOR_GREEN if delta > 0 else (COLOR_RED if delta < 0 else COLOR_DEFAULT_LABEL)

	# Show current → projected (delta) in value label with smaller font
	var sign_str := "+" if delta >= 0 else ""
	value_label.text = "%d → %d (%s%d)" % [current, projected, sign_str, delta]
	var val_settings := _preview_value_settings.duplicate() as LabelSettings
	val_settings.font_color = color
	value_label.label_settings = val_settings

	# Bar fill using piecewise mapping (same as _update_metric)
	var bar_fill: float
	if goal <= 0 or role_goal <= 0:
		bar_fill = 0.0
	elif projected <= goal:
		bar_fill = (float(projected) / float(goal)) * GOAL_BAR_RATIO
	elif projected <= role_goal:
		var bonus_frac := float(projected - goal) / float(role_goal - goal)
		bar_fill = GOAL_BAR_RATIO + bonus_frac * (ROLE_GOAL_BAR_RATIO - GOAL_BAR_RATIO)
	else:
		var overflow_max := role_goal + int(float(role_goal - goal) * 0.5)
		var overflow_frac := clampf(float(projected - role_goal) / float(overflow_max - role_goal), 0.0, 1.0)
		bar_fill = ROLE_GOAL_BAR_RATIO + overflow_frac * (1.0 - ROLE_GOAL_BAR_RATIO)

	# Color updates instantly, bar value tweens
	var target_value := clampf(bar_fill, 0.0, 1.0) * 100.0
	_update_bar_color(bar, projected, goal)
	_preview_tween.set_parallel(true).tween_property(bar, "value", target_value, 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func clear_preview() -> void:
	# Kill any in-flight preview tween
	if _preview_tween and _preview_tween.is_valid():
		_preview_tween.kill()

	# Save current bar positions (the preview positions) before restoring
	var saved_bars := {
		"community": community_bar.value,
		"economy": economy_bar.value,
		"environment": environment_bar.value,
		"land_value": land_value_bar.value,
		"fund": fund_bar.value,
	}

	_previewing = false
	_preview_card = null

	# Restore original shared LabelSettings (resets font colors)
	community_value.label_settings = _original_value_settings
	economy_value.label_settings = _original_value_settings
	environment_value.label_settings = _original_value_settings
	land_value_value.label_settings = _original_value_settings
	fund_value.label_settings = _original_fund_settings
	fund_coins_label.visible = true

	# Restore real values + progress bars (sets labels, colors, and bar values instantly)
	_refresh_from_global()

	# Capture the real target bar values that _refresh_from_global just set
	var targets := {
		"community": community_bar.value,
		"economy": economy_bar.value,
		"environment": environment_bar.value,
		"land_value": land_value_bar.value,
		"fund": fund_bar.value,
	}

	# Reset bars to their preview positions, then tween to real targets
	community_bar.value = saved_bars["community"]
	economy_bar.value = saved_bars["economy"]
	environment_bar.value = saved_bars["environment"]
	land_value_bar.value = saved_bars["land_value"]
	fund_bar.value = saved_bars["fund"]

	_preview_tween = create_tween()
	_preview_tween.set_parallel(true)
	_preview_tween.tween_property(community_bar, "value", targets["community"], 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_preview_tween.tween_property(economy_bar, "value", targets["economy"], 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_preview_tween.tween_property(environment_bar, "value", targets["environment"], 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_preview_tween.tween_property(land_value_bar, "value", targets["land_value"], 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_preview_tween.tween_property(fund_bar, "value", targets["fund"], 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
