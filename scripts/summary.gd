extends Control

# =============================================================================
# RoundSummary — Tabbed UI (Project / Weather / Land) with animated MetricsTable
# =============================================================================

# --- Node references ---
@onready var metrics_table: Control = $MarginContainer/VBoxContainer/HboxInfo/MetricBox/MarginContainer/MetricsTable
@onready var weather_icon: TextureRect = $MarginContainer/VBoxContainer/HboxInfo/WeatherIcon
@onready var grid_border: Panel = $MarginContainer/VBoxContainer/HboxInfo/GridBorder
@onready var grid_anchor: MarginContainer = $MarginContainer/VBoxContainer/HboxInfo/GridBorder/MarginContainer
@onready var project_anchor: Control = $MarginContainer/VBoxContainer/HboxInfo/ProjectAnchor
@onready var project_card: Control = $MarginContainer/VBoxContainer/HboxInfo/ProjectAnchor/ProjectCard
@onready var subtitle: Label = $MarginContainer/VBoxContainer/Subtitle/MarginContainer/Label
@onready var story: Label = $MarginContainer/VBoxContainer/HboxInfo/StoryPanel/Margin/VBox/Story
@onready var next_button: Button = $MarginContainer/VBoxContainer/BottomRow/Next
@onready var grid: Control = $MarginContainer/VBoxContainer/HboxInfo/GridBorder/MarginContainer/GridAnchor/Grid
@onready var story_container: VBoxContainer = $MarginContainer/VBoxContainer/HboxInfo/StoryPanel/Margin/VBox
@onready var project_effects: VBoxContainer = $MarginContainer/VBoxContainer/HboxInfo/StoryPanel/Margin/VBox/ProjectEffects
@onready var project_effects_row1: HBoxContainer = $MarginContainer/VBoxContainer/HboxInfo/StoryPanel/Margin/VBox/ProjectEffects/Row1
@onready var project_effects_row2: HBoxContainer = $MarginContainer/VBoxContainer/HboxInfo/StoryPanel/Margin/VBox/ProjectEffects/Row2
@onready var weather_effects: VBoxContainer = $MarginContainer/VBoxContainer/HboxInfo/StoryPanel/Margin/VBox/WeatherEffects
@onready var weather_effects_row1: HBoxContainer = $MarginContainer/VBoxContainer/HboxInfo/StoryPanel/Margin/VBox/WeatherEffects/Row1
@onready var weather_effects_row2: HBoxContainer = $MarginContainer/VBoxContainer/HboxInfo/StoryPanel/Margin/VBox/WeatherEffects/Row2
@onready var land_effects: VBoxContainer = $MarginContainer/VBoxContainer/HboxInfo/StoryPanel/Margin/VBox/LandEffects
@onready var effects_spacer: Control = $MarginContainer/VBoxContainer/HboxInfo/StoryPanel/Margin/VBox/EffectsSpacer
@onready var net_change_chips: HBoxContainer = $MarginContainer/VBoxContainer/BottomRow/NetChangePanel/InnerHBox/NetChangeChips
@onready var project_button: Button = $MarginContainer/VBoxContainer/EffectTypes/ProjectButton
@onready var weather_button: Button = $MarginContainer/VBoxContainer/EffectTypes/WeatherButton
@onready var land_button: Button = $MarginContainer/VBoxContainer/EffectTypes/LandButton

# --- Scenes ---
const MetricChipScene := preload("res://scenes/MetricChip.tscn")

# --- Constants ---
const CORP_TILE_EFFECTS := {"econ": -1, "env": -1, "comm": -1, "lv": 0}
const LOCAL_TILE_EFFECTS := {"econ": 1, "env": -1, "comm": 0, "lv": 1}

