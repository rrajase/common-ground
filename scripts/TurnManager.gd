extends Node

var current_player: String = ""
var current_player_index: int = 0

const ROLE_NAMES := {
	"comm": "Community Leader",
	"econ": "Green Economist",
	"env": "Environmentalist",
	"farm": "Local Farmer",
}

var game_screen

func _ready():
	game_screen = get_node("../../GameScreen")
	game_screen.proposal_finalized.connect(_on_proposal_finalized)

func start_turn(player_name: String, player_index: int = 0) -> void:
	current_player = player_name
	current_player_index = player_index
	print("%s is taking their turn" % player_name)
	game_screen.start_proposal_phase(player_name, player_index)

func _on_proposal_finalized(card_data: LandOptionCardData) -> void:
	print("%s chose: %s" % [current_player, card_data.name])
	Global.proposals.append({
		"card_data": card_data,
		"role_key": current_player,
		"role_name": ROLE_NAMES.get(current_player, current_player),
	})
	get_parent().turn_finished()
