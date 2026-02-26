extends Control

signal voting_completed

@onready var players = $player_box.get_children()

# Injected references to shared textbox nodes (set via initialize())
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

var icon_positions = []

# Role Color Dictionary
var role_colors = {"Community Leader": "1B4398", "Environmentalist":"388A15", "Green Economist":"A66C09", "Local Farmer": "AD2727"}


func _ready() -> void:
	# bind buttons to roles
	for player in players:
		player.pressed.connect(choose_player.bind(player))
	# Connect cast vote button
	$cast_vote_text/Cast_Vote.pressed.connect(_on_cast_vote_pressed)
	$cast_vote_text/Cancel_Vote.pressed.connect(_on_cancel_vote_pressed)

func initialize(p_top_text: RichTextLabel, p_next_button: Button, p_summary_button: Button, p_grid_scene: Node2D, p_board_icons: Dictionary, p_metrics_table: Control = null, p_proposal_detail: Control = null) -> void:
	top_text = p_top_text
	next_button = p_next_button
	summary_button = p_summary_button
	grid_scene_ref = p_grid_scene
	board_icons_ref = p_board_icons
	metrics_table_ref = p_metrics_table
	proposal_detail_ref = p_proposal_detail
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

	# Disconnect shared button signals if connected
	if next_button and next_button.pressed.is_connected(_on_next_button_pressed):
		next_button.pressed.disconnect(_on_next_button_pressed)
	if summary_button and summary_button.pressed.is_connected(_on_summary_button_pressed):
		summary_button.pressed.disconnect(_on_summary_button_pressed)

func _available_players() -> void:
	# Clear preview
	if proposal_detail_ref:
		proposal_detail_ref.visible = false
	if metrics_table_ref:
		metrics_table_ref.clear_preview()
	top_text.text = "Click on a player to cast their vote."
	top_text.visible = true
	$cast_vote_text.visible = false
	next_button.visible = false
	summary_button.visible = false
	# Darken option buttons until a player is selected
	for option_button in option_buttons_list:
		option_button.disabled = true
		option_button.focus_mode = 0
	if voted["Community Leader"] != "":
		$player_box/Comm.disabled = true
	else:
		$player_box/Comm.disabled = false
	if voted["Environmentalist"] != "":
		$player_box/Envi.disabled = true
	else:
		$player_box/Envi.disabled = false
	if voted["Green Economist"] != "":
		$player_box/Econ.disabled = true
	else:
		$player_box/Econ.disabled = false
	if voted["Local Farmer"] != "":
		$player_box/Farm.disabled = true
	else:
		$player_box/Farm.disabled = false

func choose_player(role: Button) -> void:
	if role.name == "Comm":
		voter = "Community Leader"
		goal_and_ability.text = "Goal: Community Wellbeing to 125\n\nAbility: Double Vote"
		goal_and_ability.set("theme_override_colors/font_color", Color(0.0, 0.243, 0.863, 1.0))
		highlight_player_icon(3)
	elif role.name == "Envi":
		voter = "Environmentalist"
		goal_and_ability.text = "Goal: Environment to 125\n\nAbility: Double an option's enviromental impact"
		goal_and_ability.set("theme_override_colors/font_color", Color(0.094, 0.306, 0.047, 1.0))
		highlight_player_icon(2)
	elif role.name == "Econ":
		voter = "Green Economist"
		goal_and_ability.text = "Goal: Economy to 125\n\nAbility: Cut cost in half"
		goal_and_ability.set("theme_override_colors/font_color", Color(0.438, 0.312, 0.029, 1.0))
		highlight_player_icon(1)
	else:
		voter = "Local Farmer"
		goal_and_ability.text = "Goal: Land Value to 175\n\nAbility: Veto on your land"
		goal_and_ability.set("theme_override_colors/font_color", Color(0.361, 0.051, 0.051, 1.0))
		highlight_player_icon(0)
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
	$cast_vote_text/Cast_Vote.disabled = true
	$cast_vote_text/Use_Ability.button_pressed = false
	$cast_vote_text/You_have_selected.text = "You have selected:"

	#if can't use ability (already used it or is local farmer)
	if voter == "Local Farmer" or Global.used_ability[voter] == true:
		$cast_vote_text/Use_Ability.disabled = true
	else:
		$cast_vote_text/Use_Ability.disabled = false
		