const METRIC_DEFS := [
	{ "key": "env",  "name": "Environment",
	  "bg": Color(0.914, 0.961, 0.855), "border": Color(0.078, 0.616, 0.165),
	  "icon_tex": "res://assets/v1-pixel-art/icon-environment.png" },
	{ "key": "econ", "name": "Economy",
	  "bg": Color(0.980, 0.902, 0.749), "border": Color(0.890, 0.541, 0.086),
	  "icon_tex": "res://assets/v1-pixel-art/icon-economy.png" },
	{ "key": "comm", "name": "Community",
	  "bg": Color(0.851, 0.918, 0.996), "border": Color(0.204, 0.482, 0.902),
	  "icon_tex": "res://assets/v1-pixel-art/icon-community.png" },
	{ "key": "lv",   "name": "Land Value",
	  "bg": Color(0.969, 0.863, 0.863), "border": Color(0.678, 0.153, 0.153),
	  "icon_tex": "res://assets/v1-pixel-art/icon-farmvalue.png" },
	{ "key": "fund", "name": "Fund",
	  "bg": Color(0.941, 0.922, 0.871), "border": Color(0.522, 0.035, 0.035),
	  "icon_tex": "res://assets/v1-pixel-art/icon-fund.png" },
]

const EVENT_ICONS := {
	"drought": "res://assets/v1-pixel-art/event-drought.png",
	"flood": "res://assets/v1-pixel-art/event-flood.png",
	"heatwave": "res://assets/v1-pixel-art/event-heatwave.png",
}

const LAND_TYPES := [
	{
		"key": "bigag", "name": "Big Ag & Co. Land",
		"color": Color(0.55, 0.25, 0.12),
		"effects": {"comm": -1, "econ": -1, "env": -1},
	},
	{
		"key": "localfarm", "name": "Local Farmer's Land",
		"color": Color(0.678, 0.153, 0.153),
		"effects": {"env": -1, "econ": 1, "lv": 1},
	},
	{
		"key": "abandoned", "name": "Abandoned Land",
		"color": Color(0.5, 0.5, 0.5),
		"effects": {},
	},
]

const AUTO_CYCLE_READ_BUFFER := 5.0

# --- Metric snapshots (dictionaries with keys: comm, econ, env, lv, fund) ---
var start_values: Dictionary = {}
var after_project: Dictionary = {}
var after_weather: Dictionary = {}
var after_land: Dictionary = {}

# --- Deltas ---
var passive_delta: Dictionary = {"comm": 0, "econ": 0, "env": 0, "lv": 0, "fund": 0}
var card_delta: Dictionary = {"comm": 0, "econ": 0, "env": 0, "lv": 0, "fund": 0}
var event_delta: Dictionary = {"comm": 0, "econ": 0, "env": 0, "lv": 0, "fund": 0}
var land_delta: Dictionary = {"comm": 0, "econ": 0, "env": 0, "lv": 0, "fund": 0}

# --- Tab visit tracking ---
var project_visited: bool = false
var weather_visited: bool = false
var land_visited: bool = false

# --- Text scroll tweens ---
var subtitle_tween: Tween = null
var story_tween: Tween = null

# --- Winning card info (cached) ---
var _card: LandOptionCardData = null
var _land_type: int = -1
var _land_type_name: String = ""
var _is_end_game: bool = false
var _grid_viewport_container: SubViewportContainer = null

# --- Auto-cycle ---
var _auto_cycle_active: bool = true
var _auto_cycle_tween: Tween = null
var _is_auto_advancing: bool = false


