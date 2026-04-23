extends Control

const MetricsHelper = preload("res://scripts/metrics/MetricsTable.gd")

const CHECK_MARK_TEX := preload("res://assets/v1-pixel-art/check-mark.png")
const CROWN_TEX := preload("res://assets/v1-pixel-art/crown.png")

const METRIC_DEFS := [
	{ "key": "comm", "name": "Community Well-Being",
	  "bg": Color(0.851, 0.918, 0.996), "border": Color(0.204, 0.482, 0.902),
	  "role_key": "comm" },
	{ "key": "env", "name": "Environment",
	  "bg": Color(0.914, 0.961, 0.855), "border": Color(0.078, 0.616, 0.165),
	  "role_key": "env" },
	{ "key": "econ", "name": "Economy",
	  "bg": Color(0.980, 0.902, 0.749), "border": Color(0.890, 0.541, 0.086),
	  "role_key": "econ" },
	{ "key": "lv", "name": "Farmer's Land Value",
	  "bg": Color(0.969, 0.863, 0.863), "border": Color(0.678, 0.153, 0.153),
	  "role_key": "farm" },
]

const FUND_DEF := {
	"bg": Color(0.941, 0.922, 0.871), "border": Color(0.522, 0.035, 0.035)
}

@onready var title_label := $Background/Content/TitleLabel
@onready var subtitle_label := $Background/Content/SubtitleLabel
@onready var metrics_panel := $Background/Content/MetricsPanel
@onready var metrics_vbox := $Background/Content/MetricsPanel/PanelMargin/MetricsVBox
@onready var start_button := $Background/Content/StartButton

var _metric_rows: Array[Control] = []
var _progress_bars: Array[Dictionary] = []
var _bar_overlays: Array[Dictionary] = []

# Hover card (unified popup below hovered metric row)
var _hover_card: PanelContainer
var _hover_card_tween: Tween
var _hovered_row: Control = null
var _hc_overall_icon: TextureRect
var _hc_overall_icon_panel: PanelContainer
var _hc_overall_check: TextureRect
var _hc_overall_label: Label
var _hc_role_icon: TextureRect
var _hc_role_crown: TextureRect
var _hc_role_label: Label
var _hc_divider: ColorRect
var _hc_player_icon: TextureRect
var _hc_player_label: Label
var _hc_ability_icon: TextureRect
var _hc_ability_label: Label


func _ready() -> void:
	title_label.text = "Round %d" % Global.current_round
	_build_metric_rows()
	_hover_card = _create_hover_card()
	add_child(_hover_card)
	position_all_bar_extras.bind(_bar_overlays).call_deferred()
	_animate_entrance()


func _find_player_for_role(role_key: String) -> int:
	if Global.player1 == role_key: return 1
	if Global.player2 == role_key: return 2
	if Global.player3 == role_key: return 3
	if Global.player4 == role_key: return 4
	return 0


func _build_metric_rows() -> void:
	var values := {
		"comm": {"v": Global.community, "g": Global.community_goal, "rg": Global.ROLES["comm"]["goal_value"]},
		"env":  {"v": Global.environment, "g": Global.environment_goal, "rg": Global.ROLES["env"]["goal_value"]},
		"econ": {"v": Global.economy, "g": Global.economy_goal, "rg": Global.ROLES["econ"]["goal_value"]},
		"lv":   {"v": Global.landvalue, "g": Global.landvalue_goal, "rg": Global.ROLES["farm"]["goal_value"]},
	}
	var font = load("res://assets/fonts/Terminal-Grotesque-master/terminal-grotesque.ttf")

	for def in METRIC_DEFS:
		var d = values[def["key"]]
		var row = create_metric_row(def, font, d["v"], d["g"], d["rg"], _progress_bars, _bar_overlays)
		metrics_vbox.add_child(row)
		_metric_rows.append(row)
		row.mouse_entered.connect(_show_hover_card.bind(def, d["v"], d["g"], d["rg"], row))
		row.mouse_exited.connect(_hide_hover_card)

	# Divider before fund
	var divider := ColorRect.new()
	divider.custom_minimum_size = Vector2(0, 2)
	divider.color = Color(0.549, 0.251, 0.125, 0.35)
	metrics_vbox.add_child(divider)
	_metric_rows.append(divider)

	# Fund row (no hover signals)
	var fund_row = create_fund_row(font)
	metrics_vbox.add_child(fund_row)
	_metric_rows.append(fund_row)


