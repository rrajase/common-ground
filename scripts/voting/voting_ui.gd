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


# specific references
@onready var goal_and_ability_panel: Panel = $cast_vote_text/goal_and_ability_panel
@onready var goal_and_ability: Label = $cast_vote_text/goal_and_ability_panel/goal_and_ability
@onready var revote_button: Button = $revote_button
@onready var vote_icons = $vote_icons
@onready var option_buttons = $option_buttons

# global variables
var tiebreaker = RandomNumberGenerator.new()
var selected = ""
var voter = ""
var voter_key = ""
var ties = []

var options: Dictionary = {}  # display_key -> vote count
var option_buttons_list: Array = []  # dynamically created Button nodes
var button_display_keys: Dictionary = {}  # button node name -> display_key
var voted = Global.make_voted_dict()
var using_ability = {"econ": false, "env": false, "comm": false, "farm": false}
var text_reader
var veto = false

var keep_player_btns_ref


var vote_counts_per_option: Dictionary = {}  # project_index -> count of votes placed

# Glow tracking
var _glowing_icon: Node2D = null
var _glowing_button: Button = null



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
	keep_player_btns_ref = p_player_buttons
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

		# Make button fully transparent so it doesn't cover the board icon glow
		var empty_style = StyleBoxEmpty.new()
		btn.add_theme_stylebox_override("normal", empty_style)
		btn.add_theme_stylebox_override("hover", empty_style)
		btn.add_theme_stylebox_override("pressed", empty_style)
		btn.add_theme_stylebox_override("disabled", empty_style)
		btn.add_theme_stylebox_override("focus", empty_style)

		$option_buttons.add_child(btn)
		btn.focus_mode = 0
		btn.pressed.connect(choose_option.bind(btn))

		option_buttons_list.append(btn)
		button_display_keys[btn.name] = display_key
		button_card_data[btn.name] = card_data
		options[display_key] = 0

func _goal_label(key: String) -> String:
	match key:
		"comm": return "Community Wellbeing"
		"env": return "Environment"
		"econ": return "Economy"
		"farm": return "Land Value"
	return ""

func _role_label(key: String) -> String:
	match key:
		"Community Leader)": return "comm"
		"Environmentalist)": return "env"
		"Green Economist)": return "econ"
		"Local Farmer)": return "farm"
	return ""

func reset() -> void:
	# Hide all board icon glows and re-hide icons
	for role_key in board_icons_ref:
		var node = board_icons_ref[role_key]["node"]
		if is_instance_valid(node):
			node.hide_glow()
			node.visible = false
	_glowing_icon = null
	_glowing_button = null
	selected = ""
	voter = ""
	voter_key = ""
	ties = []
	options = {}
	button_display_keys = {}
	option_buttons_list = []
	button_card_data = {}
	metrics_table_ref = null
	proposal_detail_ref = null
	voted = Global.make_voted_dict()
	using_ability = {"econ": false, "env": false, "comm":false, "farm": false}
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
	if text_reader:
		text_reader.kill()
	text_reader = top_text.create_tween()
	
	# Reset selection state for next voter
	selected = ""
	voter = ""
	voter_key = ""
	# Clear preview
	if proposal_detail_ref:
		proposal_detail_ref.visible = false
	if metrics_table_ref:
		metrics_table_ref.clear_preview()
	# add "it's time to vote!" if it's the first time running through this
	var start_text = "It's time to vote! Click on a player's icon to cast their vote."
	for vote in voted.values():
		if vote != "":
			start_text = "Click on a player's icon to cast their vote."
	top_text.visible = true
	top_text.visible_characters = 0
	top_text.text = start_text
	text_reader.tween_property(top_text, "visible_characters", top_text.get_total_character_count(), top_text.text.length()*Global.CHAR_READ_RATE)
	$cast_vote_text.visible = false
	next_button.visible = false
	summary_button.visible = false
	# Keep option buttons enabled so players can preview projects before picking a voter
	for option_button in option_buttons_list:
		option_button.disabled = false
		option_button.focus_mode = 1
	for btn_name in Global.ROLES:
		var has_voted = voted[btn_name] != ""
		player_buttons_ref[btn_name].disabled = has_voted
		player_buttons_ref[btn_name].modulate = Color(0.4, 0.4, 0.4, 0.7) if has_voted else Color(1, 1, 1, 1)
		
