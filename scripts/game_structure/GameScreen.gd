extends Control

signal proposal_finalized(card_data: LandOptionCardData)

@onready var layer_highlighter = $GridAnchor/GridScene/LayerHighlighter # Land highlight reference
@onready var round_label: Label = $Background/RoundLabel # Round label reference

# goal and ability reference
@onready var goal_and_ability_panel: Panel = $Background/goal_and_ability_panel
@onready var goal_and_ability: Label = $Background/goal_and_ability_panel/goal_and_ability

# insufficient funds reference
@onready var insufficient_funds: Label = $Background/insufficient_funds

# metricbox references
@onready var metricbox: Panel = $Background/metricbox
@onready var metrics_table: Control = $Background/metricbox/MetricsTable

# timer reference
@onready var discussion_timer: Control = $DiscussionTimer

# Voting UI references
@onready var voting_ui: Control = $VotingUI
@onready var discussion_ui: Control = $Background/DiscussionUI
@onready var top_text: RichTextLabel = $Background/textbox/top_text
@onready var next_button_voting: Button = $Background/textbox/next_button
@onready var summary_button: Button = $Background/textbox/summary_button

# Proposal detail card
@onready var proposal_detail: Control = $ProposalDetailCard
@onready var select_card_panel: Panel = $Background/select_card_panel
@onready var finalize_button: Button = $Background/FinalizeButton
@onready var cancel_button: Button = $Background/CancelButton
@onready var abstain_button: Button = $Background/AbstainButton
@onready var grid_scene: Node2D = $GridAnchor/GridScene
@onready var explore_scene = $ExploreScreen

const COMPACT_WIDTH: float = 80.0
const COMPACT_HEIGHT: float = 220.0

# scrolling text reference
@onready var text_reader = top_text.create_tween()

# Cardbox nodes
@onready var cardbox = get_node("cardbox")
@onready var cardbox_players = get_node("cardbox/players")
@onready var cardbox_player1 = get_node("cardbox/players/Player1")
@onready var cardbox_player2 = get_node("cardbox/players/Player2")
@onready var cardbox_player3 = get_node("cardbox/players/Player3")
@onready var cardbox_player4 = get_node("cardbox/players/Player4")
@onready var gameboardBox = get_node("GridAnchor")
@onready var extendedCardbox = get_node("extendedCardbox")
@onready var extendedCardboxTab = get_node("extendedCardbox/extendedTab/extendedCardBoxTab")

# Hide non-proposal elements
var cardbox_shown = false
var voting_active = false
var discussion_active: bool = false
var extended_cardbox_shown = false

# Proposal phase state
var active_proposal = false
var current_board_icon: Node2D = null
var current_card_data: LandOptionCardData = null
var proposal_phase_active: bool = false
var tutorial: bool = false
var proposal_board_icons: Dictionary = {}  # role_key -> { "node": Node2D, "local_pos": Vector2 }

# Card resources
var card_resources: Array = [
	preload("res://assets/cards/option_cards/data/Agroecology.tres"),
	preload("res://assets/cards/option_cards/data/FloodplainRestoration.tres"),
	preload("res://assets/cards/option_cards/data/GreenAreasParks.tres"),
	preload("res://assets/cards/option_cards/data/Rangeland.tres"),
	preload("res://assets/cards/option_cards/data/SolarPanelsEnergyStorage.tres"),
	preload("res://assets/cards/option_cards/data/StormwaterBasin.tres"),
	preload("res://assets/cards/option_cards/data/WaterTreatmentFacility.tres"),
	preload("res://assets/cards/option_cards/data/WetlandRestoration.tres"),
]


func _ready() -> void:
	# scrolling text
	var objective_text = $ObjectiveBox/MarginContainer/Objective
	var objective_reader = objective_text.create_tween()
	objective_reader.tween_property(objective_text, "visible_characters", objective_text.get_total_character_count(), objective_text.text.length()*Global.CHAR_READ_RATE)
	
	# Hide objective
	$ObjectiveBox.visible = false
		
	# Hide timer initially
	discussion_timer.visible = false

	# Connect discussion_ended signal
	discussion_ui.discussion_ended.connect(_on_discussion_ended)

	# Connect voting completed signal
	voting_ui.voting_completed.connect(_on_voting_completed)

	# Hide proposal detail initially
	proposal_detail.visible = false
	select_card_panel.visible = true

	# Connect Finalize/Cancel buttons
	finalize_button.pressed.connect(_on_finalize_pressed)
	cancel_button.pressed.connect(_on_cancel_pressed)
	abstain_button.pressed.connect(_on_abstain_pressed)
	
	# populate minicardbox and extended cardbox
	populate_mini_cardbox()
	populate_extended_cardbox()
	
	# Set player icons
	# Can't directly reference dictionary with non-const player name variable 
	var players = [Global.player1, Global.player2, Global.player3, Global.player4]
	var icons = [cardbox_player1, cardbox_player2, cardbox_player3, cardbox_player4]
	
	# Check player name and assign icon + name accordingly
	for p in range(len(players)):
		var role_key = players[p]
		if Global.ROLES.has(role_key):
			icons[p].icon = load(Global.ROLES[role_key]["texture"])
			icons[p].name = role_key
		else:
			icons[p].icon = preload("res://assets/v1-pixel-art/player-unknown.png")
			icons[p].name = "player unknown"
		
	# connect signal for current position
	grid_scene.card_drag_controller.current_land_type.connect(_on_position_changed)
	
	# Hide Tutorial
	$Tut01.visible = false
	$Tut02.visible = false
	$Tut03.visible = false
	$Background/Tut04.visible = false
	$Tut05.visible = false

