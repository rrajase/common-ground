extends Control

# =============================================================================
# RoundSummary — Tabbed UI (Project / Weather / Land) with animated MetricsTable
# =============================================================================

# --- Node references ---
@onready var metrics_table: Control = $MarginContainer/VBoxContainer/HboxInfo/MetricBox/MarginContainer/MetricsTable
@onready var weather_icon: TextureRect = $MarginContainer/VBoxContainer/HboxInfo/WeatherIcon
@onready var grid_anchor: Panel = $MarginContainer/VBoxContainer/HboxInfo/GridAnchor
@onready var project_card: Control = $MarginContainer/VBoxContainer/HboxInfo/ProjectCard
@onready var subtitle: Label = $MarginContainer/VBoxContainer/Subtitle/MarginContainer/Label
@onready var story: Label = $MarginContainer/VBoxContainer/HboxInfo/StoryPanel/Margin/VBox/Story
@onready var next_button: Button = $MarginContainer/VBoxContainer/Next
@onready var grid2: Control = $MarginContainer/VBoxContainer/HboxInfo/GridAnchor/Grid
@onready var story_container: VBoxContainer = $MarginContainer/VBoxContainer/HboxInfo/StoryPanel/Margin/VBox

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
var _land_effects_node: Control = null
var _grid_viewport_container: SubViewportContainer = null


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
		card_delta["lv"] = _card.land_value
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

	# Build net change bar above the Next button
	_build_net_change_bar()

	# Auto-trigger Project tab (it is the default pressed button)
	_on_project_button_pressed()


# =============================================================================
# Tab handlers
# =============================================================================

func _on_project_button_pressed() -> void:
	# Show/hide visuals
	project_card.visible = _card != null
	weather_icon.visible = false
	grid_anchor.visible = false
	story.visible = true
	_hide_land_effects_ui()

	# Subtitle and story
	if _card:
		subtitle.text = "You built %s on %s land" % [_card.name, _land_type_name]
		if _card.name == "Agroecology Practices":
			story.text = "You start to implement more sustainable farming practices in Townsville and immediately see a difference in the community and its residents. \nThe air quality is better with reduced pesticides and the soil is richer and more nutrient filled from the compost you laid down, leading to healthier crops."
		elif _card.name == "Floodplain Restoration":
			story.text = "Townsville was built adjacent to a historic floodplain that has more recently been used for agricultural land. However, that doesn’t mean the area isn’t still prone to flooding.\nRestoring this floodplain improves water security and proves a buffer for any potential floods!"
		elif _card.name == "Green Areas / Parks":
			story.text = "A new park built in Townsville provides the community with an area in which children can play and adults can spend quality time outside of work or the home.\nThis leads to both mental and physical health benefits for the community. The increase of green areas around the community also provide relief from heatwaves in the summer!"
		elif _card.name == "Rangeland":
			story.text = "You decide to set aside some land in Townsville for livestock to graze on. This is a cheap and sustainable way to feed livestock and save water in the community.\nBecause you don’t have to irrigate this land anymore, you have more water in reserve in case of a drought!"
		elif _card.name == "Solar Panels & Energy Storage":
			story.text = "Community solar panels in the sunny Central Valley creates more affordable and more sustainable energy for the community in Townsville.\nThe shade provided by the panels can help crops and other plants survive the worst of the heat, mitigating heatwaves in the community."
		elif _card.name == "Stormwater Basin":
			story.text = "Building a stormwater basin in Townsville allows you to capture water when it does rain and releases the water at a slower rate.\nNot only does this help recharge some of the groundwater in the community, but it helps prevent damage occurring when floods do happen."
		elif _card.name == "Water Treatment Facility":
			story.text = "Building a water treatment facility in Townsville cost a lot, but with big benefits! Now the town has access to a reliable source of pure drinking water.\nThe facility also creates new job opportunities for the residents of Townsville, expanding economic diversity in the community."
		elif _card.name == "Wetland Restoration":
			story.text = "You restore some of the wetlands surrounding Townsville and notice that it provides habitat for local wildlife such as herons, turtles, and frogs.\nIt also helps retain water in the community, providing protection against droughts."
		else:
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
	_animate_to_snapshot(after_project)


func _on_weather_button_pressed() -> void:
	# Show/hide visuals
	project_card.visible = false
	weather_icon.visible = true
	grid_anchor.visible = false
	story.visible = true
	_hide_land_effects_ui()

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
	_animate_to_snapshot(after_weather)