func choose_player(role: Button) -> void:
	if text_reader:
		text_reader.kill()
	text_reader = top_text.create_tween()
	voter_key = role.name
	if Global.ROLES.has(voter_key):
		var role_data = Global.ROLES[voter_key]
		voter = role_data["name"]
		goal_and_ability.text = "Goal: %s to %d\n\nAbility: %s" % [_goal_label(voter_key), role_data["goal_value"], role_data["ability"]]
		goal_and_ability.set("theme_override_colors/font_color", Color(role_data["goal_color"]))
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
	top_text.visible_characters = 0
	top_text.text = "[color=%s]%s[/color] Vote. Select a project, choose whether to use your ability, and cast your vote." % [Global.role_color(voter_key), voter]
	text_reader.tween_property(top_text, "visible_characters", top_text.get_total_character_count(), top_text.text.length()*Global.CHAR_READ_RATE)
	$cast_vote_text.visible = true
	# Enable Cast_Vote only if a project was already previewed, otherwise keep disabled
	$cast_vote_text/Cast_Vote.disabled = (selected == "")
	$cast_vote_text/Use_Ability.button_pressed = false

	#if can't use ability (already used it or is local farmer)
	if Global.used_ability[voter_key] == true:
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
			
			#btn.pressed.connect(choose_player.bind(btn))
			btn.pivot_offset = Vector2.ZERO
			btn.scale = Vector2(1.0, 1.0)

func cancel_from_player(btn: Button) -> void:
	btn.pressed.disconnect(cancel_from_player.bind(btn))
	_on_cancel_vote_pressed()

func choose_option(project: Button) -> void:
	if text_reader:
		text_reader.kill()
	text_reader = top_text.create_tween()
	var display_key = button_display_keys.get(project.name, project.name)
	selected = display_key
	top_text.visible_characters = 0
	top_text.text = "You have selected: %s." % selected
	text_reader.tween_property(top_text, "visible_characters", top_text.get_total_character_count(), top_text.text.length()*Global.CHAR_READ_RATE)
	# Only enable Cast_Vote when both a voter and an option are selected
	$cast_vote_text/Cast_Vote.disabled = (voter == "")
	# Hide all board icons first, then glow only the selected one
	for rk in board_icons_ref:
		var node = board_icons_ref[rk]["node"]
		if is_instance_valid(node):
			node.hide_glow()
			node.visible = false
	_glowing_icon = null
	var _proposal_index = int(project.name.split("_")[1])
	if _proposal_index < Global.proposals.size():
		var role_key = Global.proposals[_proposal_index]["role_key"]
		var icon_info = board_icons_ref.get(role_key)
		if icon_info and is_instance_valid(icon_info["node"]):
			icon_info["node"].show_glow(Color(1.0, 0.84, 0.0, 1.0), true)
			_glowing_icon = icon_info["node"]
	# Show card preview and metric preview
	var card_data = button_card_data.get(project.name)
	
	var role_key = Global.proposals[_proposal_index]["role_key"]
	var icon_info = board_icons_ref.get(role_key)
	var card_land_type = grid_scene_ref.get_land_type(icon_info["node"])
		
	if voter_key == "farm":
		if card_land_type == 3:
			$cast_vote_text/Use_Ability.disabled = true
		elif Global.used_ability["farm"] == false:
			$cast_vote_text/Use_Ability.disabled = false
			
	if card_data:
		var preview_data = _get_ability_modified_card(card_data, display_key, card_land_type)
		if proposal_detail_ref:
			proposal_detail_ref.populate(preview_data)
			proposal_detail_ref.visible = true
			#if card_land_type != 3:
				#proposal_detail_ref.landBox.modulate = Color("60606076")
			#else:
				#proposal_detail_ref.landBox.modulate = Color("ffffff")
		if metrics_table_ref:
			if voter_key == "farm" and not Global.used_ability["farm"] and $cast_vote_text/Use_Ability.button_pressed:
				# update metrics for local farmer ability
				metrics_table_ref.show_preview(preview_data, 3)
			elif using_ability["farm"] == true and selected in voted['farm']:
				metrics_table_ref.show_preview(preview_data, 3)
			else:
				metrics_table_ref.show_preview(preview_data, card_land_type)

