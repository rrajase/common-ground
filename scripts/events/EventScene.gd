extends Control

const DATA_PATH := "res://assets/cards/event_cards/data/"

# -------------------------------------------------------------------
# METRIC DEFINITIONS (matches ProjectCard / LandOptionCard style)
# -------------------------------------------------------------------

const METRIC_DEFS := [
	{ "key": "env",  "atlas_region": Rect2(80, 0, 16, 16),
	  "bg": Color(0.914, 0.961, 0.855), "border": Color(0.078, 0.616, 0.165),
	  "icon_color": Color(0.078, 0.616, 0.165),
	  "icon_tex": "res://assets/v1-pixel-art/icon-environment.png"},
	{ "key": "econ", "atlas_region": Rect2(16, 16, 16, 16),
	  "bg": Color(0.980, 0.902, 0.749), "border": Color(0.890, 0.541, 0.086),
	  "icon_color": Color(0.890, 0.541, 0.086),
	  "icon_tex": "res://assets/v1-pixel-art/icon-economy.png" },
	{ "key": "comm", "atlas_region": Rect2(32, 32, 16, 16),
	  "bg": Color(0.851, 0.918, 0.996), "border": Color(0.204, 0.482, 0.902),
	  "icon_color": Color(0.204, 0.482, 0.902),
	  "icon_tex": "res://assets/v1-pixel-art/icon-community.png" },
	{ "key": "lv",   "atlas_region": Rect2(16, 0, 16, 16),
	  "bg": Color(0.969, 0.863, 0.863), "border": Color(0.678, 0.153, 0.153),
	  "icon_color": Color(0.678, 0.153, 0.153),
	  "icon_tex": "res://assets/v1-pixel-art/icon-farmvalue.png" },
	{ "key": "fund", "atlas_region": Rect2(-1, -1, -1, -1),
	  "bg": Color(0.941, 0.922, 0.871), "border": Color(0.522, 0.035, 0.035),
	  "icon_color": Color("#5C0D0D"),
	  "icon_tex": "res://assets/v1-pixel-art/icon-fund.png" },
]

const METRIC_BG_INACTIVE     := Color(0.93, 0.93, 0.93)
const METRIC_BORDER_INACTIVE := Color(0.78, 0.78, 0.78)
const METRIC_TEXT_INACTIVE   := Color(0.60, 0.60, 0.60)

# -------------------------------------------------------------------
# DATA
# -------------------------------------------------------------------

var all_events: Array = []        # Array[EventCardData]
var chosen_event: EventCardData
var protection_count: int = 0

# -------------------------------------------------------------------
# NODES
# -------------------------------------------------------------------

@onready var loading_box: Control      = $Background/Content/LoadingBox
@onready var chosen_box: Control       = $Background/Content/ChosenBox
@onready var effects_box: Control      = $Background/Content/EffectsBox
@onready var start_box: Control        = $Background/Content/StartBox

@onready var loading_label: Label      = $Background/Content/LoadingBox/VBox/LoadingLabel
@onready var shuffle_label: Label      = $Background/Content/LoadingBox/VBox/ShuffleLabel
@onready var event_name_label: Label   = $Background/Content/ChosenBox/VBox/EventCardPanel/EventNameLabel
@onready var chosen_desc: Label        = $Background/Content/ChosenBox/VBox/EventCardPanel/ChosenDesc
@onready var protection_label: Label   = $Background/Content/EffectsBox/VBox/Protection/ProtectionLabel

@onready var start_button: Button      = $Background/Content/StartBox/StartButton
@onready var chosen_next_btn: Button   = $Background/Content/ChosenBox/VBox/NextButton
@onready var effects_next_btn: Button  = $Background/Content/EffectsBox/VBox/NextButton

@onready var effects_row: HBoxContainer = $Background/Content/EffectsBox/VBox/EffectsRow
@onready var panel0: Panel             = $Background/Content/EffectsBox/VBox/EffectsRow/Panel0
@onready var panel1: Panel             = $Background/Content/EffectsBox/VBox/EffectsRow/Panel1
@onready var panel2: Panel             = $Background/Content/EffectsBox/VBox/EffectsRow/Panel2

# Header labels for effect panels
@onready var header0: Label = $Background/Content/EffectsBox/VBox/HeadersRow/Header0
@onready var header1: Label = $Background/Content/EffectsBox/VBox/HeadersRow/Header1
@onready var header2: Label = $Background/Content/EffectsBox/VBox/HeadersRow/Header2