func populate_mini_cardbox() -> void:
	# Get card nodes + scene
	var card_container = $cardbox/MarginContainer/ScrollContainer/HBoxContainer
	var mini_project_card_scene = preload("res://scenes/cards/MiniProjectCard.tscn")
	
	# populate cardbox with all projects
	for i in range(card_resources.size()):
		# instantiate new miniprojectcard scene in the cardbox
		var mini_project_card = mini_project_card_scene.instantiate()
		card_container.add_child(mini_project_card)
		# Populate the MiniProjectCard display
		var card_data: LandOptionCardData = card_resources[i]
		#var name_label = mini_project_card.get_node("cardBase/projectName")
		var cost_label = mini_project_card.get_node("cardBase/MarginContainer/VBoxContainer/costCircle/cost")
		var picture_rect = mini_project_card.get_node("cardBase/pictureBox/TextureRect")
		mini_project_card.populate(card_data)
		highlight_image(picture_rect)
		# Make child controls pass mouse events through to the Button
		_set_mouse_passthrough(mini_project_card)
		# Connect the MiniProjectCard button press (MiniProjectCard root is a Button)
		mini_project_card.pressed.connect(_on_mini_card_pressed.bind(i))
		
		var card_base = mini_project_card.get_node("cardBase")
		var cost_circle = card_base.get_node("MarginContainer/VBoxContainer/costCircle")
		
		# disable and color card out if it is not affordable
		if card_data.cost > Global.fund:
			mini_project_card.disabled = true
			update_card_affordability(card_base, Color(0.6, 0.6, 0.6))
			update_card_affordability(cost_circle, Color(1, 0.2, 0.2))
			cost_label.add_theme_color_override("font_color", Color(1, 0.2, 0.2))
			
# Populate ProjectCards in ExtendedCardbox from card_resources
func populate_extended_cardbox() -> void:
	var extended_card_container = $extendedCardbox/MarginContainer/ScrollContainer/GridContainer
	var extended_cards = extended_card_container.get_children()
	for i in range(extended_cards.size()):
		if i < card_resources.size():
			var card = extended_cards[i]
			var card_data: LandOptionCardData = card_resources[i]
			card.populate(card_data)
	
			# Make child controls pass mouse events through to the Button
			_set_mouse_passthrough(card)
			# Connect the MiniProjectCard button press (MiniProjectCard root is a Button)
			card.pressed.connect(_on_extended_card_pressed.bind(i))
			
			var card_base = card.get_node("cardBase")
			var cost_circle = card_base.get_node("MarginContainer/VBoxContainer/CostAndLink/costCircle")
			var cost_label = cost_circle.get_node("costLabel")
			# disable and color card out if it is not affordable
			if card_data.cost > Global.fund:
				card.disabled = true
				update_card_affordability(card_base, Color(0.6, 0.6, 0.6))
				update_card_affordability(cost_circle, Color(0.7, 0.2, 0.1))
				cost_label.add_theme_color_override("font_color", Color(0.7, 0.2, 0.1))
				
	# Do the same for tutorial card
	var extended_card_tut = $extendedCardbox/Tutorial/MarginContainer2/ScrollContainer/ProjectCardScene
	var card_data: LandOptionCardData = card_resources[5]
	extended_card_tut.populate(card_data)
	
	# Make child controls pass mouse events through to the Button
	_set_mouse_passthrough(extended_card_tut)
	# Connect the MiniProjectCard button press (MiniProjectCard root is a Button)
	extended_card_tut.pressed.connect(_on_extended_card_pressed.bind(5))
			
	var card_base = extended_card_tut.get_node("cardBase")
	var cost_circle = card_base.get_node("MarginContainer/VBoxContainer/CostAndLink/costCircle")
	var cost_label = cost_circle.get_node("costLabel")

func _set_mouse_passthrough(node: Control) -> void:
	for child in node.get_children():
		if child is Control:
			child.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_set_mouse_passthrough(child)

