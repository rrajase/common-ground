extends Control

signal voting_completed

# Injected references to shared textbox nodes (set via initialize())
var player_buttons_ref: Dictionary = {}  # "Comm" -> Button, etc.
var top_text: RichTextLabel
var next_button: Button
var summary_button: Button
var grid_scene_ref: Node2D = null
var board_icons_ref: Dictionary = {}
var metrics_table_ref: Control = null
var proposal_detail_ref: Control = null
var button_card_data: Dictionary = {}  # btn.name -> LandOptionCardData

# references to goal and ability
@onready var goal_and_ability_panel: Panel = $cast_vote_text/goal_and_ability_panel
@onready var goal_and_ability: Label = $cast_vote_text/goal_and_ability_panel/goal_and_ability

# global variables
var tiebreaker = RandomNumberGenerator.new()
var selected = ""
var voter = ""
var ties = []

var options: Dictionary = {}  # display_key -> vote count
var option_buttons_list: Array = []  # dynamically created Button nodes
var button_display_keys: Dictionary = {}  # button node name -> display_key
var voted = {"Community Leader": "", "Environmentalist": "", "Green Economist": "", "Local Farmer": ""}
var using_ability = {"Green Economist": false, "Environmentalist": false}

var vote_counts_per_option: Dictionary = {}  # project_index -> count of votes placed

# Role Color Dictionary
var role_colors = {"Community Leader": "1B4398", "Environmentalist":"388A15", "Green Economist":"A66C09", "Local Farmer": "AD2727"}


func _ready() -> void:
	# Connect cast vote button
	$cast_vote_text/Cast_Vote.pressed.connect(_on_cast_vote_pressed)
	$cast_vote_text/Cancel_Vote.pressed.connect(_on_cancel_vote_pressed)
	$cast_vote_text/Use_Ability.toggled.connect(_on_ability_toggled)

func initialize(p_top_text: RichTextLabel, p_next_button: Button, p_summary_button: Button, p_grid_scene: Node2D, p_board_icons: Dictionary, p_metrics_table: Control = null, p_proposal_detail: Control = null, p_player_buttons: Array = []) -> void:
	top_text = p_top_text
	next_button = p_next_button
	summary_button = p_summary_button
	grid_scene_ref = p_grid_scene
	board_icons_ref = p_board_icons
	metrics_table_ref = p_metrics_table
	proposal_detail_ref = p_proposal_detail
	# Set up player buttons from injected references
	player_buttons_ref = {}
	for btn in p_player_buttons:
		player_buttons_ref[btn.name] = btn
		btn.disabled = false
		btn.pressed.connect(choose_player.bind(btn))
	# Connect shared button signals
	next_button.pressed.connect(_on_next_button_pressed)
	summary_button.pressed.connect(_on_summary_button_pressed)
	setup_options()
	_available_players()

func setup_options() -> void:
	# Clear any existing dynamic buttons
	for child in $option_buttons.get_children():
		child.queue_free()
	option_buttons_list = []
	button_display_keys = {}
	button_card_data = {}
	options = {}

	for i in range(Global.proposals.size()):
		var proposal = Global.proposals[i]
		var card_data: LandOptionCardData = proposal["card_data"]
		var role_name: String = proposal["role_name"]
		var display_key = "%s (%s)" % [card_data.name, role_name]

		var btn = Button.new()
		btn.name = "option_%d" % i
		btn.expand_icon = true
		if card_data.image:
			btn.icon = card_data.image

		# Position button dynamically based on where the board icon was placed
		var role_key = proposal["role_key"]
		var icon_info = board_icons_ref.get(role_key)
		if icon_info and grid_scene_ref:
			var world_pos = grid_scene_ref.to_global(icon_info["local_pos"])
			var effective_scale = grid_scene_ref.get_global_transform().get_scale()
			var visual_size = Vector2(card_data.grid_size) * 128.0 * effective_scale
			var container_pos = $option_buttons.global_position
			var relative = world_pos - container_pos
			btn.offset_left = relative.x - visual_size.x / 2.0
			btn.offset_top = relative.y - visual_size.y / 2.0
			btn.offset_right = relative.x + visual_size.x / 2.0
			btn.offset_bottom = relative.y + visual_size.y / 2.0

		$option_buttons.add_child(btn)
		btn.focus_mode = 0
		btn.pressed.connect(choose_option.bind(btn))

		option_buttons_list.append(btn)
		button_display_keys[btn.name] = display_key
		button_card_data[btn.name] = card_data
		options[display_key] = 0