static func create_metric_row(def: Dictionary, font: Font, value: int, goal: int, role_goal: int, progress_bars: Array, bar_overlays: Array) -> PanelContainer:
	# Wrap the HBox in a PanelContainer so hover highlight has a visible background
	var wrapper := PanelContainer.new()
	var wrapper_sb := StyleBoxFlat.new()
	wrapper_sb.bg_color = Color(0, 0, 0, 0)
	wrapper_sb.corner_radius_top_left = 6
	wrapper_sb.corner_radius_top_right = 6
	wrapper_sb.corner_radius_bottom_right = 6
	wrapper_sb.corner_radius_bottom_left = 6
	wrapper_sb.content_margin_left = 4
	wrapper_sb.content_margin_top = 2
	wrapper_sb.content_margin_right = 4
	wrapper_sb.content_margin_bottom = 2
	wrapper.add_theme_stylebox_override("panel", wrapper_sb)
	wrapper.mouse_filter = Control.MOUSE_FILTER_STOP

	var row := HBoxContainer.new()
	row.custom_minimum_size = Vector2(0, 52)
	row.add_theme_constant_override("separation", 14)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE

	# Icon in colored panel
	var icon_panel := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = def["bg"]
	sb.border_width_left = 2
	sb.border_width_top = 2
	sb.border_width_right = 2
	sb.border_width_bottom = 2
	sb.border_color = def["border"]
	sb.corner_radius_top_left = 8
	sb.corner_radius_top_right = 8
	sb.corner_radius_bottom_right = 8
	sb.corner_radius_bottom_left = 8
	sb.content_margin_left = 4
	sb.content_margin_top = 4
	sb.content_margin_right = 4
	sb.content_margin_bottom = 4
	icon_panel.add_theme_stylebox_override("panel", sb)
	icon_panel.custom_minimum_size = Vector2(42, 42)
	icon_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var icon := TextureRect.new()
	icon.custom_minimum_size = Vector2(30, 30)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.texture = load(Global.ROLES[def["role_key"]]["goal_icon"])
	icon.modulate = def["border"]
	icon_panel.add_child(icon)
	row.add_child(icon_panel)

	# Name label
	var name_lbl := Label.new()
	name_lbl.text = def["name"]
	name_lbl.add_theme_font_override("font", font)
	name_lbl.add_theme_font_size_override("font_size", 28)
	name_lbl.add_theme_color_override("font_color", Color(0.2, 0.2, 0.2))
	name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	name_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(name_lbl)

	# Value/Goal label
	var val_lbl := Label.new()
	val_lbl.text = "%d /%d" % [value, goal]
	val_lbl.add_theme_font_override("font", font)
	val_lbl.add_theme_font_size_override("font_size", 30)
	val_lbl.add_theme_color_override("font_color", def["border"])
	val_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	val_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	val_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(val_lbl)

	# Progress bar
	var bar := ProgressBar.new()
	bar.custom_minimum_size = Vector2(180, 14)
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bar.show_percentage = false
	bar.clip_contents = false
	var bar_bg := StyleBoxFlat.new()
	bar_bg.bg_color = Color(0.8, 0.8, 0.8)
	bar_bg.corner_radius_top_left = 5
	bar_bg.corner_radius_top_right = 5
	bar_bg.corner_radius_bottom_left = 5
	bar_bg.corner_radius_bottom_right = 5
	bar.add_theme_stylebox_override("background", bar_bg)

	# Piecewise fill: 0→goal = 0→75%, goal→role_goal = 75%→90%, overflow = 90%→100%
	var bar_fill: float
	if goal <= 0 or role_goal <= 0:
		bar_fill = 0.0
	elif value <= goal:
		bar_fill = (float(value) / float(goal)) * MetricsHelper.GOAL_BAR_RATIO
	elif value <= role_goal:
		var bonus_frac := float(value - goal) / float(role_goal - goal)
		bar_fill = MetricsHelper.GOAL_BAR_RATIO + bonus_frac * (MetricsHelper.ROLE_GOAL_BAR_RATIO - MetricsHelper.GOAL_BAR_RATIO)
	else:
		var overflow_max := role_goal + int(float(role_goal - goal) * 0.5)
		var overflow_frac := clampf(float(value - role_goal) / float(overflow_max - role_goal), 0.0, 1.0)
		bar_fill = MetricsHelper.ROLE_GOAL_BAR_RATIO + overflow_frac * (1.0 - MetricsHelper.ROLE_GOAL_BAR_RATIO)
	var target_val := clampf(bar_fill, 0.0, 1.0) * 100.0

	bar.value = 0
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	MetricsHelper._update_bar_color(bar, value, goal)
	progress_bars.append({"bar": bar, "target": target_val})
	row.add_child(bar)

	# Bonus zone overlay (dark tint over bonus portion)
	var overlay := Panel.new()
	var overlay_style := StyleBoxFlat.new()
	overlay_style.bg_color = Color(0, 0, 0, 0.15)
	overlay_style.corner_radius_top_right = 5
	overlay_style.corner_radius_bottom_right = 5
	overlay_style.corner_radius_top_left = 0
	overlay_style.corner_radius_bottom_left = 0
	overlay.add_theme_stylebox_override("panel", overlay_style)
	overlay.z_index = 1
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.add_child(overlay)

	# Check marker (at general goal)
	var check_color := MetricsHelper.COLOR_RED
	var check_marker := create_bar_marker(bar, CHECK_MARK_TEX, check_color, str(goal), check_color, 14)

	# Crown marker (at role goal)
	var crown_color := Color("#B8860B")
	var crown_marker := create_bar_marker(bar, CROWN_TEX, Color.WHITE, str(role_goal), crown_color, 18)

	bar_overlays.append({
		"bar": bar, "overlay": overlay,
		"check": check_marker, "crown": crown_marker,
	})

	# Player avatar (small role icon at end of row)
	var player_avatar := TextureRect.new()
	player_avatar.custom_minimum_size = Vector2(32, 32)
	player_avatar.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	player_avatar.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	player_avatar.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	player_avatar.texture = load(Global.ROLES[def["role_key"]]["texture"])
	player_avatar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	player_avatar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(player_avatar)

	wrapper.add_child(row)
	return wrapper


