extends Control

# -------------------------------------------------------------------
# METRIC DEFINITIONS (duplicated from EventScene — same colors/icons)
# -------------------------------------------------------------------

const METRIC_DEFS_5 := [
	{ "key": "env",  "name": "Environment",  "atlas_region": Rect2(80, 0, 16, 16),
	  "bg": Color(0.914, 0.961, 0.855), "border": Color(0.078, 0.616, 0.165),
	  "icon_color": Color(0.078, 0.616, 0.165),
	  "icon_tex": "res://assets/v1-pixel-art/icon-environment.png" },
	{ "key": "econ", "name": "Economy",      "atlas_region": Rect2(16, 16, 16, 16),
	  "bg": Color(0.980, 0.902, 0.749), "border": Color(0.890, 0.541, 0.086),
	  "icon_color": Color(0.890, 0.541, 0.086),
	  "icon_tex": "res://assets/v1-pixel-art/icon-economy.png" },
	{ "key": "comm", "name": "Community",    "atlas_region": Rect2(32, 32, 16, 16),
	  "bg": Color(0.851, 0.918, 0.996), "border": Color(0.204, 0.482, 0.902),
	  "icon_color": Color(0.204, 0.482, 0.902),
	  "icon_tex": "res://assets/v1-pixel-art/icon-community.png" },
	{ "key": "lv",   "name": "Land Value",   "atlas_region": Rect2(16, 0, 16, 16),
	  "bg": Color(0.969, 0.863, 0.863), "border": Color(0.678, 0.153, 0.153),
	  "icon_color": Color(0.678, 0.153, 0.153),
	  "icon_tex": "res://assets/v1-pixel-art/icon-farmvalue.png" },
	{ "key": "fund", "name": "Fund",         "atlas_region": Rect2(-1, -1, -1, -1),
	  "bg": Color(0.941, 0.922, 0.871), "border": Color(0.522, 0.035, 0.035),
	  "icon_color": Color("#5C0D0D"),
	  "icon_tex": "res://assets/v1-pixel-art/icon-fund.png" },
]

const METRIC_DEFS_3 := [
	{ "key": "env",  "name": "Environment",  "atlas_region": Rect2(80, 0, 16, 16),
	  "bg": Color(0.914, 0.961, 0.855), "border": Color(0.078, 0.616, 0.165),
	  "icon_color": Color(0.078, 0.616, 0.165),
	  "icon_tex": "res://assets/v1-pixel-art/icon-environment.png", },
	{ "key": "econ", "name": "Economy",      "atlas_region": Rect2(16, 16, 16, 16),
	  "bg": Color(0.980, 0.902, 0.749), "border": Color(0.890, 0.541, 0.086),
	  "icon_color": Color(0.890, 0.541, 0.086),
	  "icon_tex": "res://assets/v1-pixel-art/icon-economy.png" },
	{ "key": "comm", "name": "Community",    "atlas_region": Rect2(32, 32, 16, 16),
	  "bg": Color(0.851, 0.918, 0.996), "border": Color(0.204, 0.482, 0.902),
	  "icon_color": Color(0.204, 0.482, 0.902),
	  "icon_tex": "res://assets/v1-pixel-art/icon-community.png" },
]

# -------------------------------------------------------------------
# LAND TYPE EFFECT DICTIONARY
# -------------------------------------------------------------------

const CORP_TILE_EFFECTS = {"econ": -1, "env": -1, "comm": -1, "lv": 0}
const LOCAL_TILE_EFFECTS = {"econ": 1, "env": -1, "comm": 0, "lv": 1}

# -------------------------------------------------------------------
# NODE REFERENCES
# -------------------------------------------------------------------

@onready var next_round_btn: Button = $Background/Content/ButtonRow/NextRoundButton
@onready var end_game_btn: Button   = $Background/Content/ButtonRow/EndGameButton

@onready var winning_card_title: Label         = $Background/Content/ColumnsRow/CardPanel/PanelVBox/WinningCardTitle
@onready var winning_card_metrics: VBoxContainer = $Background/Content/ColumnsRow/CardPanel/PanelVBox/WinningCardMetrics

@onready var passives_section: VBoxContainer   = $Background/Content/ColumnsRow/CardPanel/PanelVBox/PassivesSection
@onready var passives_title: Label             = $Background/Content/ColumnsRow/CardPanel/PanelVBox/PassivesSection/PassivesTitle
@onready var passives_metrics: VBoxContainer   = $Background/Content/ColumnsRow/CardPanel/PanelVBox/PassivesSection/PassivesMetrics

@onready var event_title: Label                = $Background/Content/ColumnsRow/EventPanel/PanelVBox/EventTitle
@onready var event_metrics: VBoxContainer      = $Background/Content/ColumnsRow/EventPanel/PanelVBox/EventMetrics

@onready var land_title: Label                = $Background/Content/ColumnsRow/LandPanel/PanelVBox/LandTitle
@onready var land_metrics: VBoxContainer      = $Background/Content/ColumnsRow/LandPanel/PanelVBox/LandMetrics