# draw a brown border around input image
func highlight_image(img: TextureRect) -> void:
	img.queue_redraw()
	img.draw.connect(func():
		var rect = Rect2(Vector2.ZERO, img.size)
		img.draw_rect(rect, "#810E0E", false, 3))

func update_card_affordability(card, color):
	if card:
		card.modulate = color

# --- Proposal Phase ---


var abstained = true

func start_proposal_phase(player_name: String = "", player_index: int = 0) -> void:
	explore_scene.set_explore_active(true)
	# reset tween
	if text_reader:
		text_reader.kill()
		text_reader = top_text.create_tween()
	var round_mgr = get_node("../RoundManager")
	round_label.text = "Round %d of 4" % round_mgr.round_number
	
	## Set tutorial
	if round_mgr.round_number == 1 and round_mgr.current_player_index == 0:
		tutorial = true # show tutorial at first turn 
	
	# Show proposal nodes
	active_proposal = false
	proposal_phase_active = true
	abstain_button.visible = true
	next_button_voting.visible = false
	
	## Tutorial text and disabled buttons
	if tutorial:
		abstain_button.visible = false # do not allow abstaining on first turn
		$Tut01.visible = true
		explore_scene.set_explore_active(false)
		layer_highlighter.set_hover_enabled(false)
		$cardbox/Tutorial.visible = true
	
	# Update text box with player's turn
	var display_name = Global.role_name(player_name) if Global.ROLES.has(player_name) else player_name
	if display_name != "":
		top_text.visible_characters=0
		top_text.text = "[color=%s]%s[/color], select your proposal and drag it to your proposed location. You may also abstain from proposing." % [Global.role_color(player_name), display_name]
		text_reader.tween_property(top_text, "visible_characters", top_text.get_total_character_count(), top_text.text.length()*Global.CHAR_READ_RATE)
	else:
		top_text.text = "Select your proposal. You may also abstain from proposing."
		text_reader.tween_property(top_text, "visible_characters", top_text.get_total_character_count(), top_text.text.length()*Global.CHAR_READ_RATE)
	top_text.visible = true
	# Highlight the current player's icon
	_highlight_player_icon(player_index)

# Display goal and ability for current player
	if Global.ROLES.has(player_name):
		var role_data = Global.ROLES[player_name]
		goal_and_ability.text = "Goal: %s to %d\n\nAbility: %s" % [_goal_label(player_name), role_data["goal_value"], role_data["ability"]]
		goal_and_ability.set("theme_override_colors/font_color", Color(role_data["goal_color"]))
	else:
		goal_and_ability.text = "ERROR: player unknown"
		
	
	# Reset extended cardbox from previous turn
	if extended_cardbox_shown:
		extendedCardbox.position = Vector2(0, 800)
		extended_cardbox_shown = false
		cardbox_shown = false  # mini was off-screen when extended was open

	# Open cardbox if not already shown
	if not cardbox_shown:
		toggle_cardbox()

func _on_extended_card_pressed(card_index: int) -> void:	
	var round_mgr = get_node("../RoundManager")
	
	if not proposal_phase_active or active_proposal:
		return # only allow during proposal phase
		
	active_proposal = true	
	var card_data: LandOptionCardData = card_resources[card_index]
	# Populate and show proposal detail card
	proposal_detail.populate(card_data)
	proposal_detail.visible = true
	select_card_panel.visible = false
	metrics_table.show_preview(card_data, 3)
	finalize_button.visible = true
	finalize_button.disabled = false
	cancel_button.visible = true
	abstain_button.visible = false
	
	# Spawn BoardIcon on the grid at a center position
	var center_pos = grid_scene.global_position
	var river_required = card_data.name == "Wetland Restoration" || card_data.name == "Floodplain Restoration"
	grid_scene.spawn_card(center_pos, card_data.image, card_data.grid_size, river_required)
	
	if tutorial:
		# Only show one card, and no game board or buttons
		layer_highlighter.set_hover_enabled(false)
		$GridAnchor.visible = false
		$Background/FinalizeButton.visible = false
		$Background/CancelButton.visible = false
	
	# Store reference to the last spawned card
	var cards = grid_scene.get_node("CardContainer").get_children()
	if cards.size() > 0:
		current_board_icon = cards[-1]
		current_card_data = card_data
		current_board_icon.show_glow()
	# Close cardbox carousel
	cardbox_extended_to_closed()
	if tutorial:
		current_board_icon.locked = true
	
	var invalid_card = card_data.cost > Global.fund
	if invalid_card:
		insufficient_funds.text = "Insufficient funds to build " + card_data.name
	
	goal_and_ability_panel.visible = !invalid_card
	finalize_button.disabled = invalid_card
	insufficient_funds.visible = invalid_card
	
	if tutorial:
		# Show tutorial text
		$Tut02.visible = true
		$Tut02/Panel1.visible = true
		$ProposalDetailCard/Tutorial.visible = true
		$ProposalDetailCard/Tutorial.disabled = true
		layer_highlighter.set_hover_enabled(false)
		$extendedCardbox/Tutorial.visible = false