static func create_bar_marker(bar: ProgressBar, texture: Texture2D, icon_color: Color, number: String, number_color: Color, icon_size: int = 14) -> Array[Control]:
	var icon := TextureRect.new()
	icon.texture = texture
	icon.custom_minimum_size = Vector2(icon_size, icon_size)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.modulate = icon_color
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.z_index = 3
	bar.add_child(icon)

	var num_label := Label.new()
	num_label.text = number
	num_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	num_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	num_label.z_index = 3
	var num_settings := LabelSettings.new()
	num_settings.font_size = 15
	num_settings.font_color = number_color
	num_settings.outline_size = 2
	num_settings.outline_color = Color(0, 0, 0, 0.6)
	num_label.label_settings = num_settings
	bar.add_child(num_label)

	return [icon, num_label]


static func position_all_bar_extras(bar_overlays: Array) -> void:
	for info in bar_overlays:
		var bar: ProgressBar = info["bar"]
		var overlay: Panel = info["overlay"]
		var check: Array = info["check"]
		var crown: Array = info["crown"]

		# Overlay from GOAL_BAR_RATIO to end of bar (bonus + overflow zone)
		var x_start := MetricsHelper.GOAL_BAR_RATIO * bar.size.x
		overlay.position = Vector2(x_start, 0)
		overlay.size = Vector2(bar.size.x - x_start, bar.size.y)

		# Check at GOAL_BAR_RATIO, crown at ROLE_GOAL_BAR_RATIO
		position_bar_marker(check, bar, MetricsHelper.GOAL_BAR_RATIO)
		position_bar_marker(crown, bar, MetricsHelper.ROLE_GOAL_BAR_RATIO)
		crown[0].position.y -= 2  # nudge crown icon up to center in bar

		# Nudge number labels apart if they overlap
		var check_num: Label = check[1]
		var crown_num: Label = crown[1]
		var check_right := check_num.position.x + check_num.size.x
		var gap := 4.0
		if check_right + gap > crown_num.position.x:
			var mid := (check_num.position.x + crown_num.position.x + crown_num.size.x) * 0.5
			check_num.position.x = mid - check_num.size.x - gap * 0.5
			crown_num.position.x = mid + gap * 0.5
			check_num.position.x = maxf(check_num.position.x, 0)
			crown_num.position.x = minf(crown_num.position.x, bar.size.x - crown_num.size.x)


