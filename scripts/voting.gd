extends Node2D
#@onready
#var comm_icon = get_node("BoxContainer/Comm")
#@onready
#var farm_icon = get_node("BoxContainer/Farm")
#@onready
#var econ_icon = get_node("BoxContainer/Econ")
#@onready
#var envi_icon = get_node("BoxContainer/Envi")
@onready
var players = $player_box.get_children()
@onready
var option_buttons = $option_buttons.get_children()

# global variables
var tiebreaker = RandomNumberGenerator.new()
var selected = ""
var voter = ""
var ties = []

var options = {'Basin' : 0, 'Facility': 0, 'Rangeland': 0, 'Wetland': 0}
var voted = {"Community Leader": false, "Environmentalist": false, "Green Economist": false, "Local Farmer": false}

# TODO: I think this should be a global variable eventually, so this is a placeholder
var used_ability = {"Community Leader": false, "Environmentalist": true, "Green Economist": false, "Local Farmer": false}

func _ready() -> void:
	# bind buttons to roles
	for player in players:
		player.pressed.connect(choose_player.bind(player))
	# bind buttons to projects
	for option_button in option_buttons:
		option_button.focus_mode = 0
		option_button.pressed.connect(choose_option.bind(option_button))

	_available_players()

func _available_players() -> void:
	"""
	Checks which players have already voted
	"""
	$Background/textbox/top_text.text = "Click on a player to cast their vote."
	$cast_vote_text.visible = false
	$Background/textbox/next_button.visible = false
	$Background/textbox/summary_button.visible = false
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
	"""
	Lets the player vote
	
	role: the current player voting
	"""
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
		
	for option_button in option_buttons:
		option_button.focus_mode = 1
	
	# enable clicking roles
	for option_button in option_buttons:
		option_button.disabled = false
	
	
	# set label properties
	$Background/textbox/top_text.text = "%s Vote. 
	Select a project, choose whether to use your ability, and cast your vote." % voter
	$cast_vote_text.visible = true
	$cast_vote_text/Cast_Vote.disabled = true
	$cast_vote_text/Use_Ability.button_pressed = false
	
	#if can't use ability (already used it or is local farmer)
	if voter == "Local Farmer" or used_ability[voter] == true:
		$cast_vote_text/Use_Ability.disabled = true
	else:
		$cast_vote_text/Use_Ability.disabled = false
	
	
func choose_option(project: Button) -> void:
	"""
	Sets the state where the player has clicked on an option, but hasn't yet voted
	
	project: the current project selected
	"""
	selected = project.name
	$cast_vote_text/You_have_selected.text = "You have selected: %s" % selected
	$cast_vote_text/Cast_Vote.disabled = false

func _on_cast_vote_pressed() -> void:
	"""
	Processes the vote
	"""
	$cast_vote_text.visible = false

	# if the community leader uses their ability
	if voter == "Community Leader" and $cast_vote_text/Use_Ability.button_pressed == true:
		used_ability["Community Leader"] = true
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
	"""
	Calculates winner
	"""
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
		$Background/textbox/top_text.text = "And the winner, with " + str(votes) + " votes, is %s" % winner
	elif ties.size() == 2:
		$Background/textbox/top_text.text = "It's a tie between " + ties[0] + " and " + ties[1]
	elif ties.size() == 3:
		$Background/textbox/top_text.text ="It's a tie between " + ties[0] + ", " + ties[1]+ ", and " + ties[2]
	elif ties.size() == 4:
		$Background/textbox/top_text.text = "It's a tie between " + ties[0] + ", " + ties[1]+ ", " + ties[2] + ", and " + ties[3]
	
	$Background/textbox/next_button.visible = true
	
	
func _on_next_button_pressed() -> String:
	"""
	Displays winner if there's a tie, otherwise just returns winner
	"""
	if ties.size() > 1:
		tiebreaker.randomize()
		var project = tiebreaker.randi_range(0, ties.size()-1)
		var winner = ties[project]
		Global.winner = winner
		$Background/textbox/top_text.text = "And the winner, is %s" % winner
		$Background/textbox/next_button.visible = false
		$Background/textbox/summary_button.visible = true
		return winner
	else:
		$Background/textbox/next_button.visible = false
		$Background/textbox/summary_button.visible = true
		return ties[0]
		


func _on_summary_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/summary.tscn")