@onready var main_timer: Timer         = $MainTimer
@onready var shuffle_timer: Timer      = $ShuffleTimer

# Icon row (bottom)
@onready var icons_row: HBoxContainer = $Background/Content/IconsRow
@onready var icon_panels: Array = [
	$Background/Content/IconsRow/Icon0,
	$Background/Content/IconsRow/Icon1,
	$Background/Content/IconsRow/Icon2,
]

@onready var icon_textures: Array = [
	$Background/Content/IconsRow/Icon0/Icon0Texture,
	$Background/Content/IconsRow/Icon1/Icon1Texture,
	$Background/Content/IconsRow/Icon2/Icon2Texture,
]

# -------------------------------------------------------------------
# VISUAL CONSTANTS
# -------------------------------------------------------------------

const ICON_GRAY      := Color(0.75, 0.75, 0.75, 1.0)  # lighter gray for inactive icons
const ICON_NORMAL    := Color(1, 1, 1, 1)

const ICON_RING_COLORS := [
	Color("#8C4020"),  # drought
	Color("#3FB9FF"),  # flood
	Color("#E77A3A"),  # heatwave
]

# Light tint fills for selected icon circles (colored fill + glow)
const ICON_RING_FILLS := [
	Color(0.55, 0.25, 0.12, 0.25),  # drought — warm brown tint
	Color(0.25, 0.72, 1.0, 0.25),   # flood — soft blue tint
	Color(0.91, 0.48, 0.23, 0.25),  # heatwave — soft orange tint
]

const ICON_RING_BG_DEFAULT    := Color(0.96, 0.93, 0.87, 1.0)
const ICON_RING_BORDER_DEFAULT := Color(0.82, 0.76, 0.66, 1.0)

const PANEL_BG_ACTIVE      := Color("#FFF3C4")  # yellow
const PANEL_BG_INACTIVE    := Color("#E6E6E6")  # gray
const PANEL_BORDER_ACTIVE  := Color("#DF5718")  # orange
const PANEL_BORDER_INACTIVE:= Color("#BEBEBE")

const PANEL_BORDER_WIDTH_ACTIVE   := 6
const PANEL_BORDER_WIDTH_INACTIVE := 3

const HEADER_COLOR_ACTIVE   := Color("#DF5718")  # orange
const HEADER_COLOR_INACTIVE := Color(0.4, 0.4, 0.4, 1)  # gray

const TEXT_ACTIVE   := Color(0.15, 0.15, 0.15)
const TEXT_INACTIVE := Color(0.65, 0.65, 0.65)

const ICON_FULL  := Color(1, 1, 1, 1)
const ICON_FADED := Color(1, 1, 1, 0.55)

# -------------------------------------------------------------------
# EFFECT PANEL STRUCTURE
# panel_items[i] = Array of { "icon", "label", "panel_container", "stylebox", "def" }
# -------------------------------------------------------------------

var effect_panels: Array = []
var panel_items: Array = []

# -------------------------------------------------------------------
# READY
# -------------------------------------------------------------------

func _ready() -> void:
	randomize()
	_load_events()

	# Cache effect panels
	effect_panels = [panel0, panel1, panel2]

	# For each panel, build color-coded metric UI programmatically
	for panel in effect_panels:
		var stats_node: GridContainer = panel.get_node("Stats")
		panel_items.append(_build_panel_metrics(stats_node))

	# Set up bottom icons array colors
	_reset_icons()

	_show_start_state()

# -------------------------------------------------------------------
# LOAD EVENT DATA
# -------------------------------------------------------------------

func _load_events() -> void:
	all_events.clear()

	var dir := DirAccess.open(DATA_PATH)
	if dir == null:
		push_error("Could not open event data folder: " + DATA_PATH)
		return

	dir.list_dir_begin()
	var file_name := dir.get_next()
	while file_name != "":
		if file_name.ends_with(".tres"):
			var resource := load(DATA_PATH + file_name)
			if resource != null:
				all_events.append(resource)
		file_name = dir.get_next()
	dir.list_dir_end()

# -------------------------------------------------------------------
# BUILD METRIC UI
# -------------------------------------------------------------------