@onready var net_metrics: HBoxContainer        = $Background/Content/NetChangeBar/NetHBox/NetMetrics

# -------------------------------------------------------------------
# READY
# -------------------------------------------------------------------

func _ready() -> void:
	# Button visibility
	end_game_btn.visible = false
	next_round_btn.visible = true

	# Track winner
	Global.chosen.append(Global.winner)
	var win_effects
	var win: LandOptionCardData = Global.winning_card_data
	if win == null:
		win_effects = {
		"env": 0, "econ": 0, "comm": 0,
		"lv": 0, "fund": 0,
		}
		
	# ---- Compute passive totals from prior placed cards ----
	var passive_env := 0
	var passive_comm := 0
	var passive_econ := 0
	var prior_card_count: int = Global.placed_cards.size() - 1  # exclude this round's card

	for i in range(prior_card_count):
		var card: LandOptionCardData = Global.placed_cards[i]["card_data"]
		passive_env += card.per_round_env
		passive_comm += card.per_round_comm
		passive_econ += card.per_round_econ
	
	var land_type_text = ""
	if win != null:
		# ---- Winning card effects dict ----
		win_effects = {
			"env": win.env, "econ": win.econ, "comm": win.comm,
			"lv": win.land_value, "fund": -win.cost,
		}
		# --- Winning card land effects ---
		# If we have a winner, update the remaining land
		var tiles_covered = win.grid_size.x * win.grid_size.y
		match Global.winning_card_land:
			1:
				Global.open_corp_tiles -= tiles_covered
				land_type_text = "BigAg Land"
			2: 
				Global.open_local_tiles -= tiles_covered
				land_type_text = "Local Farmand"
			3:
				Global.open_abandoned_tiles -= tiles_covered
				land_type_text = "Abandoned Land"
			_:
				pass
	
	var corp_land_efx : Dictionary = {"env": 0, "comm": 0, "econ": 0, "lv": 0}
	var local_land_efx : Dictionary = {"env": 0, "comm": 0, "econ": 0, "lv": 0}
	
	# Update the land effects
	for metric in corp_land_efx:
		corp_land_efx[metric] += CORP_TILE_EFFECTS[metric] * Global.open_corp_tiles
		local_land_efx[metric] += LOCAL_TILE_EFFECTS[metric] * Global.open_local_tiles
	
	# Combine land effects
	var land_effects := {
		"env":  corp_land_efx["env"]  + local_land_efx["env"],
		"econ": corp_land_efx["econ"] + local_land_efx["econ"],
		"comm": corp_land_efx["comm"] + local_land_efx["comm"],
		"lv":   corp_land_efx["lv"]   + local_land_efx["lv"],
		"fund": 0,
	}
		
	# ---- Apply all effects to Global (same as old summary.gd) ----
	for i in range(prior_card_count):
		var card: LandOptionCardData = Global.placed_cards[i]["card_data"]
		Global.environment += card.per_round_env
		Global.community += card.per_round_comm
		Global.economy += card.per_round_econ

	if win != null:
		Global.environment += win.env
		Global.community += win.comm
		Global.economy += win.econ
		Global.landvalue += win.land_value
		Global.fund -= win.cost
		
		# ---- Populate winning card section ----
		winning_card_title.text = "%s" % win.name
	else:
		winning_card_title.text = "No winner this round"
	_populate_metric_rows(winning_card_metrics, METRIC_DEFS_5, win_effects)
	
	# Update land type effects
	Global.environment += land_effects["env"]
	Global.community += land_effects["comm"]
	Global.economy += land_effects["econ"]
	Global.landvalue += land_effects["lv"]
	Global.fund += land_effects["fund"]
	
	# Set land title text
	land_title.text = "Unused Land Effects"
	if win != null:
		land_title.text = " Built on " + land_type_text
	
	# Populate land type section
	_populate_metric_rows(land_metrics, METRIC_DEFS_5, land_effects)
	
	# ---- Populate passives section ----
	if prior_card_count > 0:
		passives_section.visible = true
		passives_title.text = "Per-Round Passives  (%d card%s)" % [prior_card_count, "s" if prior_card_count != 1 else ""]
		var passive_effects := { "env": passive_env, "econ": passive_econ, "comm": passive_comm }
		_populate_metric_rows(passives_metrics, METRIC_DEFS_3, passive_effects)
	else:
		passives_section.visible = false

	# ---- Populate event section ----
	var evt_name: String = Global.last_event_name
	var evt_prot: int = Global.last_event_protection_count
	var evt_fx: Dictionary = Global.last_event_effects

	event_title.text = "%s  (%d protection%s)" % [evt_name, evt_prot, "s" if evt_prot != 1 else ""]
	_populate_metric_rows(event_metrics, METRIC_DEFS_5, evt_fx)

	# ---- Populate net change bar ----
	var net := { "env": 0, "econ": 0, "comm": 0, "lv": 0, "fund": 0 }
	for key in net:
		net[key] = win_effects.get(key, 0) + evt_fx.get(key, 0) + land_effects.get(key, 0)
	net["env"] += passive_env
	net["econ"] += passive_econ
	net["comm"] += passive_comm
	_populate_metric_chips(net_metrics, METRIC_DEFS_5, net)
	
	if Global.halve_cost == true:
		win.cost = win.cost * 2
		Global.halve_cost = false
	if Global.double_environment == true:
		@warning_ignore("integer_division")
		win.env = win.env / 2
		Global.double_environment = false
	
	# end game if we have no more round OR we run out of funds
	#TODO: indicate to player if they ran out of money at end screen
	if Global.current_round == Global.MAX_ROUNDS || Global.fund < 5:
		next_round_btn.visible = false
		end_game_btn.visible = true

