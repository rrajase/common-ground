extends Node

const MAX_ROUNDS := 4
var current_round := 0

@onready var round_manager = $RoundManager
#@onready var round_summary = $RoundSummaryUI/RoundSummary
#@onready var game_screen = $GameScreen

func _ready():
	# Set visibility and input
	#round_summary.visible = false
	#round_summary.set_process_input(false)
	
	# Connect button for next round
	#round_summary.get_node("NextRound").connect("pressed", _on_NextRound_pressed)
	
	start_game()

func start_game():
	print("Game started")
	current_round = 1
	round_manager.start_round(current_round)

func round_finished():
	print("Round %d finished" % current_round)

	#game_screen.set_process_input(false)
	# Display summary. TODO: Update metrics in summary
	#round_summary.visible = true
	#round_summary.set_process_input(true)
		
func _on_NextRound_pressed():
	current_round += 1
	
	#round_summary.visible = false
	#round_summary.set_process_input(false)
	#game_screen.set_process_input(true)
	
	if current_round > MAX_ROUNDS:
		finish_game()
	else:
		round_manager.start_round(current_round)	

func finish_game():
	print("Game finished")
	get_tree().change_scene("res://scenes/MainMenu.tscn")