func _on_mini_card_pressed(card_index: int) -> void:
	if not proposal_phase_active or active_proposal:
		return
	
	active_proposal = true
	var card_data: LandOptionCardData = card_resources[card_index]
	# Populate and show proposal detail card
	proposal_detail.populate(card_data)
	proposal_detail.visible = true
	select_card_panel.visible = false
	metrics_table.show_preview(card_data, 3)
	finalize_button.visible = true
	cancel_button.visible = true
	abstain_button.visible = false
	
		
	# Spawn BoardIcon on the grid at a center position
	var center_pos = grid_scene.global_position
	var river_required = card_data.name == "Wetland Restoration" || card_data.name == "Floodplain Restoration"
	grid_scene.spawn_card(center_pos, card_data.image, card_data.grid_size, river_required)
	
	# Store reference to the last spawned card
	var cards = grid_scene.get_node("CardContainer").get_children()
	if cards.size() > 0:
		current_board_icon = cards[-1]
		current_card_data = card_data
		current_board_icon.show_glow()
	# Close cardbox carousel
	if cardbox_shown:
		toggle_cardbox()
	
	var invalid_card = card_data.cost > Global.fund
	if invalid_card:
		insufficient_funds.text = "Insufficient funds to build " + card_data.name
	
	goal_and_ability_panel.visible = !invalid_card
	finalize_button.disabled = invalid_card
	insufficient_funds.visible = invalid_card
	


func _on_finalize_pressed() -> void:	
	if discussion_active:
		discussion_ui.on_finalize_pressed()
		return
	# Block finalization if the card is not on a valid grid placement
	if current_board_icon and not grid_scene.is_card_placement_valid(current_board_icon):
		return
	
	var card_data = proposal_detail.current_card_data
	# Store the board icon reference for this player's proposal
	var turn_mgr = get_node("../RoundManager/TurnManager")
	var role_key = turn_mgr.current_player
	proposal_board_icons[role_key] = {
		"node": current_board_icon,
		"local_pos": grid_scene.to_local(current_board_icon.global_position),
	}
	# Reset player icon highlights
	_reset_player_icons()
	active_proposal = false
	proposal_detail.visible = false
	select_card_panel.visible = true
	finalize_button.visible = false
	cancel_button.visible = false
	abstain_button.visible = true
	current_board_icon.hide_glow()
	current_board_icon.locked = true
	current_board_icon = null
	current_card_data = null
	proposal_phase_active = false
	top_text.visible = false
	goal_and_ability_panel.visible = false
	metrics_table.clear_preview()
	proposal_finalized.emit(card_data)


func _on_cancel_pressed() -> void:
	$Background/Tut04.visible = false # hide tutorial text
	if tutorial:
		# show next tutorial text and end tutorial
		layer_highlighter.set_hover_enabled(false)
		$Tut05.visible = true
		tutorial = false
	
	if discussion_active:
		discussion_ui.on_cancel_pressed()
		return
	metrics_table.clear_preview()
	active_proposal = false
	proposal_detail.visible = false
	select_card_panel.visible = true
	finalize_button.visible = false
	cancel_button.visible = false
	abstain_button.visible = true
	goal_and_ability_panel.visible = false
	insufficient_funds.visible = false
	# Remove the board icon from the grid
	if current_board_icon:
		grid_scene.remove_last_card()
		current_board_icon = null
		current_card_data = null
	# only toggle cardbox if we canceled via button, not tab
	if not extended_cardbox_shown:
		toggle_cardbox()
	
	if text_reader:
		text_reader.kill()
		text_reader = top_text.create_tween()
	top_text.visible_characters = 0
	var turn_mgr = get_node("../RoundManager/TurnManager")
	var player_name = turn_mgr.current_player
	var display_name = Global.role_name(player_name) if Global.ROLES.has(player_name) else player_name
	top_text.text = "[color=%s]%s[/color], select your proposal and drag it to your proposed location. You may also abstain from proposing." % [Global.role_color(player_name), display_name]
	text_reader.tween_property(top_text, "visible_characters", top_text.get_total_character_count(), top_text.text.length()*Global.CHAR_READ_RATE)
	
