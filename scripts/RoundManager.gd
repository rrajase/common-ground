extends Node

var round_number : int

@onready var turn_manager := $TurnManager
@onready var players := [Global.player1, Global.player2, Global.player3, Global.player4]
var current_player_index := 0

func start_round(round_num):
	round_number = round_num
	current_player_index = 0
	print("Starting round %d" % round_number)
	#start_next_turn()

func start_next_turn():
	#if all players have gone, then we begin deliberations
	if current_player_index >= players.size():
		start_deliberation()
		return
		
	var player = players[current_player_index]
	print("Starting turn for %s" % player)
	turn_manager.start_turn(player)

func turn_finished():
	current_player_index += 1
	start_next_turn()

func start_deliberation():
	#get_tree().change_scene_to_file("res://scenes/GameScreen.tscn")
	start_voting()

func start_voting():
	#get_tree().change_scene_to_file("res://scenes/Voting.tscn")
	start_resolution()

func start_resolution():
	pass #get_parent().round_finished()
