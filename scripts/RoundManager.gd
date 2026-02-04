extends Node

var round_number : int

@onready var turn_manager := $TurnManager
var players := []
var current_player_index := 0

func start_round(round_num):
	round_number = round_num
	current_player_index = 0
	players = [Global.player1, Global.player2, Global.player3, Global.player4]
	Global.proposals = []
	print("Starting round %d" % round_number)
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
	print("Starting deliberation phase")
	var game_screen = get_node("../GameScreen")
	game_screen.start_deliberation()

func start_voting():
	pass

func start_resolution():
	pass
