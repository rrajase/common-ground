extends Node

var round_number : int

@onready var turn_manager := $TurnManager

var players := []
var current_player_index := 0
var objective = true # at start of game, objective not yet seen
var tutorial = true # at start of game, tutorial not yet seen

# Handles each round's functionality
func start_round(round_num):
	if round_num != 1:
		AudioManager.play_music(AudioManager.PROPOSAL_MUSIC)
		tutorial = false
	
	round_number = round_num
	current_player_index = 0
	players = [Global.player1, Global.player2, Global.player3, Global.player4]
	Global.proposals = []
	
	print("Starting round %d" % round_number)
	#if round_number == 1 and objective:
		#print("Showing game Objective")
		## Make objective visible in game_screen
		#var objective = get_node("../GameScreen/Objective")
		#var start = get_node("../GameScreen/Objective/Start")
		#objective.visible = true
		#objective = false # no longer need to see objective
		#await start.pressed # Wait for button to start game 
		
	start_next_turn()
	
func start_next_turn():
	
	#if all players have gone, then we begin deliberations
	if current_player_index >= players.size():
		start_deliberation()
		return

	var player = players[current_player_index]
	print("Starting turn for %s" % player)
	turn_manager.start_turn(player, current_player_index)

func turn_finished():
	current_player_index += 1
	start_next_turn()

func start_deliberation():
	AudioManager.play_music(AudioManager.VOTING_MUSIC)
	print("Starting deliberation phase")
	var game_screen = get_node("../GameScreen")
	game_screen.start_deliberation()
