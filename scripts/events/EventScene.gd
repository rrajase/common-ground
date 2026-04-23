extends Control

const DATA_PATH := "res://assets/cards/event_cards/data/"
const CARD_DATA_PATH := "res://assets/cards/option_cards/data/"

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

# -------------------------------------------------------------------
# VISUAL CONSTANTS
# -------------------------------------------------------------------

const HEADER_COLOR_ACTIVE   := Color("#DF5718")
const HEADER_COLOR_INACTIVE := Color(0.4, 0.4, 0.4, 1)

# Event icon textures for the EffectsBox-lvairus display
const EVENT_ICON_PATHS := [
	"res://assets/v1-pixel-art/event-drought.png",   # icon_index 0
	"res://assets/v1-pixel-art/event-flood.png",      # icon_index 1
	"res://assets/v1-pixel-art/event-heatwave.png",   # icon_index 2
]

# -------------------------------------------------------------------
# DATA
# -------------------------------------------------------------------

var all_events: Array = []        # Array[EventCardData]
var chosen_event: EventCardData
var protection_count: int = 0

# -------------------------------------------------------------------
# NODES
# -------------------------------------------------------------------

@onready var story_text: Label = $Background/Content/StartBox/textBox/MarginContainer/VBoxContainer/Text
@onready var loading_box: Control      = $Background/Content/LoadingBox
@onready var chosen_box: Control       = $Background/Content/ChosenBox
@onready var effects_box: Control      = $"Background/Content/EffectsBox-lvairus"
@onready var effects_box_old: Control  = $Background/Content/EffectsBox
@onready var start_box: Control        = $Background/Content/StartBox

@onready var loading_label: Label      = $Background/Content/LoadingBox/VBox/LoadingLabel
@onready var shuffle_label: Label      = $Background/Content/LoadingBox/VBox/ShuffleLabel
@onready var event_name_label: Label   = $Background/Content/ChosenBox/VBox/EventCardPanel/EventNameLabel
@onready var chosen_desc: Label        = $Background/Content/ChosenBox/VBox/EventCardPanel/ChosenDesc

# EffectsBox-lvairus nodes
@onready var protection_label: Label   = $"Background/Content/EffectsBox-lvairus/MarginContainer/VBoxContainer/Protection/ProtectionLabel"
@onready var event_icon_texture: TextureRect = $"Background/Content/EffectsBox-lvairus/MarginContainer/VBoxContainer/EventAndCards/Icon0Texture"

@onready var start_button: Button      = $Background/Content/StartBox/StartButton
@onready var chosen_next_btn: Button   = $Background/Content/ChosenBox/VBox/NextButton

@onready var main_timer: Timer         = $MainTimer
@onready var shuffle_timer: Timer      = $ShuffleTimer

# Icon rows
@onready var icons_row_old: HBoxContainer = $Background/Content/IconsRow
@onready var icons_row: HBoxContainer = $Background/Content/IconsRowNew
@onready var icon_textures: Array = [
	$Background/Content/IconsRowNew/TextureRect,
	$Background/Content/IconsRowNew/TextureRect2,
	$Background/Content/IconsRowNew/TextureRect3,
]

# Protection card nodes in EffectsBox-lvairus
@onready var prot_card_1: Control = $"Background/Content/EffectsBox-lvairus/MarginContainer/VBoxContainer/EventAndCards/Control/HBoxContainer/ProjectCard"
@onready var prot_card_2: Control = $"Background/Content/EffectsBox-lvairus/MarginContainer/VBoxContainer/EventAndCards/Control/HBoxContainer/ProjectCard2"

# -------------------------------------------------------------------
# LVAIRUS EFFECTS: prot column nodes and cached value labels
# -------------------------------------------------------------------

# prot_columns[i] = VBoxContainer node for prot0/1/2
var prot_columns: Array = []
# prot_header_labels[i] = Label (the header "0 protections" etc.)
var prot_header_labels: Array = []
# prot_metric_labels[i] = Array of 5 Labels in order: [env, econ, comm, lv, fund]
var prot_metric_labels: Array = []

# -------------------------------------------------------------------
# READY
# -------------------------------------------------------------------