func _ready() -> void:
	# Track chosen cards
	Global.chosen.append(Global.winner)

	_card = Global.winning_card_data
	_land_type = Global.winning_card_land

	# Resolve land type name
	match _land_type:
		2: _land_type_name = "Big Ag & Co."
		3: _land_type_name = "Local Farmer's"
		4: _land_type_name = "Abandoned"
		_: _land_type_name = "unknown"

	# -------------------------------------------------------------------------
	# Compute deltas
	# -------------------------------------------------------------------------

	# 1. Passive delta: sum per_round effects from previously placed cards (all except latest)
	var prior_card_count: int = max(Global.placed_cards.size() - 1, 0)
	for i in range(prior_card_count):
		var cd: LandOptionCardData = Global.placed_cards[i]["card_data"]
		passive_delta["env"] += cd.per_round_env
		passive_delta["comm"] += cd.per_round_comm
		passive_delta["econ"] += cd.per_round_econ

	# 2. Card delta: winning card's direct effects
	if _card:
		card_delta["comm"] = _card.comm
		card_delta["econ"] = _card.econ
		card_delta["env"] = _card.env
		# only increase land value if it's on the local farmer's land
		if _land_type == 3 or Global.add_land_value == true:
			card_delta["lv"] = _card.land_value
		else:
			card_delta["lv"] = 0
		card_delta["fund"] = -_card.cost

	# 3. Event delta: already applied by EventScene, stored in Global
	if Global.last_event_effects.size() > 0:
		event_delta["comm"] = Global.last_event_effects.get("comm", 0)
		event_delta["econ"] = Global.last_event_effects.get("econ", 0)
		event_delta["env"] = Global.last_event_effects.get("env", 0)
		event_delta["lv"] = Global.last_event_effects.get("lv", 0)
		event_delta["fund"] = Global.last_event_effects.get("fund", 0)

	# 4. Update open tile counts FIRST (winning card was placed on land)
	if _card:
		var tiles_used: int = _card.grid_size.x * _card.grid_size.y
		match _land_type:
			2: Global.open_corp_tiles = max(Global.open_corp_tiles - tiles_used, 0)
			3: Global.open_local_tiles = max(Global.open_local_tiles - tiles_used, 0)
			4: Global.open_abandoned_tiles = max(Global.open_abandoned_tiles - tiles_used, 0)

	# 5. Land delta: open tiles x tile effects (computed AFTER tile reduction)
	land_delta["comm"] = Global.open_corp_tiles * CORP_TILE_EFFECTS["comm"] + Global.open_local_tiles * LOCAL_TILE_EFFECTS["comm"]
	land_delta["econ"] = Global.open_corp_tiles * CORP_TILE_EFFECTS["econ"] + Global.open_local_tiles * LOCAL_TILE_EFFECTS["econ"]
	land_delta["env"] = Global.open_corp_tiles * CORP_TILE_EFFECTS["env"] + Global.open_local_tiles * LOCAL_TILE_EFFECTS["env"]
	land_delta["lv"] = Global.open_corp_tiles * CORP_TILE_EFFECTS["lv"] + Global.open_local_tiles * LOCAL_TILE_EFFECTS["lv"]

	# -------------------------------------------------------------------------
	# Disconnect MetricsTable from Global auto-refresh BEFORE mutating Global
	# (otherwise each setter fires metrics_changed and MetricsTable jumps)
	# -------------------------------------------------------------------------
	if Global.metrics_changed.is_connected(metrics_table._refresh_from_global):
		Global.metrics_changed.disconnect(metrics_table._refresh_from_global)

	# -------------------------------------------------------------------------
	# Apply remaining effects to Global (event already applied; now add passives + card + land)
	# -------------------------------------------------------------------------
	Global.community += passive_delta["comm"] + card_delta["comm"] + land_delta["comm"]
	Global.economy += passive_delta["econ"] + card_delta["econ"] + land_delta["econ"]
	Global.environment += passive_delta["env"] + card_delta["env"] + land_delta["env"]
	Global.landvalue += passive_delta["lv"] + card_delta["lv"] + land_delta["lv"]
	Global.fund += card_delta["fund"] + land_delta["fund"]

	# Reset ability flags only — do NOT reverse card mutations here.
	# The mutated values (halved cost / doubled env) are what was actually applied
	# to Global, and card_delta already captured them correctly.
	# Reversing would permanently corrupt the .tres resource across rounds.
	Global.halve_cost = false
	Global.double_environment = false
	Global.add_land_value = false

	# -------------------------------------------------------------------------
	# Compute snapshots (working backwards from final Global values)
	# -------------------------------------------------------------------------
	# M_final = start + passive + card + event + land
	# after_land    = M_final
	# after_weather = M_final - land_delta
	# after_project = after_weather - event_delta
	# start_values  = after_project - card_delta - passive_delta

	after_land = {
		"comm": Global.community,
		"econ": Global.economy,
		"env": Global.environment,
		"lv": Global.landvalue,
		"fund": Global.fund,
	}

	after_weather = {
		"comm": after_land["comm"] - land_delta["comm"],
		"econ": after_land["econ"] - land_delta["econ"],
		"env": after_land["env"] - land_delta["env"],
		"lv": after_land["lv"] - land_delta["lv"],
		"fund": after_land["fund"] - land_delta["fund"],
	}

	after_project = {
		"comm": after_weather["comm"] - event_delta["comm"],
		"econ": after_weather["econ"] - event_delta["econ"],
		"env": after_weather["env"] - event_delta["env"],
		"lv": after_weather["lv"] - event_delta["lv"],
		"fund": after_weather["fund"] - event_delta["fund"],
	}

	start_values = {
		"comm": after_project["comm"] - card_delta["comm"] - passive_delta["comm"],
		"econ": after_project["econ"] - card_delta["econ"] - passive_delta["econ"],
		"env": after_project["env"] - card_delta["env"] - passive_delta["env"],
		"lv": after_project["lv"] - card_delta["lv"] - passive_delta["lv"],
		"fund": after_project["fund"] - card_delta["fund"] - passive_delta["fund"],
	}

	# Set bars to start-of-round values
	metrics_table.update_all_metrics(
		start_values["comm"],
		start_values["econ"],
		start_values["env"],
		start_values["lv"],
		start_values["fund"],
	)

	# -------------------------------------------------------------------------
	# UI setup
	# -------------------------------------------------------------------------
	next_button.modulate.a = 0

	# Determine end game condition
	_is_end_game = Global.current_round >= Global.MAX_ROUNDS or Global.fund < 5
	if _is_end_game:
		next_button.text = "End Game"

	# Populate project card if there is a winner
	if _card:
		project_card.populate(_card)

	# Populate net change chips
	_populate_net_change_chips()

	# Populate effect chips for all tabs (hidden until tab is shown)
	_populate_project_effects()
	_populate_weather_effects()
	_populate_land_effects()

	# Auto-trigger Project tab (it is the default pressed button)
	_on_project_button_pressed()

	# Start auto-cycle timer
	_start_auto_cycle()