func reset() -> void:
	selected = ""
	voter = ""
	ties = []
	options = {}
	button_display_keys = {}
	option_buttons_list = []
	button_card_data = {}
	metrics_table_ref = null
	proposal_detail_ref = null
	voted = {"Community Leader": "", "Environmentalist": "", "Green Economist": "", "Local Farmer": ""}
	using_ability = {"Green Economist": false, "Environmentalist": false}
	vote_counts_per_option = {}

	# Disconnect player button signals and re-disable
	for btn in player_buttons_ref.values():
		var bound_callable = choose_player.bind(btn)
		if btn.pressed.is_connected(bound_callable):
			btn.pressed.disconnect(bound_callable)
		btn.visible = true
		btn.disabled = true
		btn.modulate = Color(1, 1, 1, 1)
		btn.pivot_offset = Vector2.ZERO
		btn.scale = Vector2(1.0, 1.0)
	player_buttons_ref = {}

	# Disconnect shared button signals if connected
	if next_button and next_button.pressed.is_connected(_on_next_button_pressed):
		next_button.pressed.disconnect(_on_next_button_pressed)
	if summary_button and summary_button.pressed.is_connected(_on_summary_button_pressed):
		summary_button.pressed.disconnect(_on_summary_button_pressed)

func _available_players() -> void:
	# Reset selection state for next voter
	selected = ""
	voter = ""
	# Clear preview
	if proposal_detail_ref:
		proposal_detail_ref.visible = false
	if metrics_table_ref:
		metrics_table_ref.clear_preview()
	top_text.text = "Click on a player icon to cast their vote."
	top_text.visible = true
	$cast_vote_text.visible = false
	next_button.visible = false
	summary_button.visible = false
	# Keep option buttons enabled so players can preview projects before picking a voter
	for option_button in option_buttons_list:
		option_button.disabled = false
		option_button.focus_mode = 1
	var role_map = {"comm": "Community Leader", "env": "Environmentalist", "econ": "Green Economist", "farm": "Local Farmer"}
	for btn_name in role_map:
		var has_voted = voted[role_map[btn_name]] != ""
		player_buttons_ref[btn_name].disabled = has_voted
		player_buttons_ref[btn_name].modulate = Color(0.4, 0.4, 0.4, 0.7) if has_voted else Color(1, 1, 1, 1)

func choose_player(role: Button) -> void:
	if role.name == "comm":
		voter = "Community Leader"
		goal_and_ability.text = "Goal: Community Wellbeing to 125\n\nAbility: Double Vote"
		goal_and_ability.set("theme_override_colors/font_color", Color(0.0, 0.243, 0.863, 1.0))
	elif role.name == "env":
		voter = "Environmentalist"
		goal_and_ability.text = "Goal: Environment to 125\n\nAbility: Double an option's enviromental impact"
		goal_and_ability.set("theme_override_colors/font_color", Color(0.094, 0.306, 0.047, 1.0))
	elif role.name == "econ":
		voter = "Green Economist"
		goal_and_ability.text = "Goal: Economy to 125\n\nAbility: Cut cost in half"
		goal_and_ability.set("theme_override_colors/font_color", Color(0.438, 0.312, 0.029, 1.0))
	elif role.name == "farm":
		voter = "Local Farmer"
		goal_and_ability.text = "Goal: Land Value to 175\n\nAbility: Veto on your land"
		goal_and_ability.set("theme_override_colors/font_color", Color(0.361, 0.051, 0.051, 1.0))
	else: 
		voter = "player unknown"
		goal_and_ability.text = "Player unknown"
	highlight_player_icon(role.name)
	# disable clicking players
	#for player in players:
		#player.disabled = true

	for option_button in option_buttons_list:
		option_button.focus_mode = 1

	# enable clicking roles
	for option_button in option_buttons_list:
		option_button.disabled = false

	# set label properties
	top_text.text = "[color=%s]%s[/color] Vote. Select a project, choose whether to use your ability, and cast your vote." % [role_colors[voter], voter]
	$cast_vote_text.visible = true
	# Enable Cast_Vote only if a project was already previewed, otherwise keep disabled
	$cast_vote_text/Cast_Vote.disabled = (selected == "")
	$cast_vote_text/Use_Ability.button_pressed = false
	$cast_vote_text/You_have_selected.text = "You have selected:" if selected == "" else "You have selected: %s" % selected

	#if can't use ability (already used it or is local farmer)
	if voter == "Local Farmer" or Global.used_ability[voter] == true:
		$cast_vote_text/Use_Ability.disabled = true
	else:
		$cast_vote_text/Use_Ability.disabled = false
		

