extends Node

func start_turn(player_name):
	print("%s is taking their turn: 3s (temp)" % player_name)
	await get_tree().create_timer(3.0).timeout
	
	print("%s chose an option" % player_name)
	await get_tree().create_timer(1.0).timeout
	
	get_parent().turn_finished()
