extends Control

const DATA_PATH := "res://assets/cards/event_cards/data/"

# -------------------------------------------------------------------
# DATA
# -------------------------------------------------------------------

var all_events: Array = []        # Array[EventCardData]
var chosen_event: EventCardData
var protection_count: int = 1     # TODO: set from the main game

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
const ICON_FADED := Color(1, 1, 1, 0.25)

# -------------------------------------------------------------------
# EFFECT PANEL STRUCTURE
# panel_items[i] = Array of { "icon": TextureRect, "label": Label }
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

	# For each panel, collect its Env/Econ/Comm/LandValue/Money icon+label
	for panel in effect_panels:
		var stats_node: Node = panel.get_node("Stats")
		panel_items.append(_extract_stats(stats_node))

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
# HELPERS
# -------------------------------------------------------------------

func _extract_stats(stats_node: Node) -> Array:
	# stats_node children: Env, Econ, Comm, LandValue, Money
	var items: Array = []
	for category in stats_node.get_children():
		if category.has_node("Icon") and category.has_node("Label"):
			items.append({
				"icon": category.get_node("Icon"),
				"label": category.get_node("Label")
			})
	return items

func _reset_icons() -> void:
	for i in icon_panels.size():
		# Reset ring border to light muted color
		var sb := icon_panels[i].get("theme_override_styles/panel") as StyleBoxFlat
		if sb != null:
			sb = sb.duplicate() as StyleBoxFlat
			sb.border_color = Color(0.8, 0.75, 0.65, 0.6)  # warm light beige
			icon_panels[i].add_theme_stylebox_override("panel", sb)
		icon_textures[i].self_modulate = ICON_GRAY

func _highlight_icon(index: int) -> void:
	_reset_icons()
	if index >= 0 and index < icon_panels.size():
		# Set ring border to event-specific accent color
		var sb := icon_panels[index].get("theme_override_styles/panel") as StyleBoxFlat
		if sb != null:
			sb = sb.duplicate() as StyleBoxFlat
			sb.border_color = ICON_RING_COLORS[index]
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
	# Order must match your Stats grid order: Env, Econ, Comm, LandValue, Money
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
	# Clone its StyleBoxFlat so we don't mutate the theme resource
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

	# Update icons + labels
	for i in items.size():
		var icon: CanvasItem  = items[i]["icon"]
		var label: Label      = items[i]["label"]
		label.text = str(values[i])

		if is_active:
			label.modulate = TEXT_ACTIVE
			icon.modulate  = ICON_FULL
		else:
			label.modulate = TEXT_INACTIVE
			icon.modulate  = ICON_FADED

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
	var event_name_lower := chosen_event.name.to_lower()

	protection_label.text = "Townsville has %d %s protection(s)." % [
		protection_count,
		event_name_lower
	]
	protection_label.modulate = Color(0.1, 0.1, 0.1)

	_populate_effect_panels()
	_highlight_icon(chosen_event.icon_index)

# Button signal: "Next" from effects screen
func _on_EffectsNextButton_pressed() -> void:
	_show_start_state()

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