func _ready() -> void:
	randomize()
	_load_events()
	var text_reader = story_text.create_tween()
	#next_button.visible = false
	story_text.visible_characters = 0
	text_reader.tween_property(story_text, "visible_characters", story_text.get_total_character_count(), story_text.text.length()*Global.CHAR_READ_RATE)

	# Hide old UI elements permanently
	effects_box_old.visible = false
	icons_row_old.visible = false

	# Cache lvairus prot column references
	var metric_effects: HBoxContainer = $"Background/Content/EffectsBox-lvairus/MarginContainer/VBoxContainer/MetricEffects"
	for prot_name in ["prot0", "prot1", "prot2"]:
		var col: VBoxContainer = metric_effects.get_node(prot_name)
		prot_columns.append(col)
		prot_header_labels.append(col.get_node("Label"))
		prot_metric_labels.append(_cache_prot_labels(col))

	# Set up bottom icon colors
	_reset_icons()
	_show_start_state()

# -------------------------------------------------------------------
# CACHE METRIC VALUE LABELS FROM A PROT COLUMN
# Returns Array of 5 Labels in order: [env, econ, comm, lv, fund]
# -------------------------------------------------------------------

func _cache_prot_labels(col: VBoxContainer) -> Array:
	var metrics_grid: GridContainer = col.get_node("metricsBoxes")
	var fund_box: Panel = col.get_node("fundBox")

	# Scene order in metricsBoxes: commBox(idx 2), envBox(idx 0), econBox(idx 1), landBox(idx 3)
	# We need to map to effects array order: env=0, econ=1, comm=2, lv=3, fund=4
	var comm_label: Label = _get_value_label(metrics_grid.get_node("commBox"))
	var env_label: Label  = _get_value_label(metrics_grid.get_node("envBox"))
	var econ_label: Label = _get_value_label(metrics_grid.get_node("econBox"))
	var land_label: Label = _get_value_label(metrics_grid.get_node("landBox"))
	var fund_label: Label = _get_value_label(fund_box)

	# Return in effects array order: [env, econ, comm, lv, fund]
	return [env_label, econ_label, comm_label, land_label, fund_label]

func _get_value_label(box: Panel) -> Label:
	# Each box has MarginContainer/HBoxContainer/<last Label child>
	var hbox: HBoxContainer = box.get_node("MarginContainer/HBoxContainer")
	# The value label is the last child (Label or Label2)
	return hbox.get_child(hbox.get_child_count() - 1) as Label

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
		if file_name.ends_with(".tres") or file_name.ends_with(".tres.remap"):
			var load_path: String = file_name.replace(".remap", "")
			var resource := load(DATA_PATH + load_path)
			if resource != null:
				all_events.append(resource)
		file_name = dir.get_next()
	dir.list_dir_end()

# -------------------------------------------------------------------
# ICON HELPERS (bottom icon row)
# -------------------------------------------------------------------

func _reset_icons() -> void:
	for i in icon_textures.size():
		icon_textures[i].modulate = Color(0.4, 0.4, 0.4, 0.5)

func _highlight_icon(index: int) -> void:
	_reset_icons()
	# Highlight the selected icon with full color, dim the rest
	for i in icon_textures.size():
		if i == index:
			icon_textures[i].modulate = Color(1, 1, 1, 1)
		else:
			icon_textures[i].modulate = Color(0.4, 0.4, 0.4, 0.35)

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
	
	AudioManager.play("severe_weather_event")
	icons_row.visible = true
	loading_label.text = "Townsville will have a..."
	shuffle_label.text = ""
	_reset_icons()

# Button signal: Start / Roll
func _on_StartButton_pressed() -> void:
	AudioManager.stop_vo()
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

	loading_label.text = "Townsville will have a..."
	shuffle_label.text = ""

	main_timer.wait_time   = 3
	shuffle_timer.wait_time = 0.12

	main_timer.start()
	shuffle_timer.start()

# Shuffle timer: show random event name + flicker an icon
func _on_ShuffleTimer_timeout() -> void:
	if all_events.is_empty():
		return

	var ev: EventCardData = all_events[randi() % all_events.size()]
	shuffle_label.text = ev.name

	var idx := randi() % icon_textures.size()
	_highlight_icon(idx)

# Main timer: stop shuffle, pick final event
func _on_MainTimer_timeout() -> void:
	shuffle_timer.stop()
	if all_events.is_empty():
		return

	chosen_event = all_events[randi() % all_events.size()]
	if chosen_event.name == "Flood":
		AudioManager.play("flood")
	elif chosen_event.name == "Drought":
		AudioManager.play("drought")
	else:
		AudioManager.play("heatwave")
	
	_calculate_protection()

	_highlight_icon(chosen_event.icon_index)
	_populate_chosen_screen()
	await _fade_between(loading_box, chosen_box)