# =============================================================================
# Tab handlers
# =============================================================================

func _on_project_button_pressed() -> void:
	# Cancel auto-cycle if user manually clicked
	if not _is_auto_advancing:
		_cancel_auto_cycle()

	# Show/hide visuals
	project_anchor.visible = _card != null
	weather_icon.visible = false
	grid_border.visible = false
	story.visible = true
	project_effects.visible = true
	weather_effects.visible = false
	land_effects.visible = false
	effects_spacer.visible = true

	# Subtitle and story
	if _card:
		subtitle.text = "You built %s on %s land" % [_card.name, _land_type_name]

		if _card.name == "Agroecology Practices":
			story.text = "Due to the new implementation of more sustainable farming practices in Townsville, the soil is richer and the crops are healthier."
		elif _card.name == "Floodplain Restoration":
			story.text = "Restoring the historic floodplain adjacent to Townsville brings habitat for animals, natural beauty, and a natural buffer against flooding."
		elif _card.name == "Green Areas / Parks":
			story.text = "The new park in your community provides a community space, as well as a good source of shade in the hot summer months!"
		elif _card.name == "Rangeland":
			story.text = "As a cheap and sustainable way to feed livestock, this non-irrigated rangeland allows you to reserve more water in case of drought."
		elif _card.name == "Solar Panels":
			story.text = "Community solar panels create a more affordable and sustainable energy source for your town!"
		elif _card.name == "Stormwater Basin":
			story.text = "The stormwater basin captures water when it rains in Townsville and helps recharge some of the groundwater in the community."
		elif _card.name == "Water Treatment Facility":
			story.text = "This new facility creates cleaner drinking water and new job opportunities for the residents of Townsville, expanding opportunities in the community!"
		elif _card.name == "Wetland Restoration":
			story.text = "Restoring wetlands helps retain some of the water around your community, providing protection against droughts."
	else:
		subtitle.text = "No project was built this round"
		story.text = "The town council could not agree on a project. No changes were made to the community this round."

	# Text scroll on first visit
	if project_visited:
		subtitle.visible_characters = -1
		story.visible_characters = -1
	else:
		_scroll_text(subtitle, "subtitle")
		_scroll_text(story, "story")
		project_visited = true
		_check_next_button()

	# Animate metrics: start_values -> after_project
	_animate_to_snapshot(start_values, after_project)