func highlight_player_icon(active_name: String) -> void:
	# Wait one frame so Godot's layout pass has computed icon sizes
	await get_tree().process_frame
	for btn_name in player_buttons_ref:
		var btn = player_buttons_ref[btn_name]
		if btn_name == active_name:
			# Pivot at bottom-center so the icon grows upward
			btn.disabled = false
			btn.pivot_offset = Vector2(btn.size.x / 2.0, btn.size.y)
			btn.scale = Vector2(1.3, 1.3)
		else:
			btn.disabled = true
			btn.pivot_offset = Vector2.ZERO
			btn.scale = Vector2(1.0, 1.0)

func choose_option(project: Button) -> void:
	var display_key = button_display_keys.get(project.name, project.name)
	selected = display_key
	$cast_vote_text/You_have_selected.text = "You have selected: %s" % selected
	# Only enable Cast_Vote when both a voter and an option are selected
	$cast_vote_text/Cast_Vote.disabled = (voter == "")
	# Show card preview and metric preview
	var card_data = button_card_data.get(project.name)
	if card_data:
		var preview_data = _get_ability_modified_card(card_data)
		if proposal_detail_ref:
			proposal_detail_ref.populate(preview_data)
			proposal_detail_ref.visible = true
		if metrics_table_ref:
			metrics_table_ref.show_preview(preview_data)

func _get_ability_modified_card(card_data: LandOptionCardData) -> LandOptionCardData:
	if voter == "" or not $cast_vote_text/Use_Ability.button_pressed:
		return card_data
	var modified = card_data.duplicate()
	if voter == "Environmentalist" and not Global.used_ability["Environmentalist"]:
		modified.env = modified.env * 2
	elif voter == "Green Economist" and not Global.used_ability["Green Economist"]:
		@warning_ignore("integer_division")
		modified.cost = modified.cost / 2
	return modified

func _on_ability_toggled(_toggled: bool) -> void:
	if selected == "":
		return
	# Find the card_data for the currently selected option
	var card_data: LandOptionCardData = null
	for btn_name in button_display_keys:
		if button_display_keys[btn_name] == selected:
			card_data = button_card_data[btn_name]
			break
	if card_data:
		var preview_data = _get_ability_modified_card(card_data)
		if proposal_detail_ref and proposal_detail_ref.visible:
			proposal_detail_ref.populate(preview_data)
		if metrics_table_ref:
			metrics_table_ref.show_preview(preview_data)

func spawn_vote_icon() -> void:
	var project_index = -1
	for i in range(button_display_keys.values().size()):
		if button_display_keys.values()[i] == selected:
			project_index = i

	var vote_icon = TextureRect.new()
	vote_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	vote_icon.size = Vector2(40, 40)

	# load texture based on who is voting
	if voter == "Community Leader":
		vote_icon.texture = load("res://assets/v1-pixel-art/player-comm.png")
	elif voter == "Environmentalist":
		vote_icon.texture = load("res://assets/v1-pixel-art/player-env.png")
	elif voter == "Green Economist":
		vote_icon.texture = load("res://assets/v1-pixel-art/player-econ.png")
	else:
		vote_icon.texture = load("res://assets/v1-pixel-art/player-farm.png")

	$vote_icons.add_child(vote_icon)

	# Position at the option button, then offset in a 2-column grid
	var base_position = $cast_vote_text.global_position
	if project_index != -1:
		base_position = option_buttons_list[project_index].global_position

	var count = vote_counts_per_option.get(project_index, 0)
	vote_icon.global_position = base_position + Vector2((count % 2) * 40, (count / 2) * 40)
	vote_counts_per_option[project_index] = count + 1


func _on_cast_vote_pressed() -> void:
	# Clear preview
	if proposal_detail_ref:
		proposal_detail_ref.visible = false
	if metrics_table_ref:
		metrics_table_ref.clear_preview()
	spawn_vote_icon()

	$cast_vote_text.visible = false
	
	for btn in player_buttons_ref.values():
		btn.pivot_offset = Vector2.ZERO
		btn.scale = Vector2(1.0, 1.0)

	if voter == "Green Economist" and $cast_vote_text/Use_Ability.button_pressed == true:
		using_ability["Green Economist"] = true
	if voter == "Environmentalist" and $cast_vote_text/Use_Ability.button_pressed == true:
		using_ability["Environmentalist"] = true
	# if the community leader uses their ability
	if voter == "Community Leader" and $cast_vote_text/Use_Ability.button_pressed == true:
		Global.used_ability["Community Leader"] = true
		options[selected] += 2
		spawn_vote_icon()
	else:
		options[selected] += 1
	voted[voter] = selected

	# check if all players have voted
	var all_players_voted = true
	for voted_status in voted.values():
		if voted_status == "":
			all_players_voted = false

	if all_players_voted == false:
		_available_players() # go back to start
	else:
		all_voted()