func _on_abstain_pressed() -> void:
	var turn_mgr = get_node("../RoundManager/TurnManager")
	var role_key = turn_mgr.current_player
	
	## If there are no proposals (everybody else abstained) and we are at the last player, you cannot abstain.
	if not Global.proposals and role_key == Global.player4:
		return
		
	# Reset proposal phase UI
	_reset_player_icons()
	proposal_detail.visible = false
	select_card_panel.visible = true
	finalize_button.visible = false
	cancel_button.visible = false
	abstain_button.visible = false
	current_board_icon = null
	current_card_data = null
	proposal_phase_active = false
	top_text.visible = false
	
	# Advance to next turn (TurnManager's turn-ID guard handles the stale one-shot)
	var round_mgr = get_node("../RoundManager")
	round_mgr.turn_finished()

# --- Player Icon Highlighting ---

func _highlight_player_icon(active_index: int) -> void:
	# Wait one frame so Godot's layout pass has computed icon sizes
	await get_tree().process_frame
	var icons = cardbox_players.get_children()
	for i in range(icons.size()):
		if i == active_index:
			# Pivot at bottom-center so the icon grows upward
			icons[i].pivot_offset = Vector2(icons[i].size.x / 2.0, icons[i].size.y)
			icons[i].scale = Vector2(1.3, 1.3)
		else:
			icons[i].pivot_offset = Vector2.ZERO
			icons[i].scale = Vector2(1.0, 1.0)


func _reset_player_icons() -> void:
	for icon in cardbox_players.get_children():
		icon.pivot_offset = Vector2.ZERO
		icon.scale = Vector2(1.0, 1.0)


# --- Deliberation Phase ---

func start_deliberation() -> void:
	abstain_button.visible = false
	# Snap cardbox closed so preview buttons align with board icons
	if cardbox_shown:
		cardbox.position = Vector2(0, 705)
		gameboardBox.scale = Vector2(0.7, 0.7)
		gameboardBox.position = Vector2(640, 415)
		cardbox_shown = false
	discussion_active = true
	select_card_panel.visible = false
	discussion_ui.initialize(top_text, proposal_detail, metrics_table, grid_scene,
		proposal_board_icons, finalize_button, cancel_button, discussion_timer)
	discussion_ui.start()


func _on_discussion_ended() -> void:
	explore_scene.set_explore_active(false)
	discussion_active = false
	discussion_ui.reset()
	voting_active = true

	var tween = create_tween()
	tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN_OUT)

	# If cardbox is shown, slide it down offscreen
	if cardbox_shown:
		toggle_cardbox()

	# Fade out discussion timer
	tween.parallel().tween_property(discussion_timer, "modulate:a", 0.0, 0.5)

	# After fade out: hide timer, set up voting UI (keep board icons visible underneath)
	tween.tween_callback(func():
		discussion_timer.visible = false
		discussion_timer.modulate.a = 1.0
		# Initialize voting UI with shared textbox nodes
		voting_ui.reset()
		voting_ui.initialize(top_text, next_button_voting, summary_button, grid_scene, proposal_board_icons, metrics_table, proposal_detail, cardbox_players.get_children())
		voting_ui.visible = true
		voting_ui.modulate.a = 0.0
	)

	# Fade/slide voting UI in
	tween.tween_property(voting_ui, "modulate:a", 1.0, 0.5)

	# After voting UI is fully visible, hide the proposal board icons underneath
	tween.tween_callback(func():
		for role_key in proposal_board_icons:
			var node = proposal_board_icons[role_key]["node"]
			if is_instance_valid(node):
				node.visible = false
	)


func _on_voting_completed() -> void:
	var winning_role_key := Global.winning_role_key
	
	# Store winner's grid position for persistence
	# print(proposal_board_icons)
	var winning_node
	if proposal_board_icons.has(winning_role_key):
		var info = proposal_board_icons[winning_role_key]
		winning_node = info["node"]
		
		Global.placed_cards.append({
			"card_data": Global.winning_card_data,
			"local_position": info["local_pos"],
		})
		

	# Remove losing cards from grid
	for role_key in proposal_board_icons:
		if role_key != winning_role_key:
			var node = proposal_board_icons[role_key]["node"]
			if is_instance_valid(node):
				node.queue_free()

	proposal_board_icons = {}
	# check if need to negotiate with Big Farm Co
	var land_type = grid_scene.get_land_type(winning_node)
	Global.winning_card_land = land_type
	if land_type == 2:
		get_tree().change_scene_to_file("res://scenes/voting/RollToNegotiate.tscn")
	else:
		get_tree().change_scene_to_file("res://scenes/voting/Won.tscn")