func _on_weather_button_pressed() -> void:
	# Cancel auto-cycle if user manually clicked
	if not _is_auto_advancing:
		_cancel_auto_cycle()

	# Show/hide visuals
	project_anchor.visible = false
	weather_icon.visible = true
	grid_border.visible = false
	story.visible = true
	project_effects.visible = false
	weather_effects.visible = true
	land_effects.visible = false
	effects_spacer.visible = true

	# Set weather icon texture
	var event_key := Global.last_event_name.to_lower()
	if EVENT_ICONS.has(event_key):
		weather_icon.texture = load(EVENT_ICONS[event_key])

	# Subtitle and story
	subtitle.text = "Townsville had a %s this year" % Global.last_event_name.to_lower()

	var protection_text := ""
	if Global.last_event_protection_count > 0:
		protection_text = "\n\nThanks to your projects, %d protection(s) reduced the damage." % Global.last_event_protection_count
	else:
		protection_text = "\n\nThe town had no protections against this event."

	match event_key:
		"flood":
			story.text = "The few rains Townsville gets have been getting heavier and longer. The current infrastructure can't handle these rains, so we see floods every now and then." + protection_text
		"drought":
			story.text = "A prolonged drought has hit Townsville. Water supplies are running low and crops are withering in the fields." + protection_text
		"heatwave":
			story.text = "A severe heatwave has swept through Townsville. Temperatures are soaring and the community is struggling to cope." + protection_text
		_:
			story.text = "An unexpected weather event has affected Townsville." + protection_text

	# Text scroll on first visit
	if weather_visited:
		subtitle.visible_characters = -1
		story.visible_characters = -1
	else:
		_scroll_text(subtitle, "subtitle")
		_scroll_text(story, "story")
		weather_visited = true
		_check_next_button()

	# Animate metrics: after_project -> after_weather
	_animate_to_snapshot(after_project, after_weather)


func _on_land_button_pressed() -> void:
	# Cancel auto-cycle if user manually clicked
	if not _is_auto_advancing:
		_cancel_auto_cycle()

	# Show/hide visuals
	project_anchor.visible = false
	weather_icon.visible = false
	grid_border.visible = true
	story.visible = false
	project_effects.visible = false
	weather_effects.visible = false
	land_effects.visible = true
	effects_spacer.visible = false

	# Replace Grid with actual GridScene rendered via SubViewport
	_show_grid_viewport()

	# Calculate total open tiles
	var total_open: int = Global.open_corp_tiles + Global.open_local_tiles + Global.open_abandoned_tiles
	subtitle.text = "There remain %d tiles of unrepurposed land" % total_open

	# Text scroll on first visit (subtitle only — story is replaced by land effects UI)
	if land_visited:
		subtitle.visible_characters = -1
	else:
		_scroll_text(subtitle, "subtitle")
		land_visited = true
		_check_next_button()

	# Animate metrics: after_weather -> after_land
	_animate_to_snapshot(after_weather, after_land)


# =============================================================================
# Navigation
# =============================================================================