func _get_ability_modified_card(card_data: LandOptionCardData, project: String, card_land_type: int) -> LandOptionCardData:
	var modified = card_data.duplicate()
	# local farmer ability
	if card_land_type != 3:
		print(using_ability["farm"])
		if using_ability["farm"] == false or project not in voted['farm']:
			
			proposal_detail_ref.landBox.modulate = Color("60606076")
		if voter_key == "farm" and $cast_vote_text/Use_Ability.button_pressed:
			print("here2")
			proposal_detail_ref.landBox.modulate = Color("ffffff")
		if using_ability["farm"] == true and project in voted['farm']:
			print("here1")
			proposal_detail_ref.landBox.modulate = Color("ffffff")
	# environmentalist and green economist abilities
	if using_ability["env"] == true and project in voted['env']:
		modified.env = modified.env * 2
	if using_ability["econ"] == true and project in voted['econ']:
		modified.cost = modified.cost / 2
	if voter_key == "env" and not Global.used_ability["env"] and $cast_vote_text/Use_Ability.button_pressed:
		modified.env = modified.env * 2
	if voter_key == "econ" and not Global.used_ability["econ"] and $cast_vote_text/Use_Ability.button_pressed:
		@warning_ignore("integer_division")
		modified.cost = modified.cost / 2
	return modified

func _on_ability_toggled(_toggled: bool) -> void:
	if selected == "":
		return
	# Find the card_data for the currently selected option
	var card_data: LandOptionCardData = null
	var display_key
	for btn_name in button_display_keys:
		if button_display_keys[btn_name] == selected:
			card_data = button_card_data[btn_name]
			display_key = button_display_keys[btn_name]
			break
	if card_data:
		var proposal_role = selected.split("(")[1]
		var proposal_role_label = _role_label(proposal_role)
		var icon_info = board_icons_ref.get(proposal_role_label)
		var card_land_type = grid_scene_ref.get_land_type(icon_info["node"])
		var preview_data = _get_ability_modified_card(card_data, display_key, card_land_type)
		if proposal_detail_ref and proposal_detail_ref.visible:
			proposal_detail_ref.populate(preview_data)
		if metrics_table_ref:
			if voter_key == "farm" and not Global.used_ability["farm"] and $cast_vote_text/Use_Ability.button_pressed:
				# update metrics for local farmer ability
				metrics_table_ref.show_preview(preview_data, 3)
			elif using_ability["farm"] == true and selected in voted['farm']:
				metrics_table_ref.show_preview(preview_data, 3)
			else:
				metrics_table_ref.show_preview(preview_data, card_land_type)
			

func spawn_vote_icon(double_vote: bool) -> void:
	var project_index = -1
	for i in range(button_display_keys.values().size()):
		if button_display_keys.values()[i] == selected:
			project_index = i

	var vote_icon = TextureRect.new()
	vote_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	vote_icon.size = Vector2(40, 40)

	# load texture based on who is voting
	if Global.ROLES.has(voter_key):
		vote_icon.texture = load(Global.ROLES[voter_key]["texture"])
	else:
		vote_icon.texture = load("res://assets/v1-pixel-art/player-farm.png")

	vote_icons.add_child(vote_icon)

	# Position at the option button, then offset in a 2-column grid
	var base_position = $cast_vote_text.global_position
	if project_index != -1:
		base_position = option_buttons_list[project_index].global_position
	
	var count = vote_counts_per_option.get(project_index, 0)
	vote_icon.global_position = base_position + Vector2((count % 2) * 40, (count / 2) * 40)
	vote_counts_per_option[project_index] = count + 1
	
	if double_vote == true:
		var vote_icon2 = TextureRect.new()
		vote_icon2.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		vote_icon2.size = Vector2(40, 40)
		vote_icon2.texture = vote_icon.texture
		vote_icons.add_child(vote_icon2)
		vote_icon2.global_position = vote_icon.global_position + Vector2(10, 0)#