# tweening to hide/show cardbox scroll
func toggle_cardbox() -> void:
	if voting_active or discussion_active:
			return
		
	if cardbox_shown == false: # show card panel
		var cardbox_tween = create_tween()
		var game_pos_tween = create_tween()
		var game_size_tween = create_tween()
		cardbox_tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN_OUT)
		game_pos_tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN_OUT)
		game_size_tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN_OUT)
		cardbox_tween.tween_property(cardbox, "position", Vector2(0, 548.0), 0.5)
		game_pos_tween.tween_property(gameboardBox, "scale", Vector2(0.5,0.5), 0.5)
		game_size_tween.tween_property(gameboardBox, "position", Vector2(640,330), 0.5)
		cardbox_shown = true
	else: # hide card panel
		var cardbox_tween = create_tween()
		var game_pos_tween = create_tween()
		var game_size_tween = create_tween()
		cardbox_tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN_OUT)
		game_pos_tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN_OUT)
		game_size_tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN_OUT)
		cardbox_tween.tween_property(cardbox, "position", Vector2(0, 705), 0.5)
		game_pos_tween.tween_property(gameboardBox, "scale", Vector2(0.7,0.7), 0.5)
		game_size_tween.tween_property(gameboardBox, "position", Vector2(640,415), 0.5)
		cardbox_shown = false

# tweening to hide/show cardbox scroll
# hide normal cardbox and show extended carbox display
func _on_card_box_tab_pressed() -> void:
	# Extended card pressed, first tutorial text box is closed
	$Tut01.visible = false
	layer_highlighter.set_hover_enabled(false)
	$cardbox/Tutorial.visible = false
	
	# Show one card if tutorial
	if tutorial:
		$extendedCardbox/Tutorial.visible = true
	
	# only allow extending cardbox when minicardbox is shown
	if voting_active or discussion_active:
		return
	extended_cardbox_shown = true
	cardbox_shown = false  # mini is being hidden
	# hide mini cardbox
	var cardbox_tween = create_tween()
	cardbox_tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN_OUT)
	cardbox_tween.tween_property(cardbox, "position", Vector2(0, 800), 0.5)
	# show extended cardbox
	var extended_cardbox_tween = create_tween()
	extended_cardbox_tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN_OUT)
	extended_cardbox_tween.tween_property(extendedCardbox, "position", Vector2(0, 130), 0.8)
	
	# Remove current board icon from grid
	if current_board_icon:
		_on_cancel_pressed()

func _on_extended_card_box_tab_pressed() -> void:
	# close extended cardbox
	extended_cardbox_shown = false
	var extended_cardbox_tween = create_tween()
	extended_cardbox_tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN_OUT)
	extended_cardbox_tween.tween_property(extendedCardbox, "position", Vector2(0, 800), 0.8)
	await get_tree().create_timer(0.3).timeout
	# open mini cardbox
	var cardbox_tween = create_tween()
	cardbox_tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN_OUT)
	cardbox_tween.tween_property(cardbox, "position", Vector2(0, 548), 0.5)
	
	# fix gameboard tween
	var game_pos_tween = create_tween()
	var game_size_tween = create_tween()
	game_pos_tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN_OUT)
	game_size_tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN_OUT)
	game_pos_tween.tween_property(gameboardBox, "scale", Vector2(0.5,0.5), 0.5)
	game_size_tween.tween_property(gameboardBox, "position", Vector2(640,330), 0.5)
	cardbox_shown = true 

func cardbox_extended_to_closed() -> void:
	# close extended cardbox
	var extended_cardbox_tween = create_tween()
	extended_cardbox_tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN_OUT)
	extended_cardbox_tween.tween_property(extendedCardbox, "position", Vector2(0, 800), 0.8)
	await get_tree().create_timer(0.3).timeout
	
	# show closed mini cardbox
	var cardbox_tween = create_tween()
	var game_pos_tween = create_tween()
	var game_size_tween = create_tween()
	cardbox_tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN_OUT)
	game_pos_tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN_OUT)
	game_size_tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN_OUT)
	cardbox_tween.tween_property(cardbox, "position", Vector2(0, 705), 0.5)
	game_pos_tween.tween_property(gameboardBox, "scale", Vector2(0.7,0.7), 0.5)
	game_size_tween.tween_property(gameboardBox, "position", Vector2(640,415), 0.5)
	cardbox_shown = false
	if not tutorial:
		layer_highlighter.set_hover_enabled(true)
	
	extended_cardbox_shown = false