func _on_summary_pressed() -> void:
	if _is_end_game:
		get_tree().change_scene_to_file("res://scenes/End.tscn")
	else:
		Global.current_round += 1
		get_tree().change_scene_to_file("res://scenes/start.tscn")


# =============================================================================
# Chip population (using MetricChip scene)
# =============================================================================

func _create_chip(parent: Node, def: Dictionary, val: int) -> void:
	var chip := MetricChipScene.instantiate()
	parent.add_child(chip)
	chip.setup(def, val)


func _populate_net_change_chips() -> void:
	var net := {
		"env": card_delta["env"] + passive_delta["env"] + event_delta["env"] + land_delta["env"],
		"econ": card_delta["econ"] + passive_delta["econ"] + event_delta["econ"] + land_delta["econ"],
		"comm": card_delta["comm"] + passive_delta["comm"] + event_delta["comm"] + land_delta["comm"],
		"lv": card_delta["lv"] + passive_delta["lv"] + event_delta["lv"] + land_delta["lv"],
		"fund": card_delta["fund"] + passive_delta["fund"] + event_delta["fund"] + land_delta["fund"],
	}
	for def in METRIC_DEFS:
		_create_chip(net_change_chips, def, net.get(def["key"], 0))


func _populate_project_effects() -> void:
	for def in METRIC_DEFS:
		if def["key"] == "fund":
			continue
		var val: int = card_delta.get(def["key"], 0)
		if val != 0:
			_create_chip(project_effects_row1, def, val)


func _populate_weather_effects() -> void:
	for def in METRIC_DEFS:
		var val: int = event_delta.get(def["key"], 0)
		if val != 0:
			_create_chip(weather_effects_row1, def, val)


func _populate_land_effects() -> void:
	var font = load("res://assets/fonts/Terminal-Grotesque-master/terminal-grotesque.ttf")

	var tile_counts := {
		"bigag": Global.open_corp_tiles,
		"localfarm": Global.open_local_tiles,
		"abandoned": Global.open_abandoned_tiles,
	}

	for lt in LAND_TYPES:
		var count: int = tile_counts.get(lt["key"], 0)
		if count <= 0:
			continue

		# Section container
		var section := VBoxContainer.new()
		section.add_theme_constant_override("separation", 10)
		land_effects.add_child(section)

		# Header: "X tiles of [Land Type]"
		var header := Label.new()
		header.text = "%d tiles of %s" % [count, lt["name"]]
		header.add_theme_font_override("font", font)
		header.add_theme_font_size_override("font_size", 30)
		section.add_child(header)

		# Effects chips row
		var effects: Dictionary = lt["effects"]
		if effects.is_empty():
			var no_fx := Label.new()
			no_fx.text = "No per-round effects"
			no_fx.add_theme_font_override("font", font)
			no_fx.add_theme_font_size_override("font_size", 24)
			no_fx.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5))
			section.add_child(no_fx)
		else:
			var chips := HBoxContainer.new()
			chips.add_theme_constant_override("separation", 8)
			section.add_child(chips)

			for def in METRIC_DEFS:
				var val: int = effects.get(def["key"], 0)
				if val == 0:
					continue
				_create_chip(chips, def, val * count)


# =============================================================================
# Auto-cycle timer
# =============================================================================

func _start_auto_cycle() -> void:
	# Reset flag (may have been cleared by the initial _on_project_button_pressed call)
	_auto_cycle_active = true

	# Calculate how long the Project tab text takes to scroll
	var project_scroll_duration: float = story.text.length() * Global.CHAR_READ_RATE
	var subtitle_scroll_duration: float = subtitle.text.length() * Global.CHAR_READ_RATE
	var first_delay: float = max(project_scroll_duration, subtitle_scroll_duration) + AUTO_CYCLE_READ_BUFFER

	_auto_cycle_tween = create_tween()
	_auto_cycle_tween.tween_callback(_advance_to_weather).set_delay(first_delay)