# -------------------------------------------------------------------
# STATE 2: EVENT CHOSEN
# -------------------------------------------------------------------

func _populate_chosen_screen() -> void:
	event_name_label.text = chosen_event.name

# Button signal: "Next" from chosen screen
func _on_ChosenNextButton_pressed() -> void:
	_populate_effects_screen()
	await _fade_between(chosen_box, effects_box)

# -------------------------------------------------------------------
# STATE 3: EFFECTS SCREEN (lvairus UI)
# -------------------------------------------------------------------

func _effects_for_level(level: int) -> Array:
	# Order: Env, Econ, Comm, LandValue, Money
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

func _populate_effects_screen() -> void:
	icons_row.visible = false

	# Set protection label text
	var event_name_lower := chosen_event.name.to_lower()
	protection_label.text = "Townsville has %d %s protection(s)." % [
		protection_count,
		event_name_lower
	]

	# Set event icon in the lvairus effects box
	if chosen_event.icon_index >= 0 and chosen_event.icon_index < EVENT_ICON_PATHS.size():
		event_icon_texture.texture = load(EVENT_ICON_PATHS[chosen_event.icon_index])

	# Populate all three prot columns with real values
	_populate_prot_columns()

	# Set up protection cards (colored if placed, gray if not)
	_setup_protection_cards()

func _populate_prot_columns() -> void:
	var base_texts := ["No Protection", "1 Protection", "2+ Protections"]

	for i in 3:
		var values := _effects_for_level(i)
		var labels: Array = prot_metric_labels[i]
		var is_active: bool

		if i == 0:
			is_active = protection_count == 0
		elif i == 1:
			is_active = protection_count == 1
		else:
			is_active = protection_count >= 2

		# Set metric value labels: [env, econ, comm, lv, fund]
		for j in labels.size():
			labels[j].text = str(values[j])

		# Highlight active column, dim inactive
		if is_active:
			prot_columns[i].modulate.a = 1.0
			prot_header_labels[i].text = base_texts[i] + " (You)"
			prot_header_labels[i].add_theme_color_override("font_color", HEADER_COLOR_ACTIVE)
		else:
			prot_columns[i].modulate.a = 0.3
			prot_header_labels[i].text = base_texts[i]
			prot_header_labels[i].add_theme_color_override("font_color", HEADER_COLOR_INACTIVE)
	if protection_count > 0:
		AudioManager.play("power_up")
	else:
		AudioManager.play("fail")

func _setup_protection_cards() -> void:
	# Load all project cards and find the 2 that protect against this event
	var matching_cards: Array = []
	var dir := DirAccess.open(CARD_DATA_PATH)
	if dir:
		dir.list_dir_begin()
		var file_name := dir.get_next()
		while file_name != "":
			if file_name.ends_with(".tres") or file_name.ends_with(".tres.remap"):
				var load_path: String = file_name.replace(".remap", "")
				var card: LandOptionCardData = load(CARD_DATA_PATH + load_path)
				if card and card.protection.to_lower() == chosen_event.name.to_lower():
					matching_cards.append(card)
			file_name = dir.get_next()
		dir.list_dir_end()

	var card_nodes := [prot_card_1, prot_card_2]
	for i in card_nodes.size():
		if i < matching_cards.size():
			var card_data: LandOptionCardData = matching_cards[i]
			card_nodes[i].visible = true
			card_nodes[i].populate(card_data)

			# Check if this card has been placed by the player
			var is_placed := false
			for entry in Global.placed_cards:
				if entry["card_data"].name == card_data.name:
					is_placed = true
					break

			if is_placed:
				card_nodes[i].modulate = Color(1, 1, 1, 1)
			else:
				card_nodes[i].modulate = Color(0.5, 0.5, 0.5, 1)
		else:
			card_nodes[i].visible = false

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
	get_tree().change_scene_to_file("res://scenes/game_structure/Summary.tscn")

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
	Global.environment += values[0]
	Global.economy += values[1]
	Global.community += values[2]
	Global.landvalue += values[3]
	Global.fund += values[4]

# -------------------------------------------------------------------
# FADING HELPERS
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