func all_voted() -> void:
	# Clear preview
	if proposal_detail_ref:
		proposal_detail_ref.visible = false
	if metrics_table_ref:
		metrics_table_ref.clear_preview()
	var winner = ""
	var votes = 0
	var tie = false

	# calculate a winner
	for project in options:
		if options[project] > votes:
			winner = project
			Global.winner = winner
			votes = options[project]
			Global.votes = votes

	# check if there is a tie
	for project in options:
		if options[project] == votes:
			ties.append(project)

	if ties.size() > 1:
		tie = true

	# Hide interactive controls but keep board icons and vote markers visible
	for btn in player_buttons_ref.values():
		btn.visible = false
	$cast_vote_text.visible = false
	# Make option buttons non-interactive but still visible on board
	for option_button in option_buttons_list:
		option_button.disabled = true
		option_button.mouse_filter = Control.MOUSE_FILTER_IGNORE

	if tie == false:
		_store_winning_card_data(winner)
		_highlight_winning_option(winner)
		top_text.text = "And the winner, with " + str(votes) + " votes, is %s" % winner
		summary_button.visible = true
	else:
		if ties.size() == 2:
			top_text.text = "It's a tie between " + ties[0] + " and " + ties[1]
		elif ties.size() == 3:
			top_text.text = "It's a tie between " + ties[0] + ", " + ties[1]+ ", and " + ties[2]
		elif ties.size() == 4:
			top_text.text = "It's a tie between " + ties[0] + ", " + ties[1]+ ", " + ties[2] + ", and " + ties[3]
		next_button.visible = true


func _on_next_button_pressed() -> String:

	if ties.size() > 1:
		tiebreaker.randomize()
		var project = tiebreaker.randi_range(0, ties.size()-1)
		var winner = ties[project]
		Global.winner = winner
		_store_winning_card_data(winner)
		_highlight_winning_option(winner)
		top_text.text = "And the winner, is %s" % winner
		next_button.visible = false
		# Hide interactive controls but keep board icons and vote markers
		for btn in player_buttons_ref.values():
			btn.visible = false
		$cast_vote_text.visible = false
		summary_button.visible = true
		return winner
	else:
		next_button.visible = false
		summary_button.visible = true
		return ties[0]


func _store_winning_card_data(winner_key: String) -> void:
		
	for proposal in Global.proposals:
		var card_data: LandOptionCardData = proposal["card_data"]
		
		var role_name: String = proposal["role_name"]
		var display_key = "%s (%s)" % [card_data.name, role_name]
		if display_key == winner_key:
			if using_ability['Environmentalist'] == true and voted["Environmentalist"] == winner_key:
				card_data.env = card_data.env * 2
				Global.used_ability["Environmentalist"] = true
				Global.double_environment = true
			if using_ability['Green Economist'] == true and voted["Green Economist"] == winner_key:
				@warning_ignore("integer_division")
				card_data.cost = card_data.cost / 2
				Global.used_ability["Green Economist"] = true
				Global.halve_cost = true
			# Local Farmer can't veto if they voted for the project
			if voted["Local Farmer"] != winner_key:
				Global.can_veto = true
			else:
				Global.can_veto = false

			

			Global.winning_card_data = card_data
			return


func _highlight_winning_option(winner_key: String) -> void:
	for btn in option_buttons_list:
		if button_display_keys.get(btn.name) == winner_key:
			btn.disabled = false
			btn.mouse_filter = Control.MOUSE_FILTER_IGNORE
			break

func _on_cancel_vote_pressed() -> void:
	# Clear preview
	if proposal_detail_ref:
		proposal_detail_ref.visible = false
	if metrics_table_ref:
		metrics_table_ref.clear_preview()
	# Reset state
	selected = ""
	voter = ""
	# Un-highlight player icons
	for btn in player_buttons_ref.values():
		btn.pivot_offset = Vector2.ZERO
		btn.scale = Vector2(1.0, 1.0)
	# Return to player selection
	_available_players()

func _on_summary_button_pressed() -> void:
	voting_completed.emit()