func highlight_player_icon(active_index: int) -> void:
	# Wait one frame so Godot's layout pass has computed icon sizes
	await get_tree().process_frame
	var icons = $player_box.get_children()
	for i in range(icons.size()):
		if i == active_index:
			# Pivot at bottom-center so the icon grows upward
			icons[i].disabled = false
			icons[i].pivot_offset = Vector2(icons[i].size.x / 2.0, icons[i].size.y)
			icons[i].scale = Vector2(1.3, 1.3)
		else:
			icons[i].disabled = true
			icons[i].pivot_offset = Vector2.ZERO
			icons[i].scale = Vector2(1.0, 1.0)

func choose_option(project: Button) -> void:
	var display_key = button_display_keys.get(project.name, project.name)
	selected = display_key
	$cast_vote_text/You_have_selected.text = "You have selected: %s" % selected
	$cast_vote_text/Cast_Vote.disabled = false
	# Show card preview and metric preview
	var card_data = button_card_data.get(project.name)
	if card_data:
		if proposal_detail_ref:
			proposal_detail_ref.populate(card_data)
			proposal_detail_ref.visible = true
		if metrics_table_ref:
			metrics_table_ref.show_preview(card_data)

func spawn_vote_icon() -> void:
	var project_index = -1;
	for i in range(0, button_display_keys.values().size()):
		if button_display_keys.values()[i] == selected:
			project_index = i
			
	var icon_position = $cast_vote_text.global_position
	if project_index != -1:
		icon_position =  option_buttons_list[project_index].global_position

	var vote_icon = TextureRect.new()
	vote_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	vote_icon.size =  Vector2(40, 40)
	
	# load texture based on who is voting
	if voter == "Community Leader":
		vote_icon.texture = load("res://assets/lv-art/player-leader.png")
	elif voter == "Environmentalist":
		vote_icon.texture = load("res://assets/lv-art/player-environmentalist.png")
	elif voter == "Green Economist":
		vote_icon.texture = load("res://assets/lv-art/player-economist.png")
	else:
		vote_icon.texture = load("res://assets/lv-art/player-farmer.png")


	$vote_icons.add_child(vote_icon)
	
	# move over if someone already voted
	vote_icon.global_position = icon_position
	for pos in icon_positions:
		if pos == vote_icon.global_position:
			if icon_positions.size() >= 2:
				vote_icon.position.y += 40
			if icon_positions.size() % 2 == 1:
				vote_icon.position.x += 40
	icon_positions.append(vote_icon.global_position)


func _on_cast_vote_pressed() -> void:
	# Clear preview
	if proposal_detail_ref:
		proposal_detail_ref.visible = false
	if metrics_table_ref:
		metrics_table_ref.clear_preview()
	spawn_vote_icon()

	$cast_vote_text.visible = false
	
	var icons = $player_box.get_children()
	for i in range(icons.size()):
		icons[i].pivot_offset = Vector2.ZERO
		icons[i].scale = Vector2(1.0, 1.0)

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

	# Hide interactive elements so the summary/next button is clickable
	$option_buttons.visible = false
	$player_box.visible = false
	$cast_vote_text.visible = false
	$vote_icons.visible = false

	if tie == false:
		_store_winning_card_data(winner)
		_show_winning_board_icon()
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
		_show_winning_board_icon()
		top_text.text = "And the winner, is %s" % winner
		next_button.visible = false
		# Hide interactive elements so summary button is clickable
		$option_buttons.visible = false
		$player_box.visible = false
		$cast_vote_text.visible = false
		$vote_icons.visible = false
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
				print("Environmentalist using ability")
				card_data.env = card_data.env * 2
				Global.used_ability["Environmentalist"] = true
				Global.double_environment = true
			if using_ability['Green Economist'] == true and voted["Green Economist"] == winner_key:
				print("Green Economist using ability")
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


func _show_winning_board_icon() -> void:
	for proposal in Global.proposals:
		var card_data: LandOptionCardData = proposal["card_data"]
		var role_name: String = proposal["role_name"]
		var display_key = "%s (%s)" % [card_data.name, role_name]
		if display_key == Global.winner:
			var role_key: String = proposal["role_key"]
			var icon_info = board_icons_ref.get(role_key)
			if icon_info and is_instance_valid(icon_info["node"]):
				icon_info["node"].visible = true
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
	var icons = $player_box.get_children()
	for icon in icons:
		icon.pivot_offset = Vector2.ZERO
		icon.scale = Vector2(1.0, 1.0)
	# Disable option buttons
	for option_button in option_buttons_list:
		option_button.disabled = true
		option_button.focus_mode = 0
	# Return to player selection
	_available_players()

func _on_summary_button_pressed() -> void:
	voting_completed.emit()