func _on_cast_vote_pressed() -> void:
	# Clear preview
	if proposal_detail_ref:
		proposal_detail_ref.visible = false
	if metrics_table_ref:
		metrics_table_ref.clear_preview()
	if voter_key != "comm" or $cast_vote_text/Use_Ability.button_pressed != true:
		spawn_vote_icon(false)

	$cast_vote_text.visible = false

	for btn in player_buttons_ref.values():
		btn.pivot_offset = Vector2.ZERO
		btn.scale = Vector2(1.0, 1.0)

	if voter_key == "econ" and $cast_vote_text/Use_Ability.button_pressed == true:
		using_ability["econ"] = true
	if voter_key == "env" and $cast_vote_text/Use_Ability.button_pressed == true:
		using_ability["env"] = true
	# if the community leader uses their ability
	if voter_key == "comm" and $cast_vote_text/Use_Ability.button_pressed == true:
		using_ability["comm"] = true
		Global.used_ability["comm"] = true
		options[selected] += 1
		spawn_vote_icon(true)
	if voter_key == "farm" and $cast_vote_text/Use_Ability.button_pressed == true:
		using_ability["farm"] = true
	else:
		options[selected] += 1
	voted[voter_key] = selected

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
	if text_reader:
		text_reader.kill()
	text_reader = top_text.create_tween()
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
		option_button.modulate = Color(1.0, 1.0, 1.0, 0.75)

	if tie == false:
		_store_winning_card_data(winner)
		_highlight_winning_option(winner)
		var winner_text = winner.split("(")[0]
		top_text.visible_characters = 0
		top_text.text = "And the winner, with " + str(votes) + " votes, is %s." % winner_text
		text_reader.tween_property(top_text, "visible_characters", top_text.get_total_character_count(), top_text.text.length()*Global.CHAR_READ_RATE)
		summary_button.visible = true
	else:
		# Hide all glows during tie — winner will be highlighted after tiebreaker
		if _glowing_icon and is_instance_valid(_glowing_icon):
			_glowing_icon.hide_glow()
			_glowing_icon.visible = false
			_glowing_icon = null
		top_text.visible_characters = 0
		if ties.size() == 2:
			top_text.text = "It's a tie between " + ties[0] + " and " + ties[1] + "."
		elif ties.size() == 3:
			top_text.text = "It's a tie between " + ties[0] + ", " + ties[1]+ ", and " + ties[2] + "."
		elif ties.size() == 4:
			top_text.text = "It's a tie between " + ties[0] + ", " + ties[1]+ ", " + ties[2] + ", and " + ties[3] + "."
		text_reader.tween_property(top_text, "visible_characters", top_text.get_total_character_count(), top_text.text.length()*Global.CHAR_READ_RATE)
		next_button.visible = true


func _on_next_button_pressed() -> String:
	if text_reader:
		text_reader.kill()
	text_reader = top_text.create_tween()
	if ties.size() > 1:
		tiebreaker.randomize()
		var project = tiebreaker.randi_range(0, ties.size()-1)
		var winner = ties[project]
		Global.winner = winner
		_store_winning_card_data(winner)
		_highlight_winning_option(winner)
		top_text.visible_characters = 0
		top_text.text = "And the winner is %s" % winner
		text_reader.tween_property(top_text, "visible_characters", top_text.get_total_character_count(), top_text.text.length()*Global.CHAR_READ_RATE)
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

