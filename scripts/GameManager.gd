extends Node

@onready var round_manager = $RoundManager

func _ready():
	start_game()

func start_game():
	print("Game started – round %d" % Global.current_round)
	round_manager.start_round(Global.current_round)