static func position_bar_marker(marker: Array, bar: ProgressBar, ratio: float) -> void:
	var icon_node: Control = marker[0]
	var num_label: Label = marker[1]

	var icon_size := icon_node.get_minimum_size()
	if icon_node.size.length() > 0:
		icon_size = icon_node.size
	var num_size := num_label.get_minimum_size()
	if num_label.size.length() > 0:
		num_size = num_label.size

	var bar_center_y := bar.size.y * 0.5
	var x := ratio * bar.size.x

	icon_node.position = Vector2(x - icon_size.x * 0.5, bar_center_y - icon_size.y * 0.5)
	icon_node.position.x = clampf(icon_node.position.x, 0, bar.size.x - icon_size.x)

	var num_x := icon_node.position.x + icon_size.x * 0.5 - num_size.x * 0.5
	num_x = clampf(num_x, 0, bar.size.x - num_size.x)
	num_label.position = Vector2(num_x, -num_size.y)


static func create_fund_row(font: Font) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.custom_minimum_size = Vector2(0, 52)
	row.add_theme_constant_override("separation", 14)

	# Icon in colored panel
	var icon_panel := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = FUND_DEF["bg"]
	sb.border_width_left = 2
	sb.border_width_top = 2
	sb.border_width_right = 2
	sb.border_width_bottom = 2
	sb.border_color = FUND_DEF["border"]
	sb.corner_radius_top_left = 8
	sb.corner_radius_top_right = 8
	sb.corner_radius_bottom_right = 8
	sb.corner_radius_bottom_left = 8
	sb.content_margin_left = 4
	sb.content_margin_top = 4
	sb.content_margin_right = 4
	sb.content_margin_bottom = 4
	icon_panel.add_theme_stylebox_override("panel", sb)
	icon_panel.custom_minimum_size = Vector2(42, 42)

	var icon := TextureRect.new()
	icon.custom_minimum_size = Vector2(30, 30)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.texture = load("res://assets/v1-pixel-art/icon-fund.png")
	icon.modulate = FUND_DEF["border"]
	icon_panel.add_child(icon)
	row.add_child(icon_panel)

	# Name label
	var name_lbl := Label.new()
	name_lbl.text = "Community Fund"
	name_lbl.add_theme_font_override("font", font)
	name_lbl.add_theme_font_size_override("font_size", 28)
	name_lbl.add_theme_color_override("font_color", Color(0.2, 0.2, 0.2))
	name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(name_lbl)

	# Value label
	var val_lbl := Label.new()
	val_lbl.text = "$%d" % Global.fund
	val_lbl.add_theme_font_override("font", font)
	val_lbl.add_theme_font_size_override("font_size", 30)
	val_lbl.add_theme_color_override("font_color", FUND_DEF["border"])
	val_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	val_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(val_lbl)

	return row


