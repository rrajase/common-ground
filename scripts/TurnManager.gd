extends Node

func start_turn(player_name):
	print("%s is taking their turn: " % player_name)
	
	print("%s chose an option" % player_name)
	
	get_parent().turn_finished()
