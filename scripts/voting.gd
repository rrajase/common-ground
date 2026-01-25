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

var selected = ""
var voter = ""

var options = {'Basin' : 0, 'Facility': 0, 'Rangeland': 0, 'Wetland': 0}
var voted = {"Community Leader": false, "Environmentalist": false, "Green Economist": false, "Local Farmer": false}

func _ready() -> void:
	for player in players:
		player.pressed.connect(choose_player.bind(player))
	_available_players()

func _available_players() -> void:
	$Background/textbox/top_text.text = "Click on a player to cast their vote."
	$cast_vote_text.visible = false
	if voted["Community Leader"] == true:
		$player_box/Comm.modulate = Color(0.577, 0.577, 0.577, 1.0)
		$player_box/Comm.disabled = true
	else:
		$player_box/Comm.disabled = false
	if voted["Environmentalist"] == true:
		$player_box/Envi.modulate = Color(0.577, 0.577, 0.577, 1.0)
		$player_box/Envi.disabled = true
	else:
		$player_box/Envi.disabled = false
	if voted["Green Economist"] == true:
		$player_box/Econ.modulate = Color(0.577, 0.577, 0.577, 1.0)
		$player_box/Econ.disabled = true
	else:
		$player_box/Econ.disabled = false
	if voted["Local Farmer"] == true:
		$player_box/Farm.modulate = Color(0.577, 0.577, 0.577, 1.0)
		$player_box/Farm.disabled = true
	else:
		$player_box/Farm.disabled = false

func choose_player(which: Button) -> void:
	print("%s was pressed" %[which.name])
	
	if which.name == "Comm":
		voter = "Community Leader"
	elif which.name == "Envi":
		voter = "Environmentalist"
	elif which.name == "Econ":
		voter = "Green Economist"
	else:
		voter = "Local Farmer"
	
	# disable all buttons
	$player_box/Comm.disabled = true
	$player_box/Envi.disabled = true
	$player_box/Econ.disabled = true
	$player_box/Farm.disabled = true
	
	$Background/textbox/top_text.text = "%s Vote. 
	Select a project, choose whether to use your ability, and cast your vote." % voter
	
	$cast_vote_text.visible = true
	$cast_vote_text/Cast_Vote.disabled = true
	
	for option_button in option_buttons:
		option_button.pressed.connect(choose_option.bind(option_button))
	
func choose_option(which: Button) -> void:
	selected = which.name
	$cast_vote_text/You_have_selected.text = "You have selected: %s" % selected
	$cast_vote_text/Cast_Vote.disabled = false

func _on_cast_vote_pressed() -> void:
	options[selected] += 1
	voted[voter] = true
	print(voted)
	print(options)
	var all_voted = true
	for voted_status in voted.values():
		if voted_status == false:
			all_voted = false
	if all_voted == false:
		_available_players()
	else:
		all_players_voted()

func all_players_voted() -> void:
	$cast_vote_text.visible = false
	$Background/textbox/top_text.text = "And the winner is...."
		