func _animate_entrance() -> void:
	# Hide everything initially
	title_label.modulate.a = 0
	subtitle_label.modulate.a = 0
	metrics_panel.self_modulate.a = 0
	start_button.modulate.a = 0
	for row in _metric_rows:
		row.modulate.a = 0

	var tw := create_tween()

	# 1. Title fades in
	tw.tween_property(title_label, "modulate:a", 1.0, 0.3)
	# 2. Subtitle fades in
	tw.parallel().tween_property(subtitle_label, "modulate:a", 1.0, 0.25).set_delay(0.15)
	# 3. Metrics panel background fades in
	tw.parallel().tween_property(metrics_panel, "self_modulate:a", 1.0, 0.3).set_delay(0.25)
	# 4. Each metric row fades in, staggered
	for i in _metric_rows.size():
		var row = _metric_rows[i]
		tw.parallel().tween_property(row, "modulate:a", 1.0, 0.25) \
			.set_delay(0.35 + 0.06 * i) \
			.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	# 5. Progress bars fill up
	var bar_start_delay := 0.35 + 0.06 * _metric_rows.size()
	for i in _progress_bars.size():
		var info = _progress_bars[i]
		tw.parallel().tween_property(info["bar"], "value", info["target"], 0.5) \
			.set_delay(bar_start_delay + 0.08 * i) \
			.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	# 6. Button fades in last
	tw.parallel().tween_property(start_button, "modulate:a", 1.0, 0.3) \
		.set_delay(bar_start_delay + 0.3)


# ── Hover card (unified popup below hovered metric row) ──────────────