func _build_panel_metrics(stats_grid: GridContainer) -> Array:
	var atlas = load("res://assets/sprout-lands-ui/All Icons.png")
	var fund_tex = load("res://assets/v1-pixel-art/icon-fund.png")
	var font = load("res://fonts/VT323-Regular.ttf")
	var items: Array = []

	for def in METRIC_DEFS:
		# --- PanelContainer with StyleBoxFlat ---
		var pc := PanelContainer.new()
		var sb := StyleBoxFlat.new()
		sb.bg_color = def["bg"]
		sb.border_width_left = 2
		sb.border_width_top = 2
		sb.border_width_right = 2
		sb.border_width_bottom = 2
		sb.border_color = def["border"]
		sb.corner_radius_top_left = 6
		sb.corner_radius_top_right = 6
		sb.corner_radius_bottom_right = 6
		sb.corner_radius_bottom_left = 6
		sb.content_margin_left = 6
		sb.content_margin_top = 2
		sb.content_margin_right = 6
		sb.content_margin_bottom = 2
		pc.add_theme_stylebox_override("panel", sb)
		pc.size_flags_horizontal = Control.SIZE_FILL + Control.SIZE_EXPAND
		pc.size_flags_vertical = Control.SIZE_FILL + Control.SIZE_EXPAND

		# --- HBoxContainer ---
		var hbox := HBoxContainer.new()
		hbox.alignment = BoxContainer.ALIGNMENT_CENTER
		hbox.add_theme_constant_override("separation", 6)
		pc.add_child(hbox)

		# --- Icon TextureRect ---
		var icon := TextureRect.new()
		icon.custom_minimum_size = Vector2(30, 30)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

		var region: Rect2 = def["atlas_region"]
		if region.position.x >= 0:
			# Use atlas texture
			var at := AtlasTexture.new()
			at.atlas = atlas
			at.region = region
			icon.texture = at
			icon.texture = load(def["icon_tex"])
			icon.modulate = def["icon_color"]
		else:
			# Use fund.png
			icon.texture = fund_tex
			icon.modulate = def["icon_color"]

		hbox.add_child(icon)

		# --- Value Label ---
		var lbl := Label.new()
		lbl.add_theme_font_override("font", font)
		lbl.add_theme_font_size_override("font_size", 28)
		lbl.add_theme_color_override("font_color", def["border"])
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.size_flags_horizontal = Control.SIZE_FILL + Control.SIZE_EXPAND
		hbox.add_child(lbl)

		stats_grid.add_child(pc)

		items.append({
			"icon": icon,
			"label": lbl,
			"panel_container": pc,
			"stylebox": sb,
			"def": def,
		})

	return items

# -------------------------------------------------------------------
# HELPERS
# -------------------------------------------------------------------

func _reset_icons() -> void:
	for i in icon_panels.size():
		var sb := icon_panels[i].get("theme_override_styles/panel") as StyleBoxFlat
		if sb != null:
			sb = sb.duplicate() as StyleBoxFlat
			sb.bg_color = ICON_RING_BG_DEFAULT
			sb.border_color = ICON_RING_BORDER_DEFAULT
			sb.border_width_left = 5
			sb.border_width_top = 5
			sb.border_width_right = 5
			sb.border_width_bottom = 5
			sb.shadow_size = 3
			icon_panels[i].add_theme_stylebox_override("panel", sb)
		icon_textures[i].self_modulate = ICON_GRAY

func _highlight_icon(index: int) -> void:
	_reset_icons()
	if index >= 0 and index < icon_panels.size():
		var sb := icon_panels[index].get("theme_override_styles/panel") as StyleBoxFlat
		if sb != null:
			sb = sb.duplicate() as StyleBoxFlat
			# Colored fill: blend event tint onto cream background
			sb.bg_color = ICON_RING_BG_DEFAULT.blend(ICON_RING_FILLS[index])
			# Thicker border in full event color
			sb.border_color = ICON_RING_COLORS[index]
			sb.border_width_left = 8
			sb.border_width_top = 8
			sb.border_width_right = 8
			sb.border_width_bottom = 8
			# Glow effect via larger shadow
			sb.shadow_size = 10
			sb.shadow_color = Color(ICON_RING_COLORS[index].r, ICON_RING_COLORS[index].g, ICON_RING_COLORS[index].b, 0.4)
			icon_panels[index].add_theme_stylebox_override("panel", sb)
		icon_textures[index].self_modulate = ICON_NORMAL

# -------------------------------------------------------------------
# STATE 0: START
# -------------------------------------------------------------------