func _on_position_changed(land_type: int) -> void:
	$Tut03.visible = false # hide tutorial text
	if tutorial:
		# Show tutorial text and only show cancel button
		layer_highlighter.set_hover_enabled(true)
		$Background/Tut04.visible = true
		$Background/FinalizeButton.visible = false
		$Background/goal_and_ability_panel.visible = false
	
	# reset tween
	if text_reader:
		text_reader.kill()
		text_reader = top_text.create_tween()
	top_text.visible_characters = 0
	if land_type == 2:
		top_text.text = "Currently placed on [color=%s]Big Ag & Co. Land[/color], which would remove current per-round effects of -1 to community well-being, environment, and economy." % [Global.role_color("comm")]
	elif land_type == 3:
		top_text.text = "Currently placed on [color=%s]Local Farmland[/color], which would remove per-round effects of -1 to environment and +1 to community well-being and land value." % [Global.role_color("farm")]
	elif land_type == 4:
		top_text.text ="Currently placed on [color=%s]Abandoned Land[/color]. This land has no per-round effects."  % [Global.role_color("econ")]
	text_reader.tween_property(top_text, "visible_characters", top_text.get_total_character_count(), top_text.text.length()*Global.CHAR_READ_RATE)
	
	# update land value during discussion
	if discussion_active == true:
		var discussion_card_data = discussion_ui._editing_card_data
		if discussion_card_data != null:
			if land_type != 3:
				discussion_ui.proposal_detail.landBox.modulate = Color("60606076")
			else:
				discussion_ui.proposal_detail.landBox.modulate = Color("ffffff")
		
	# update land value during proposal
	if current_card_data != null:
		if land_type != 3:
			proposal_detail.landBox.modulate = Color("60606076")
		else:
			proposal_detail.landBox.modulate = Color("ffffff")
		# Populate and show proposal detail card
		proposal_detail.populate(current_card_data)
		
		metrics_table.show_preview(current_card_data, land_type)

func _goal_label(key: String) -> String:
	match key:
		"comm": return "Community Wellbeing"
		"env": return "Environment"
		"econ": return "Economy"
		"farm": return "Land Value"
	return ""

func _on_start():
	layer_highlighter.set_hover_enabled(false)
	$ObjectiveBox.visible = false
	
## TUTORIAL 2 PAGINATED TEXT
func _on_next1_pressed() -> void:
	layer_highlighter.set_hover_enabled(false)
	$Tut02/Panel1.visible = false
	$Tut02/Panel2.visible = true

func _on_back2_pressed() -> void:
	layer_highlighter.set_hover_enabled(false)
	$Tut02/Panel1.visible = true
	$Tut02/Panel2.visible = false

func _on_next2_pressed() -> void:
	layer_highlighter.set_hover_enabled(false)
	$Tut02/Panel2.visible = false
	$Tut02/Panel3.visible = true

func _on_back3_pressed() -> void:
	layer_highlighter.set_hover_enabled(false)
	$Tut02/Panel2.visible = true
	$Tut02/Panel3.visible = false

func _on_next3_pressed() -> void:
	layer_highlighter.set_hover_enabled(false)
	$Tut02/Panel3.visible = false
	$Tut02/Panel4.visible = true

func _on_back4_pressed() -> void:
	layer_highlighter.set_hover_enabled(false)
	$Tut02/Panel3.visible = true
	$Tut02/Panel4.visible = false

func _on_next4_pressed() -> void:
	layer_highlighter.set_hover_enabled(false)
	$Tut02/Panel4.visible = false
	$Tut02/Panel5.visible = true

func _on_back5_pressed() -> void:
	layer_highlighter.set_hover_enabled(false)
	$Tut02/Panel4.visible = true
	$Tut02/Panel5.visible = false

func _on_next5_pressed() -> void:
	layer_highlighter.set_hover_enabled(false)
	$Tut02/Panel5.visible = false
	$Tut02/Panel6.visible = true

func _on_back6_pressed() -> void:
	layer_highlighter.set_hover_enabled(false)
	$Tut02/Panel5.visible = true
	$Tut02/Panel6.visible = false

func _on_next6_pressed() -> void:
	layer_highlighter.set_hover_enabled(false)
	$Tut02/Panel6.visible = false
	$Tut02/Panel7.visible = true

func _on_back7_pressed() -> void:
	layer_highlighter.set_hover_enabled(false)
	$Tut02/Panel6.visible = true
	$Tut02/Panel7.visible = false
	
func _on_next7_pressed() -> void:
	layer_highlighter.set_hover_enabled(false)
	$ProposalDetailCard/Tutorial.disabled = false
	$Tut02/Panel7.visible = false
	$Tut02/Panel8.visible = true

func _on_back8_pressed() -> void:
	$ProposalDetailCard/Tutorial.disabled = true
	$Tut02/Panel7.visible = true
	$Tut02/Panel8.visible = false

func _on_next8_pressed() -> void:
	var card = get_node("ProposalDetailCard")
	card.flip_card()
	$ProposalDetailCard/Tutorial.disabled = true
	$Tut02/Panel8.visible = false
	$Tut02/Panel9.visible = true
	
func _on_back9_pressed() -> void:
	var card = get_node("ProposalDetailCard")
	card.flip_card()
	$ProposalDetailCard/Tutorial.disabled = false
	$Tut02/Panel8.visible = true
	$Tut02/Panel9.visible = false

func _on_next9_pressed() -> void:
	$Tut02/Panel9.visible = false
	$Tut02/Panel10.visible = true