func _create_hover_card() -> PanelContainer:
	var card := PanelContainer.new()
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.modulate.a = 0
	card.z_index = 100

	# Default panel style (border color updated dynamically per metric)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.992, 0.980, 0.902)
	sb.border_width_left = 3
	sb.border_width_top = 3
	sb.border_width_right = 3
	sb.border_width_bottom = 3
	sb.border_color = Color(0.549, 0.251, 0.125)
	sb.corner_radius_top_left = 14
	sb.corner_radius_top_right = 14
	sb.corner_radius_bottom_right = 14
	sb.corner_radius_bottom_left = 14
	sb.shadow_size = 6
	sb.shadow_offset = Vector2(3, 4)
	sb.content_margin_left = 20
	sb.content_margin_top = 14
	sb.content_margin_right = 20
	sb.content_margin_bottom = 14
	card.add_theme_stylebox_override("panel", sb)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(vbox)

	var font = load("res://assets/fonts/Terminal-Grotesque-master/terminal-grotesque.ttf")

	# Row 1: Overall goal  [metric_icon] "Overall Goal: 100"
	var row1 := HBoxContainer.new()
	row1.add_theme_constant_override("separation", 10)
	row1.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(row1)

	_hc_overall_icon_panel = PanelContainer.new()
	_hc_overall_icon_panel.custom_minimum_size = Vector2(36, 36)
	_hc_overall_icon_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row1.add_child(_hc_overall_icon_panel)

	_hc_overall_icon = TextureRect.new()
	_hc_overall_icon.custom_minimum_size = Vector2(28, 28)
	_hc_overall_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_hc_overall_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_hc_overall_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_hc_overall_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hc_overall_icon_panel.add_child(_hc_overall_icon)

	_hc_overall_check = TextureRect.new()
	_hc_overall_check.texture = CHECK_MARK_TEX
	_hc_overall_check.custom_minimum_size = Vector2(28, 28)
	_hc_overall_check.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_hc_overall_check.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_hc_overall_check.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_hc_overall_check.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_hc_overall_check.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row1.add_child(_hc_overall_check)

	_hc_overall_label = Label.new()
	_hc_overall_label.add_theme_font_override("font", font)
	_hc_overall_label.add_theme_font_size_override("font_size", 28)
	_hc_overall_label.add_theme_color_override("font_color", Color(0.25, 0.25, 0.25))
	_hc_overall_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_hc_overall_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row1.add_child(_hc_overall_label)

	# Row 2: Role goal  [role_icon] "Community Leader Goal: 125"
	var row2 := HBoxContainer.new()
	row2.add_theme_constant_override("separation", 10)
	row2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(row2)

	_hc_role_icon = TextureRect.new()
	_hc_role_icon.custom_minimum_size = Vector2(36, 36)
	_hc_role_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_hc_role_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_hc_role_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_hc_role_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row2.add_child(_hc_role_icon)

	_hc_role_crown = TextureRect.new()
	_hc_role_crown.texture = CROWN_TEX
	_hc_role_crown.custom_minimum_size = Vector2(28, 28)
	_hc_role_crown.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_hc_role_crown.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_hc_role_crown.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_hc_role_crown.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_hc_role_crown.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row2.add_child(_hc_role_crown)

	_hc_role_label = Label.new()
	_hc_role_label.add_theme_font_override("font", font)
	_hc_role_label.add_theme_font_size_override("font_size", 28)
	_hc_role_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_hc_role_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row2.add_child(_hc_role_label)

	# Divider
	_hc_divider = ColorRect.new()
	_hc_divider.custom_minimum_size = Vector2(0, 2)
	_hc_divider.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(_hc_divider)

	# Row 3: Player info  [role_icon] "Player 2 · 72/125 (58%)"
	var row3 := HBoxContainer.new()
	row3.add_theme_constant_override("separation", 10)
	row3.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(row3)

	_hc_player_icon = TextureRect.new()
	_hc_player_icon.custom_minimum_size = Vector2(36, 36)
	_hc_player_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_hc_player_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_hc_player_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_hc_player_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row3.add_child(_hc_player_icon)

	_hc_player_label = Label.new()
	_hc_player_label.add_theme_font_override("font", font)
	_hc_player_label.add_theme_font_size_override("font_size", 28)
	_hc_player_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_hc_player_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row3.add_child(_hc_player_label)

	# Row 4: Ability status (indented to align with labels above)
	var row4 := HBoxContainer.new()
	row4.add_theme_constant_override("separation", 10)
	row4.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(row4)

	var ability_spacer := Control.new()
	ability_spacer.custom_minimum_size = Vector2(36, 0)
	ability_spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row4.add_child(ability_spacer)

	_hc_ability_icon = TextureRect.new()
	_hc_ability_icon.texture = CHECK_MARK_TEX
	_hc_ability_icon.custom_minimum_size = Vector2(26, 26)
	_hc_ability_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_hc_ability_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_hc_ability_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_hc_ability_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_hc_ability_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row4.add_child(_hc_ability_icon)

	_hc_ability_label = Label.new()
	_hc_ability_label.add_theme_font_override("font", font)
	_hc_ability_label.add_theme_font_size_override("font_size", 26)
	_hc_ability_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_hc_ability_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row4.add_child(_hc_ability_label)

	return card


