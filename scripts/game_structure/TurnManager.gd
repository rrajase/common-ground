extends Node

var current_player: String = ""
var current_player_index: int = 0
var tutorial = true # tutorial only shows for first player

var game_screen

# Called when node enters the scene for the first time
func _ready():
	game_screen = get_node("../../GameScreen")
	# Connect button presses
	game_screen.proposal_finalized.connect(_on_proposal_finalized)

func start_turn(player_name: String, player_index: int = 0) -> void:
	if get_parent().round_number == 1 and tutorial:
		tutorial = false
	
	current_player = player_name
	current_player_index = player_index
	print("%s is taking their turn" % player_name)
	game_screen.start_proposal_phase(player_name, player_index)

# Add their proposal to global data
func _on_proposal_finalized(card_data: LandOptionCardData) -> void:
	print("%s chose: %s" % [current_player, card_data.name])
	Global.proposals.append({
		"card_data": card_data,
		"role_key": current_player,
		"role_name": Global.role_name(current_player) if Global.ROLES.has(current_player) else current_player,
	})
	get_parent().turn_finished()