func _advance_to_weather() -> void:
	if not _auto_cycle_active:
		return
	_is_auto_advancing = true
	weather_button.button_pressed = true
	_on_weather_button_pressed()
	_is_auto_advancing = false

	# Schedule the next advance after weather text scrolls
	var weather_scroll_duration: float = story.text.length() * Global.CHAR_READ_RATE
	var sub_scroll_duration: float = subtitle.text.length() * Global.CHAR_READ_RATE
	var delay: float = max(weather_scroll_duration, sub_scroll_duration) + AUTO_CYCLE_READ_BUFFER

	_auto_cycle_tween = create_tween()
	_auto_cycle_tween.tween_callback(_advance_to_land).set_delay(delay)


func _advance_to_land() -> void:
	if not _auto_cycle_active:
		return
	_is_auto_advancing = true
	land_button.button_pressed = true
	_on_land_button_pressed()
	_is_auto_advancing = false
	_auto_cycle_active = false


func _cancel_auto_cycle() -> void:
	_auto_cycle_active = false
	if _auto_cycle_tween and _auto_cycle_tween.is_valid():
		_auto_cycle_tween.kill()
		_auto_cycle_tween = null


# =============================================================================
# Helpers
# =============================================================================

func _animate_to_snapshot(from_snap: Dictionary, to_snap: Dictionary) -> void:
	metrics_table.animate_metrics_with_delta(from_snap, to_snap, 0.5)


func _scroll_text(node: Label, which: String) -> void:
	# Kill any existing tween for this text element
	if which == "subtitle" and subtitle_tween and subtitle_tween.is_valid():
		subtitle_tween.kill()
	elif which == "story" and story_tween and story_tween.is_valid():
		story_tween.kill()

	node.visible_characters = 0
	var tw := node.create_tween()
	var duration: float = node.text.length() * Global.CHAR_READ_RATE
	tw.tween_property(node, "visible_characters", node.get_total_character_count(), duration)

	if which == "subtitle":
		subtitle_tween = tw
	else:
		story_tween = tw


func _check_next_button() -> void:
	if project_visited and weather_visited and land_visited:
		var tw := create_tween()
		tw.tween_property(next_button, "modulate:a", 1.0, 0.3)


func _show_grid_viewport() -> void:
	# Hide the static Grid2
	grid.visible = false

	# Reuse if already created
	if _grid_viewport_container and is_instance_valid(_grid_viewport_container):
		_grid_viewport_container.visible = true
		return

	# Create SubViewportContainer that fills GridAnchor
	var svc := SubViewportContainer.new()
	svc.stretch = true
	svc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	grid_anchor.add_child(svc)

	# Viewport large enough for the full board (6x6 tiles at 128px + some padding)
	var sv := SubViewport.new()
	sv.size = Vector2i(768, 768)
	sv.transparent_bg = true
	sv.render_target_update_mode = SubViewport.UPDATE_ONCE
	svc.add_child(sv)

	# Save tile counts before GridScene instantiation
	# (GridManager._ready() resets them on round 1 via initialize_grid_globals)
	var saved_corp := Global.open_corp_tiles
	var saved_local := Global.open_local_tiles
	var saved_abandoned := Global.open_abandoned_tiles

	# Instantiate the actual GridScene — it auto-spawns placed cards in _ready()
	var grid_scene: Node = load("res://scenes/GridScene.tscn").instantiate()
	sv.add_child(grid_scene)

	# Restore tile counts that GridManager may have overwritten
	Global.open_corp_tiles = saved_corp
	Global.open_local_tiles = saved_local
	Global.open_abandoned_tiles = saved_abandoned

	# Configure GridScene's Camera2D to show the full board
	var cam: Camera2D = grid_scene.get_node_or_null("Camera2D")
	if cam:
		cam.position = Vector2(0, 0)
		cam.zoom = Vector2(0.4, 0.4)
		cam.enabled = true

	_grid_viewport_container = svc