func _show_hover_card(def: Dictionary, value: int, goal: int, role_goal: int, row: Control) -> void:
	# Highlight hovered row via PanelContainer stylebox
	if _hovered_row and is_instance_valid(_hovered_row):
		var old_sb: StyleBoxFlat = _hovered_row.get_theme_stylebox("panel").duplicate()
		old_sb.bg_color = Color(0, 0, 0, 0)
		_hovered_row.add_theme_stylebox_override("panel", old_sb)
	_hovered_row = row
	var highlight_sb: StyleBoxFlat = row.get_theme_stylebox("panel").duplicate()
	highlight_sb.bg_color = Color(0.92, 0.86, 0.72, 0.7)
	row.add_theme_stylebox_override("panel", highlight_sb)

	var border_color: Color = def["border"]
	var bg_color: Color = def["bg"]

	# Update card border color to match metric
	var sb: StyleBoxFlat = _hover_card.get_theme_stylebox("panel").duplicate()
	sb.border_color = border_color
	_hover_card.add_theme_stylebox_override("panel", sb)

	# Row 1: Overall goal
	_hc_overall_icon.texture = load(Global.ROLES[def["role_key"]]["goal_icon"])
	_hc_overall_icon.modulate = border_color
	_hc_overall_check.modulate = Color("#E74C3C")
	_hc_overall_label.text = "Overall Goal: %d" % goal

	var icon_sb := StyleBoxFlat.new()
	icon_sb.bg_color = bg_color
	icon_sb.border_width_left = 2
	icon_sb.border_width_top = 2
	icon_sb.border_width_right = 2
	icon_sb.border_width_bottom = 2
	icon_sb.border_color = border_color
	icon_sb.corner_radius_top_left = 6
	icon_sb.corner_radius_top_right = 6
	icon_sb.corner_radius_bottom_right = 6
	icon_sb.corner_radius_bottom_left = 6
	icon_sb.content_margin_left = 3
	icon_sb.content_margin_top = 3
	icon_sb.content_margin_right = 3
	icon_sb.content_margin_bottom = 3
	_hc_overall_icon_panel.add_theme_stylebox_override("panel", icon_sb)

	# Row 2: Role goal
	_hc_role_icon.texture = load(Global.ROLES[def["role_key"]]["texture"])
	_hc_role_label.text = "%s Goal: %d" % [Global.ROLES[def["role_key"]]["name"], role_goal]
	_hc_role_label.add_theme_color_override("font_color", Color(0.25, 0.25, 0.25))

	# Divider color
	_hc_divider.color = border_color.lerp(Color(0.5, 0.5, 0.5), 0.5)
	_hc_divider.modulate.a = 0.4

	# Row 3: Player info
	var player_num := _find_player_for_role(def["role_key"])
	var player_text := "Player %d" % player_num if player_num > 0 else "Unassigned"
	var pct := 0
	if role_goal > 0:
		pct = int(float(value) / float(role_goal) * 100.0)
	_hc_player_icon.texture = load(Global.ROLES[def["role_key"]]["texture"])
	_hc_player_label.text = "%s  \u00b7  %d/%d (%d%%)" % [player_text, value, role_goal, pct]
	_hc_player_label.add_theme_color_override("font_color", border_color.lerp(Color(0.15, 0.15, 0.15), 0.3))

	# Row 4: Ability status
	var ability_used: bool = Global.used_ability.get(def["role_key"], false)
	if ability_used:
		_hc_ability_icon.visible = true
		_hc_ability_icon.modulate = Color(0.4, 0.4, 0.4)
		_hc_ability_label.text = "Ability used"
		_hc_ability_label.add_theme_color_override("font_color", Color(0.4, 0.4, 0.4))
	else:
		_hc_ability_icon.visible = false
		_hc_ability_label.text = "Ability ready"
		_hc_ability_label.add_theme_color_override("font_color", border_color.lerp(Color(0.2, 0.2, 0.2), 0.4))

	# Position below the row, centered
	var card_x := row.global_position.x + (row.size.x - _hover_card.size.x) * 0.5
	var card_y := row.global_position.y + row.size.y + 6
	_hover_card.position = Vector2(card_x, card_y)

	# Fade in
	if _hover_card_tween and _hover_card_tween.is_valid():
		_hover_card_tween.kill()
	_hover_card_tween = create_tween()
	_hover_card_tween.tween_property(_hover_card, "modulate:a", 1.0, 0.15)


func _hide_hover_card() -> void:
	if _hovered_row and is_instance_valid(_hovered_row):
		var old_sb: StyleBoxFlat = _hovered_row.get_theme_stylebox("panel").duplicate()
		old_sb.bg_color = Color(0, 0, 0, 0)
		_hovered_row.add_theme_stylebox_override("panel", old_sb)
		_hovered_row = null
	if _hover_card_tween and _hover_card_tween.is_valid():
		_hover_card_tween.kill()
	_hover_card_tween = create_tween()
	_hover_card_tween.tween_property(_hover_card, "modulate:a", 0.0, 0.1)


func start() -> void:
	get_tree().change_scene_to_file("res://scenes/game_structure/GameScene.tscn")