func _on_land_button_pressed() -> void:
	# Show/hide visuals
	project_card.visible = false
	weather_icon.visible = false
	grid_anchor.visible = true

	# Hide story text label, show formatted land effects instead
	story.visible = false
	_show_land_effects_ui()

	# Replace Grid2 with actual GridScene rendered via SubViewport
	_show_grid_viewport()

	# Calculate total open tiles
	var total_open: int = Global.open_corp_tiles + Global.open_local_tiles + Global.open_abandoned_tiles
	subtitle.text = "There remain %d tiles of unrepurposed land" % total_open

	# Text scroll on first visit (subtitle only — story is replaced by UI)
	if land_visited:
		subtitle.visible_characters = -1
	else:
		_scroll_text(subtitle, "subtitle")
		land_visited = true
		_check_next_button()

	# Animate metrics: after_weather -> after_land
	_animate_to_snapshot(after_land)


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
# Helpers
# =============================================================================

func _animate_to_snapshot(snapshot: Dictionary) -> void:
	metrics_table.animate_metric_change("community", snapshot["comm"], 0.5)
	metrics_table.animate_metric_change("economy", snapshot["econ"], 0.5)
	metrics_table.animate_metric_change("environment", snapshot["env"], 0.5)
	metrics_table.animate_metric_change("land_value", snapshot["lv"], 0.5)
	metrics_table.animate_metric_change("fund", snapshot["fund"], 0.5)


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


func _build_net_change_bar() -> void:
	var net := {
		"env": card_delta["env"] + passive_delta["env"] + event_delta["env"] + land_delta["env"],
		"econ": card_delta["econ"] + passive_delta["econ"] + event_delta["econ"] + land_delta["econ"],
		"comm": card_delta["comm"] + passive_delta["comm"] + event_delta["comm"] + land_delta["comm"],
		"lv": card_delta["lv"] + passive_delta["lv"] + event_delta["lv"] + land_delta["lv"],
		"fund": card_delta["fund"] + passive_delta["fund"] + event_delta["fund"] + land_delta["fund"],
	}

	var font = load("res://assets/fonts/Terminal-Grotesque-master/terminal-grotesque.ttf")
	var vbox: VBoxContainer = $MarginContainer/VBoxContainer
	var next_idx_pos: int = next_button.get_index()

	# Create a 3-column HBox: [spacer] [centered panel] [Next button]
	# The spacer matches the button width so the panel stays truly centered.
	var bottom_row := HBoxContainer.new()
	bottom_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bottom_row.add_theme_constant_override("separation", 20)
	vbox.add_child(bottom_row)
	vbox.move_child(bottom_row, next_idx_pos)

	# Reparent Next button into the row
	var btn_min_size := next_button.custom_minimum_size
	next_button.get_parent().remove_child(next_button)

	# Left spacer to balance the button on the right
	var left_spacer := Control.new()
	left_spacer.custom_minimum_size = Vector2(btn_min_size.x, 0)
	bottom_row.add_child(left_spacer)

	# (panel_wrapper will be inserted at index 1 below)

	# Next button goes last (right side)
	bottom_row.add_child(next_button)

	# White panel wrapper (matches panel-white-brown.tres exactly)
	var panel_wrapper := PanelContainer.new()
	var panel_sb := StyleBoxFlat.new()
	panel_sb.bg_color = Color(0.99215686, 0.98039216, 0.9019608, 1)
	panel_sb.border_width_left = 3
	panel_sb.border_width_top = 3
	panel_sb.border_width_right = 3
	panel_sb.border_width_bottom = 3
	panel_sb.border_color = Color(0.54901963, 0.2509804, 0.1254902, 1)
	panel_sb.corner_radius_top_left = 20
	panel_sb.corner_radius_top_right = 20
	panel_sb.corner_radius_bottom_right = 20
	panel_sb.corner_radius_bottom_left = 20
	panel_sb.shadow_color = Color(0, 0, 0, 0.15)
	panel_sb.shadow_size = 1
	panel_sb.shadow_offset = Vector2(3, 3)
	panel_sb.content_margin_left = 20
	panel_sb.content_margin_top = 12
	panel_sb.content_margin_right = 20
	panel_sb.content_margin_bottom = 12
	panel_wrapper.add_theme_stylebox_override("panel", panel_sb)
	panel_wrapper.size_flags_horizontal = Control.SIZE_EXPAND_FILL + Control.SIZE_SHRINK_CENTER
	panel_wrapper.size_flags_vertical = Control.SIZE_SHRINK_CENTER

	var inner_hbox := HBoxContainer.new()
	inner_hbox.add_theme_constant_override("separation", 20)
	inner_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	panel_wrapper.add_child(inner_hbox)

	# Title label on the left
	var title_label := Label.new()
	title_label.text = "Net Round\nChange"
	title_label.add_theme_font_override("font", font)
	title_label.add_theme_font_size_override("font_size", 28)
	title_label.add_theme_color_override("font_color", Color(0.54901963, 0.2509804, 0.1254902, 1))
	title_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	inner_hbox.add_child(title_label)

	# Chips row to the right of the title
	var chips_row := HBoxContainer.new()
	chips_row.alignment = BoxContainer.ALIGNMENT_CENTER
	chips_row.add_theme_constant_override("separation", 10)
	inner_hbox.add_child(chips_row)

	for def in METRIC_DEFS:
		var val: int = net.get(def["key"], 0)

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
		sb.content_margin_left = 8
		sb.content_margin_top = 2
		sb.content_margin_right = 8
		sb.content_margin_bottom = 2
		pc.add_theme_stylebox_override("panel", sb)

		var hbox := HBoxContainer.new()
		hbox.alignment = BoxContainer.ALIGNMENT_CENTER
		hbox.add_theme_constant_override("separation", 6)
		pc.add_child(hbox)

		var icon := TextureRect.new()
		icon.custom_minimum_size = Vector2(32, 32)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icon.texture = load(def["icon_tex"])
		icon.modulate = def["border"]
		hbox.add_child(icon)

		var lbl := Label.new()
		lbl.add_theme_font_override("font", font)
		lbl.add_theme_font_size_override("font_size", 30)
		lbl.add_theme_color_override("font_color", def["border"])
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		if val > 0:
			lbl.text = "+%d" % val
		elif val < 0:
			lbl.text = "%d" % val
		else:
			lbl.text = "0"
		hbox.add_child(lbl)

		chips_row.add_child(pc)

	# Insert panel between spacer and Next button (index 1)
	bottom_row.add_child(panel_wrapper)
	bottom_row.move_child(panel_wrapper, 1)


