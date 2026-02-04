extends Control

signal voting_completed

@onready var players = $player_box.get_children()
@onready var option_buttons_list = $option_buttons.get_children()

# Injected references to shared textbox nodes (set via initialize())
var top_text: Label
var next_button: Button
var summary_button: Button

# global variables
var tiebreaker = RandomNumberGenerator.new()
var selected = ""
var voter = ""
var ties = []

var options = {'Basin' : 0, 'Facility': 0, 'Rangeland': 0, 'Wetland': 0}
var voted = {"Community Leader": false, "Environmentalist": false, "Green Economist": false, "Local Farmer": false}

func _ready() -> void:
	# bind buttons to roles
	for player in players:
		player.pressed.connect(choose_player.bind(player))
	# bind buttons to projects
	for option_button in option_buttons_list:
		option_button.focus_mode = 0
		option_button.pressed.connect(choose_option.bind(option_button))
	# Connect cast vote button
	$cast_vote_text/Cast_Vote.pressed.connect(_on_cast_vote_pressed)

func initialize(p_top_text: Label, p_next_button: Button, p_summary_button: Button) -> void:
	top_text = p_top_text
	next_button = p_next_button
	summary_button = p_summary_button
	# Connect shared button signals
	next_button.pressed.connect(_on_next_button_pressed)
	summary_button.pressed.connect(_on_summary_button_pressed)
	_available_players()

func reset() -> void:
	selected = ""
	voter = ""
	ties = []
	options = {'Basin' : 0, 'Facility': 0, 'Rangeland': 0, 'Wetland': 0}
	voted = {"Community Leader": false, "Environmentalist": false, "Green Economist": false, "Local Farmer": false}
	# Disconnect shared button signals if connected
	if next_button and next_button.pressed.is_connected(_on_next_button_pressed):
		next_button.pressed.disconnect(_on_next_button_pressed)
	if summary_button and summary_button.pressed.is_connected(_on_summary_button_pressed):
		summary_button.pressed.disconnect(_on_summary_button_pressed)

func _available_players() -> void:
	top_text.text = "Click on a player to cast their vote."
	top_text.visible = true
	$cast_vote_text.visible = false
	next_button.visible = false
	summary_button.visible = false
	if voted["Community Leader"] == true:
		$player_box/Comm.disabled = true
	else:
		$player_box/Comm.disabled = false
	if voted["Environmentalist"] == true:
		$player_box/Envi.disabled = true
	else:
		$player_box/Envi.disabled = false
	if voted["Green Economist"] == true:
		$player_box/Econ.disabled = true
	else:
		$player_box/Econ.disabled = false
	if voted["Local Farmer"] == true:
		$player_box/Farm.disabled = true
	else:
		$player_box/Farm.disabled = false

func choose_player(role: Button) -> void:
	if role.name == "Comm":
		voter = "Community Leader"
		$cast_vote_text/goal_and_ability.text = "Goal: Community Wellbeing to 30 \nAbility: Double Vote"
		$cast_vote_text/goal_and_ability.set("theme_override_colors/font_color", Color(0.0, 0.243, 0.863, 1.0))
	elif role.name == "Envi":
		voter = "Environmentalist"
		$cast_vote_text/goal_and_ability.text = "Goal: Environment to 30 \nAbility: Double an option's enviromental impact"
		$cast_vote_text/goal_and_ability.set("theme_override_colors/font_color", Color(0.094, 0.306, 0.047, 1.0))
	elif role.name == "Econ":
		voter = "Green Economist"
		$cast_vote_text/goal_and_ability.text = "Goal: Sum of Enviroment and Economy to 60 \nAbility: Cut cost in half"
		$cast_vote_text/goal_and_ability.set("theme_override_colors/font_color", Color(0.438, 0.312, 0.029, 1.0))
	else:
		voter = "Local Farmer"
		$cast_vote_text/goal_and_ability.text = "Goal: Land Value to 60 \nAbility: Veto on your land"
		$cast_vote_text/goal_and_ability.set("theme_override_colors/font_color", Color(0.361, 0.051, 0.051, 1.0))

	# disable clicking players
	for player in players:
		player.disabled = true

	for option_button in option_buttons_list:
		option_button.focus_mode = 1

	# enable clicking roles
	for option_button in option_buttons_list:
		option_button.disabled = false

	# set label properties
	top_text.text = "%s Vote.
	Select a project, choose whether to use your ability, and cast your vote." % voter
	$cast_vote_text.visible = true
	$cast_vote_text/Cast_Vote.disabled = true
	$cast_vote_text/Use_Ability.button_pressed = false

	#if can't use ability (already used it or is local farmer)
	if voter == "Local Farmer" or Global.used_ability[voter] == true:
		$cast_vote_text/Use_Ability.disabled = true
	else:
		$cast_vote_text/Use_Ability.disabled = false


func choose_option(project: Button) -> void:
	selected = project.name
	$cast_vote_text/You_have_selected.text = "You have selected: %s" % selected
	$cast_vote_text/Cast_Vote.disabled = false

func _on_cast_vote_pressed() -> void:
	$cast_vote_text.visible = false

	# if the community leader uses their ability
	if voter == "Community Leader" and $cast_vote_text/Use_Ability.button_pressed == true:
		Global.used_ability["Community Leader"] = true
		options[selected] += 2
	else:
		options[selected] += 1
	voted[voter] = true

	# check if all players have voted
	var all_players_voted = true
	for voted_status in voted.values():
		if voted_status == false:
			all_players_voted = false

	if all_players_voted == false:
		_available_players() # go back to start
	else:
		all_voted()

func all_voted() -> void:
	var winner = ""
	var votes = 0
	var tie = false

	# calculate a winner
	for project in options:
		if options[project] > votes:
			winner = project
			Global.winner = winner
			votes = options[project]

	# check if there is a tie
	for project in options:
		if options[project] == votes:
			ties.append(project)

	if ties.size() > 1:
		tie = true

	if tie == false:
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
		top_text.text = "And the winner, is %s" % winner
		next_button.visible = false
		summary_button.visible = true
		return winner
	else:
		next_button.visible = false
		summary_button.visible = true
		return ties[0]


func _on_summary_button_pressed() -> void:
	voting_completed.emit()