func _on_back10_pressed() -> void:
	$Tut02/Panel9.visible = true
	$Tut02/Panel10.visible = false
	
func _on_next10_pressed() -> void:
	# move on to tutorial 3 text
	$ProposalDetailCard/Tutorial.visible = false
	$Tut02.visible = false
	$GridAnchor.visible = true
	$Background/FinalizeButton.visible = true
	$Background/CancelButton.visible = true
	$Tut03.visible = true
	current_board_icon.locked = false

func _on_close_pressed() -> void:
	# end tutorial
	AudioManager.play_music(AudioManager.PROPOSAL_MUSIC)
	layer_highlighter.set_hover_enabled(true)
	explore_scene.set_explore_active(true)
	$How.visible = false
	$Tut05.visible = false

func _on_help_button_pressed() -> void:
	# Show How to
	layer_highlighter.set_hover_enabled(false)
	$How.visible = true
	$Tut05.visible = false

func _on_skip_pressed() -> void:
	# Skip the tutorial!
	tutorial = false
	$Tut01.visible = false
	$Tut02.visible = false
	$Tut03.visible = false
	$Background/Tut04.visible = false
	$Tut05.visible = false
	$cardbox/Tutorial.visible = false
	$extendedCardbox/Tutorial.visible = false
	$ProposalDetailCard/Tutorial.visible = false
	AudioManager.play_music(AudioManager.PROPOSAL_MUSIC)

@onready var musicToggle = $SoundPopup/Panel/MarginContainer/VBoxContainer/Music/Button
@onready var musicToggleChecked = $SoundPopup/Panel/MarginContainer/VBoxContainer/Music/Button/Base/MarginContainer/Checked

func _on_music_toggle_pressed() -> void:
	if musicToggle.button_pressed == true:
		musicToggleChecked.visible = true
	else:
		musicToggleChecked.visible = false
	

@onready var soundToggle = $SoundPopup/Panel/MarginContainer/VBoxContainer/Sound/Button
@onready var soundToggleChecked = $SoundPopup/Panel/MarginContainer/VBoxContainer/Sound/Button/Base/MarginContainer/Checked

func _on_sound_toggle_pressed() -> void:
	if soundToggle.button_pressed == true:
		soundToggleChecked.visible = true
	else:
		soundToggleChecked.visible = false

@onready var voiceoverToggle = $SoundPopup/Panel/MarginContainer/VBoxContainer/Voiceover/Button
@onready var voiceoverToggleChecked = $SoundPopup/Panel/MarginContainer/VBoxContainer/Voiceover/Button/Base/MarginContainer/Checked

func _on_voiceover_toggle_pressed() -> void:
	if voiceoverToggle.button_pressed == true:
		voiceoverToggleChecked.visible = true
	else:
		voiceoverToggleChecked.visible = false

@onready var soundPopup = $SoundPopup

func _on_settings_button_pressed() -> void:
	soundPopup.visible = true
	# bounching animation
	soundPopup.pivot_offset = soundPopup.size / 2
	soundPopup.scale = Vector2(0.5, 0.5) # start smaller
	var tween = create_tween()
	tween.tween_property(soundPopup, "scale", Vector2(1, 1), 0.3)\
		.set_trans(Tween.TRANS_BACK)\
		.set_ease(Tween.EASE_OUT)

func _on_sound_exit_pressed() -> void:
	#soundPopup.visible = false
	# bouncing animation
	var tween = create_tween()
	tween.tween_property(soundPopup, "scale", Vector2(0.5, 0.5), 0.3)\
		.set_trans(Tween.TRANS_BACK)\
		.set_ease(Tween.EASE_IN)
	# hide popup after animation
	tween.tween_callback(func():
		soundPopup.visible = false
		soundPopup.scale = Vector2(1, 1) # reset for next open
	)

@onready var homePopup = $HomePopup
func _on_home_button_pressed() -> void:
	# show popup
	homePopup.visible = true
	# bouncing animation
	homePopup.pivot_offset = homePopup.size / 2
	homePopup.scale = Vector2(0.5, 0.5) # start smaller
	var tween = create_tween()
	tween.tween_property(homePopup, "scale", Vector2(1, 1), 0.3)\
		.set_trans(Tween.TRANS_BACK)\
		.set_ease(Tween.EASE_OUT)
func _on_home_cancel_pressed() -> void:
	# bouncing animation
	var tween = create_tween()
	tween.tween_property(homePopup, "scale", Vector2(0.5, 0.5), 0.3)\
		.set_trans(Tween.TRANS_BACK)\
		.set_ease(Tween.EASE_IN)
	# hide popup after animation
	tween.tween_callback(func():
		homePopup.visible = false
		homePopup.scale = Vector2(1, 1) # reset for next open
	)


func _on_go_home_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/game_structure/MainMenu.tscn")
	# TODO reset game globals