# -------------------------------------------------------------------
# BUILD METRIC ROWS (for column panels — icon + name + value per row)
# -------------------------------------------------------------------

func _populate_metric_rows(container: VBoxContainer, defs: Array, values: Dictionary) -> void:
	#var atlas = load("res://assets/sprout-lands-ui/All Icons.png")
	var fund_tex = load("res://assets/v1-pixel-art/icon-fund.png")
	var font = load("res://assets/fonts/Terminal-Grotesque-master/terminal-grotesque.ttf")

	for def in defs:
		var val: int = values.get(def["key"], 0)

		var row := HBoxContainer.new()
		row.custom_minimum_size = Vector2(0, 36)
		row.add_theme_constant_override("separation", 10)

		# --- Icon in colored panel ---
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
		icon_panel.custom_minimum_size = Vector2(36, 36)

		var icon := TextureRect.new()
		icon.custom_minimum_size = Vector2(26, 26)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

		var region: Rect2 = def["atlas_region"]
		if region.position.x >= 0:
			#var at := AtlasTexture.new()
			#at.atlas = atlas
			#at.region = region
			#icon.texture = at
			icon.texture = load(def["icon_tex"])
			icon.modulate = def["icon_color"]
		else:
			icon.texture = fund_tex
			icon.modulate = def["icon_color"]

		icon_panel.add_child(icon)
		row.add_child(icon_panel)

		# --- Metric name label ---
		var name_lbl := Label.new()
		name_lbl.text = def["name"]
		name_lbl.add_theme_font_override("font", font)
		name_lbl.add_theme_font_size_override("font_size", 26)
		name_lbl.add_theme_color_override("font_color", Color(0.2, 0.2, 0.2))
		name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		name_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		row.add_child(name_lbl)

		# --- Value label ---
		var val_lbl := Label.new()
		val_lbl.add_theme_font_override("font", font)
		val_lbl.add_theme_font_size_override("font_size", 30)
		val_lbl.add_theme_color_override("font_color", def["border"])
		val_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		val_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

		if val > 0:
			val_lbl.text = "+%d" % val
		elif val < 0:
			val_lbl.text = "%d" % val
		else:
			val_lbl.text = "0"

		row.add_child(val_lbl)
		container.add_child(row)

# -------------------------------------------------------------------
# BUILD METRIC CHIPS (for net change bar — compact horizontal style)
# -------------------------------------------------------------------

func _populate_metric_chips(container: HBoxContainer, defs: Array, values: Dictionary) -> void:
	#var atlas = load("res://assets/sprout-lands-ui/All Icons.png")
	var fund_tex = load("res://assets/v1-pixel-art/icon-fund.png")
	var font = load("res://assets/fonts/Terminal-Grotesque-master/terminal-grotesque.ttf")

	for def in defs:
		var val: int = values.get(def["key"], 0)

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
		icon.custom_minimum_size = Vector2(28, 28)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

		var region: Rect2 = def["atlas_region"]
		if region.position.x >= 0:
			#var at := AtlasTexture.new()
			#at.atlas = atlas
			#at.region = region
			#icon.texture = at
			icon.texture = load(def["icon_tex"])
			icon.modulate = def["icon_color"]
		else:
			icon.texture = fund_tex
			icon.modulate = def["icon_color"]

		hbox.add_child(icon)

		var lbl := Label.new()
		lbl.add_theme_font_override("font", font)
		lbl.add_theme_font_size_override("font_size", 28)
		lbl.add_theme_color_override("font_color", def["border"])
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

		if val > 0:
			lbl.text = "+%d" % val
		elif val < 0:
			lbl.text = "%d" % val
		else:
			lbl.text = "0"

		hbox.add_child(lbl)
		container.add_child(pc)

# -------------------------------------------------------------------
# BUTTON HANDLERS
# -------------------------------------------------------------------

func _on_next_round() -> void:
	Global.current_round += 1
	get_tree().change_scene_to_file("res://scenes/start.tscn")

func _on_end_game() -> void:
	get_tree().change_scene_to_file("res://scenes/End.tscn")