# =============================================================================
# Land Effects UI (formatted replacement for plain story text)
# =============================================================================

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

func _hide_land_effects_ui() -> void:
	if _land_effects_node and is_instance_valid(_land_effects_node):
		_land_effects_node.visible = false

func _show_grid_viewport() -> void:
	# Hide the static Grid2
	grid2.visible = false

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
	# Board spans 768x768 pixels centered at (0,0)
	# Godot 4: zoom > 1 = zoomed IN, zoom < 1 = zoomed OUT
	# With viewport 768x768, zoom (0.5, 0.5) shows 768/0.5 = 1536px of world = plenty of room
	# We want the 768px board to fill most of the 768px viewport with a bit of padding
	# zoom = viewport_size / desired_world_size = 768 / 900 ≈ 0.85 shows 900px — too tight
	# zoom = 768 / 1200 = 0.64 shows 1200px — good padding
	var cam: Camera2D = grid_scene.get_node_or_null("Camera2D")
	if cam:
		cam.position = Vector2(0, 0)
		cam.zoom = Vector2(0.4, 0.4)
		cam.enabled = true

	_grid_viewport_container = svc

func _show_land_effects_ui() -> void:
	# Reuse existing node if already built
	if _land_effects_node and is_instance_valid(_land_effects_node):
		_land_effects_node.visible = true
		return

	var font = load("res://assets/fonts/Terminal-Grotesque-master/terminal-grotesque.ttf")

	var tile_counts := {
		"bigag": Global.open_corp_tiles,
		"localfarm": Global.open_local_tiles,
		"abandoned": Global.open_abandoned_tiles,
	}

	# Build a VBoxContainer to hold land type sections
	var land_vbox := VBoxContainer.new()
	land_vbox.add_theme_constant_override("separation", 18)
	story_container.add_child(land_vbox)
	_land_effects_node = land_vbox

	for lt in LAND_TYPES:
		var count: int = tile_counts.get(lt["key"], 0)
		if count <= 0:
			continue

		# Section container
		var section := VBoxContainer.new()
		section.add_theme_constant_override("separation", 10)
		land_vbox.add_child(section)

		# Header: "X tiles of [Land Type]"
		var header := Label.new()
		header.text = "%d tiles of %s" % [count, lt["name"]]
		header.add_theme_font_override("font", font)
		header.add_theme_font_size_override("font_size", 30)
		header.add_theme_color_override("font_color", lt["color"])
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
				_add_effect_chip(chips, def, val * count, font)


func _add_effect_chip(parent: HBoxContainer, def: Dictionary, val: int, font: Font) -> void:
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
	sb.content_margin_left = 8
	sb.content_margin_top = 4
	sb.content_margin_right = 8
	sb.content_margin_bottom = 4
	pc.add_theme_stylebox_override("panel", sb)

	var hbox := HBoxContainer.new()
	hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	hbox.add_theme_constant_override("separation", 5)
	pc.add_child(hbox)

	var icon := TextureRect.new()
	icon.custom_minimum_size = Vector2(26, 26)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.texture = load(def["icon_tex"])
	icon.modulate = def["border"]
	hbox.add_child(icon)

	var lbl := Label.new()
	lbl.add_theme_font_override("font", font)
	lbl.add_theme_font_size_override("font_size", 26)
	lbl.add_theme_color_override("font_color", def["border"])
	if val > 0:
		lbl.text = "+%d" % val
	else:
		lbl.text = "%d" % val
	hbox.add_child(lbl)

	parent.add_child(pc)