func _show_start_state() -> void:
	start_box.visible   = true
	loading_box.visible = false
	chosen_box.visible  = false
	effects_box.visible = false

	main_timer.stop()
	shuffle_timer.stop()

	icons_row.visible = true
	loading_label.text = "Deciding..."
	shuffle_label.text = ""
	_reset_icons()

# Button signal: Start
func _on_StartButton_pressed() -> void:
	_show_loading_state()

# -------------------------------------------------------------------
# STATE 1: LOADING / SHUFFLE
# -------------------------------------------------------------------

func _show_loading_state() -> void:
	start_box.visible   = false
	loading_box.visible = true
	chosen_box.visible  = false
	effects_box.visible = false

	loading_box.modulate.a = 1.0
	chosen_box.modulate.a  = 0.0
	effects_box.modulate.a = 0.0

	loading_label.text = "Deciding..."
	shuffle_label.text = ""

	main_timer.wait_time   = 4.0
	shuffle_timer.wait_time = 0.12

	main_timer.start()
	shuffle_timer.start()

# Shuffle timer: show random event name + flicker an icon
func _on_ShuffleTimer_timeout() -> void:
	if all_events.is_empty():
		return

	var ev: EventCardData = all_events[randi() % all_events.size()]
	shuffle_label.text = ev.name

	var idx := randi() % icon_panels.size()
	_highlight_icon(idx)

# Main timer: stop shuffle, pick final event
func _on_MainTimer_timeout() -> void:
	shuffle_timer.stop()
	if all_events.is_empty():
		return

	chosen_event = all_events[randi() % all_events.size()]
	_calculate_protection()

	_highlight_icon(chosen_event.icon_index)
	_populate_chosen_screen()
	await _fade_between(loading_box, chosen_box)

# -------------------------------------------------------------------
# STATE 2: EVENT CHOSEN
# -------------------------------------------------------------------

func _populate_chosen_screen() -> void:
	event_name_label.text = chosen_event.name
	# If you ever want a description, set chosen_desc.text here.
	# chosen_desc.text = chosen_event.description

# Button signal: "Next" from chosen screen
func _on_ChosenNextButton_pressed() -> void:
	_populate_effects_screen()
	await _fade_between(chosen_box, effects_box)

# -------------------------------------------------------------------
# STATE 3: EFFECTS SCREEN
# -------------------------------------------------------------------

func _effects_for_level(level: int) -> Array:
	# Order must match METRIC_DEFS: Env, Econ, Comm, LandValue, Money
	match level:
		0:
			return [
				chosen_event.env0,
				chosen_event.econ0,
				chosen_event.comm0,
				chosen_event.land_value0,
				chosen_event.money0,
			]
		1:
			return [
				chosen_event.env1,
				chosen_event.econ1,
				chosen_event.comm1,
				chosen_event.land_value1,
				chosen_event.money1,
			]
		_:
			return [
				chosen_event.env2,
				chosen_event.econ2,
				chosen_event.comm2,
				chosen_event.land_value2,
				chosen_event.money2,
			]

func _fill_panel(panel: Panel, items: Array, values: Array, is_active: bool) -> void:
	# Clone outer panel StyleBoxFlat so we don't mutate the theme resource
	var sb := panel.get("theme_override_styles/panel") as StyleBoxFlat
	if sb != null:
		sb = sb.duplicate() as StyleBoxFlat
		if is_active:
			sb.bg_color     = PANEL_BG_ACTIVE
			sb.border_color = PANEL_BORDER_ACTIVE
			sb.border_width_left   = PANEL_BORDER_WIDTH_ACTIVE
			sb.border_width_top    = PANEL_BORDER_WIDTH_ACTIVE
			sb.border_width_right  = PANEL_BORDER_WIDTH_ACTIVE
			sb.border_width_bottom = PANEL_BORDER_WIDTH_ACTIVE
		else:
			sb.bg_color     = PANEL_BG_INACTIVE
			sb.border_color = PANEL_BORDER_INACTIVE
			sb.border_width_left   = PANEL_BORDER_WIDTH_INACTIVE
			sb.border_width_top    = PANEL_BORDER_WIDTH_INACTIVE
			sb.border_width_right  = PANEL_BORDER_WIDTH_INACTIVE
			sb.border_width_bottom = PANEL_BORDER_WIDTH_INACTIVE
		panel.add_theme_stylebox_override("panel", sb)

	# Update inner metric panels, icons + labels
	for i in items.size():
		var item: Dictionary = items[i]
		var icon: CanvasItem = item["icon"]
		var label: Label     = item["label"]
		var metric_sb: StyleBoxFlat = item["stylebox"]
		var def: Dictionary  = item["def"]

		label.text = str(values[i])

		var icon_color: Color = def["icon_color"]
		if is_active:
			metric_sb.bg_color = def["bg"]
			metric_sb.border_color = def["border"]
			label.add_theme_color_override("font_color", def["border"])
			icon.modulate = icon_color
		else:
			# Keep a faint tint of original color so metrics are still distinguishable
			metric_sb.bg_color = def["bg"].lerp(METRIC_BG_INACTIVE, 0.65)
			metric_sb.border_color = def["border"].lerp(METRIC_BORDER_INACTIVE, 0.65)
			label.add_theme_color_override("font_color", def["border"].lerp(METRIC_TEXT_INACTIVE, 0.55))
			icon.modulate = Color(icon_color.r, icon_color.g, icon_color.b, 0.55)