func farmer_veto() -> void:
	if text_reader:
		text_reader.kill()
	text_reader = top_text.create_tween()
	next_button.visible = false
	summary_button.visible = false
	top_text.visible_characters = 0
	top_text.text = "You tried to build on the Local Farmer's Land without their consent! Try again to vote for a project that benefits everyone!"
	text_reader.tween_property(top_text, "visible_characters", top_text.get_total_character_count(), top_text.text.length()*Global.CHAR_READ_RATE)
	revote_button.visible = true
	
func _store_winning_card_data(winner_key: String) -> void:
	if text_reader:
		text_reader.kill()
	text_reader = top_text.create_tween()
		
	for proposal in Global.proposals:
		var card_data: LandOptionCardData = proposal["card_data"]

		var role_name: String = proposal["role_name"]
		var display_key = "%s (%s)" % [card_data.name, role_name]
		if display_key == winner_key:
			# Duplicate the card so ability mutations don't corrupt the cached .tres resource
			var winning_card := card_data.duplicate()
			if using_ability["env"] == true and voted["env"] == winner_key:
				winning_card.env = winning_card.env * 2
				Global.used_ability["env"] = true
				Global.double_environment = true
			if using_ability["econ"] == true and voted["econ"] == winner_key:
				@warning_ignore("integer_division")
				winning_card.cost = winning_card.cost / 2
				Global.used_ability["econ"] = true
				Global.halve_cost = true
			if using_ability["farm"] == true and voted["farm"] == winner_key:
					Global.used_ability["farm"] = true
					Global.add_land_value = true
			# Local Farmer can't veto if they voted for the project
			var role_key = proposal["role_key"]
			var icon_info = board_icons_ref.get(role_key)
			var land_type = grid_scene_ref.get_land_type(icon_info["node"])
			if voted["farm"] != winner_key and land_type == 3:
				veto = true

			Global.winning_card_data = winning_card
			Global.winning_role_key = proposal["role_key"]
			return


func _highlight_winning_option(winner_key: String) -> void:
	# Hide all board icons so adjacent cards don't cover the winner glow
	for rk in board_icons_ref:
		var node = board_icons_ref[rk]["node"]
		if is_instance_valid(node):
			node.hide_glow()
			node.visible = false
	_glowing_icon = null
	for btn in option_buttons_list:
		if button_display_keys.get(btn.name) == winner_key:
			btn.disabled = false
			btn.mouse_filter = Control.MOUSE_FILTER_IGNORE
			# Show persistent glow on the winning board icon
			var idx = int(btn.name.split("_")[1])
			if idx < Global.proposals.size():
				var role_key = Global.proposals[idx]["role_key"]
				var icon_info = board_icons_ref.get(role_key)
				if icon_info and is_instance_valid(icon_info["node"]):
					icon_info["node"].show_glow(Color(1.0, 0.84, 0.0, 1.0), true)
					_glowing_icon = icon_info["node"]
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
	if veto == true:
		farmer_veto()
	else:
		voting_completed.emit()


func _on_revote_button_pressed() -> void:
	revote_button.visible = false
	# reset global variables
	Global.votes = 0
	Global.winning_card_data = null
	Global.winning_role_key = ""
	Global.winning_card_land = -1
	Global.veto = false
	Global.used_ability = {"comm": false, "env": false, "econ": false, "farm": false}
	
	selected = ""
	voter = ""
	voter_key = ""
	ties = []
	options = {}  # display_key -> vote count
	option_buttons_list = []  # dynamically created Button nodes
	button_display_keys = {}  # button node name -> display_key
	voted = Global.make_voted_dict()
	using_ability = {"econ": false, "env": false}
	veto = false

	
	
	for n in vote_icons.get_children():
		vote_icons.remove_child(n)
		n.queue_free()
	for n in option_buttons.get_children():
		option_buttons.remove_child(n)
		n.queue_free()
	var keep_proposal_detail_ref = proposal_detail_ref
	var keep_metrics_table_ref = metrics_table_ref
	reset()
	initialize(top_text, next_button, summary_button, grid_scene_ref, board_icons_ref, keep_metrics_table_ref, keep_proposal_detail_ref, keep_player_btns_ref)