func _update_header_labels() -> void:
	var headers := [header0, header1, header2]
	var base_texts := ["No Protection", "1 Protection", "2+ Protections"]

	for i in headers.size():
		var is_active: bool
		if i == 0:
			is_active = protection_count == 0
		elif i == 1:
			is_active = protection_count == 1
		else:
			is_active = protection_count >= 2

		if is_active:
			headers[i].text = base_texts[i] + " (You)"
			headers[i].add_theme_color_override("font_color", HEADER_COLOR_ACTIVE)
		else:
			headers[i].text = base_texts[i]
			headers[i].add_theme_color_override("font_color", HEADER_COLOR_INACTIVE)

func _populate_effect_panels() -> void:
	var values0 := _effects_for_level(0)
	var values1 := _effects_for_level(1)
	var values2 := _effects_for_level(2)

	_fill_panel(effect_panels[0], panel_items[0], values0, protection_count == 0)
	_fill_panel(effect_panels[1], panel_items[1], values1, protection_count == 1)
	_fill_panel(effect_panels[2], panel_items[2], values2, protection_count >= 2)

	_update_header_labels()

func _populate_effects_screen() -> void:
	icons_row.visible = false

	var event_name_lower := chosen_event.name.to_lower()

	protection_label.text = "Townsville has %d %s protection(s)." % [
		protection_count,
		event_name_lower
	]
	protection_label.modulate = Color(0.1, 0.1, 0.1)

	_populate_effect_panels()

# Button signal: "Next" from effects screen
func _on_EffectsNextButton_pressed() -> void:
	var values := _effects_for_level(clampi(protection_count, 0, 2))
	Global.last_event_name = chosen_event.name
	Global.last_event_protection_count = protection_count
	Global.last_event_effects = {
		"env": values[0], "econ": values[1], "comm": values[2],
		"lv": values[3], "fund": values[4],
	}
	_apply_event_effects()
	get_tree().change_scene_to_file("res://scenes/Summary.tscn")

# -------------------------------------------------------------------
# PROTECTION & EFFECTS
# -------------------------------------------------------------------

func _calculate_protection() -> void:
	protection_count = 0
	for entry in Global.placed_cards:
		var card: LandOptionCardData = entry["card_data"]
		if card.protection.to_lower() == chosen_event.name.to_lower():
			protection_count += 1

func _apply_event_effects() -> void:
	var values := _effects_for_level(clampi(protection_count, 0, 2))
	# Order: Env, Econ, Comm, LandValue, Money
	Global.environment += values[0]
	Global.economy += values[1]
	Global.community += values[2]
	Global.landvalue += values[3]
	Global.fund += values[4]

# -------------------------------------------------------------------
# FADING HELPERS
# (simple cross-fade, no movement)
# -------------------------------------------------------------------

func _fade_between(from: CanvasItem, to: CanvasItem) -> void:
	to.visible = true
	to.modulate = Color(1, 1, 1, 0)

	var tw := create_tween().set_parallel(true)
	tw.tween_property(from, "modulate", Color(1, 1, 1, 0), 0.25)
	tw.tween_property(to,   "modulate", Color(1, 1, 1, 1), 0.25)
	await tw.finished

	from.visible = false
	from.modulate = Color(1, 1, 1, 1)
